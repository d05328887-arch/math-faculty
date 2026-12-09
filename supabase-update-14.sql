-- Обновление 14: заявки на исправление балла и напоминания о силлабусе/КТМ.
-- Поставленный балл меняет только администратор (обновление 13). Теперь преподаватель
-- отправляет заявку с причиной, администратор одним нажатием исправляет или отклоняет.

-- уведомление одному человеку: на телефон (Web Push) и в Telegram, если подключён
create or replace function public.mf_notify(p_user uuid, p_text text, p_url text default '#home')
returns void language plpgsql security definer set search_path = public as $$
declare v_chat bigint;
begin
  perform public.mf_push_add(p_user, p_text, p_url);
  select chat_id into v_chat from public.mf_tg where user_id = p_user;
  if v_chat is not null then perform public.mf_tg_post(v_chat::text, p_text); end if;
exception when others then null;
end $$;
revoke all on function public.mf_notify(uuid, text, text) from public, anon, authenticated;

create or replace function public.mf_kind_label(p_kind text, p_day date)
returns text language sql immutable as $$
  select case p_kind when 'w' then 'недельный балл ' || to_char(p_day, 'DD.MM') when 'r1' then 'рубеж 1' when 'r2' then 'рубеж 2'
                     when 'ex' then 'экзамен' when 'rx' then 'пересдача' else p_kind end
$$;

create table if not exists public.mf_grade_req (
  id bigserial primary key,
  subject_id bigint not null references public.subjects(id) on delete cascade,
  student_id uuid not null references public.profiles(id) on delete cascade,
  kind text not null check (kind in ('w', 'r1', 'r2', 'ex', 'rx')),
  day date not null,
  old_value numeric,
  new_value numeric check (new_value is null or (new_value >= 0 and new_value <= 100)),
  reason text not null default '' check (length(reason) <= 500),
  requested_by uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  status text not null default 'new' check (status in ('new', 'ok', 'no')),
  answer text check (answer is null or length(answer) <= 500),
  answered_by uuid references public.profiles(id) on delete set null,
  answered_at timestamptz,
  created_at timestamptz not null default now()
);
create index if not exists mf_grade_req_status on public.mf_grade_req (status, created_at desc);
create index if not exists mf_grade_req_subject on public.mf_grade_req (subject_id, status);
alter table public.mf_grade_req enable row level security;

drop policy if exists "mf grade req read" on public.mf_grade_req;
drop policy if exists "mf grade req add" on public.mf_grade_req;
drop policy if exists "mf grade req cancel" on public.mf_grade_req;
create policy "mf grade req read" on public.mf_grade_req for select using (public.mf_is_admin() or requested_by = auth.uid());
create policy "mf grade req add" on public.mf_grade_req for insert
  with check (requested_by = auth.uid() and status = 'new' and (public.mf_is_admin() or public.mf_teaches(subject_id)));
create policy "mf grade req cancel" on public.mf_grade_req for delete using (requested_by = auth.uid() and status = 'new');
revoke all on public.mf_grade_req from anon;
grant select, insert, delete on public.mf_grade_req to authenticated;
grant usage, select on sequence public.mf_grade_req_id_seq to authenticated;

-- сервер сам записывает текущий балл, автора и время; одна открытая заявка на клетку
create or replace function public.mf_grade_req_fill()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  new.requested_by := auth.uid(); new.status := 'new'; new.answer := null; new.answered_by := null; new.answered_at := null; new.created_at := now();
  new.reason := left(trim(coalesce(new.reason, '')), 500);
  if new.reason = '' then raise exception 'Укажите причину исправления'; end if;
  if new.kind = 'w' and new.new_value > 10 then raise exception 'Недельный балл — от 0 до 10'; end if;
  select value into new.old_value from public.grades
    where subject_id = new.subject_id and student_id = new.student_id and kind = new.kind and day = new.day;
  if new.old_value is null then raise exception 'В этой клетке нет поставленного балла'; end if;
  if new.new_value is not distinct from new.old_value then raise exception 'Новый балл совпадает с поставленным'; end if;
  if exists (select 1 from public.mf_grade_req r where r.subject_id = new.subject_id and r.student_id = new.student_id
               and r.kind = new.kind and r.day = new.day and r.status = 'new') then
    raise exception 'Заявка на этот балл уже отправлена и ждёт ответа';
  end if;
  return new;
end $$;
drop trigger if exists mf_grade_req_fill on public.mf_grade_req;
create trigger mf_grade_req_fill before insert on public.mf_grade_req for each row execute function public.mf_grade_req_fill();

-- администраторам приходит уведомление о новой заявке
create or replace function public.mf_grade_req_new()
returns trigger language plpgsql security definer set search_path = public as $$
declare v_t text; v_s text; v_st text; v_txt text; a record;
begin
  select full_name into v_t from public.profiles where id = new.requested_by;
  select name || coalesce(' · ' || grp, '') into v_s from public.subjects where id = new.subject_id;
  select full_name into v_st from public.profiles where id = new.student_id;
  v_txt := '✏️ Заявка на исправление балла от ' || coalesce(v_t, '') || ': ' || coalesce(v_st, '') || ', ' || coalesce(v_s, '') || ', '
    || public.mf_kind_label(new.kind, new.day) || ': ' || trim(to_char(new.old_value, 'FM999990.0')) || ' → '
    || coalesce(trim(to_char(new.new_value, 'FM999990.0')), 'удалить');
  for a in select id from public.profiles where role = 'admin' and not blocked and id is distinct from new.requested_by loop
    perform public.mf_notify(a.id, v_txt, '#admin');
  end loop;
  return null;
exception when others then return null;
end $$;
drop trigger if exists mf_grade_req_new on public.mf_grade_req;
create trigger mf_grade_req_new after insert on public.mf_grade_req for each row execute function public.mf_grade_req_new();

-- решение администратора: исправить балл (и записать в журнал изменений) или отклонить
create or replace function public.mf_grade_req_answer(p_id bigint, p_ok boolean, p_answer text default null)
returns text language plpgsql security definer set search_path = public as $$
declare r public.mf_grade_req; v_s text; v_st text; v_txt text;
begin
  if not public.mf_is_admin() then raise exception 'Решение принимает только администратор'; end if;
  select * into r from public.mf_grade_req where id = p_id for update;
  if not found then raise exception 'Заявка не найдена'; end if;
  if r.status <> 'new' then raise exception 'Заявка уже рассмотрена'; end if;
  if p_ok then
    if r.new_value is null then
      delete from public.grades where subject_id = r.subject_id and student_id = r.student_id and kind = r.kind and day = r.day;
    else
      insert into public.grades (subject_id, student_id, kind, day, value, updated_by, updated_at)
        values (r.subject_id, r.student_id, r.kind, r.day, r.new_value, auth.uid(), now())
        on conflict (subject_id, student_id, kind, day) do update set value = excluded.value, updated_by = excluded.updated_by, updated_at = now();
    end if;
  end if;
  update public.mf_grade_req set status = case when p_ok then 'ok' else 'no' end, answer = nullif(left(trim(coalesce(p_answer, '')), 500), ''),
    answered_by = auth.uid(), answered_at = now() where id = p_id;
  select name || coalesce(' · ' || grp, '') into v_s from public.subjects where id = r.subject_id;
  select full_name into v_st from public.profiles where id = r.student_id;
  v_txt := case when p_ok then '✅ Балл исправлен: ' else '❌ Заявка отклонена: ' end || coalesce(v_st, '') || ', ' || coalesce(v_s, '') || ', '
    || public.mf_kind_label(r.kind, r.day) || ': ' || trim(to_char(r.old_value, 'FM999990.0')) || ' → '
    || coalesce(trim(to_char(r.new_value, 'FM999990.0')), 'удалён') || coalesce(' — ' || nullif(trim(coalesce(p_answer, '')), ''), '');
  perform public.mf_notify(r.requested_by, v_txt, '#journal');
  return case when p_ok then 'ok' else 'no' end;
end $$;
revoke all on function public.mf_grade_req_answer(bigint, boolean, text) from public, anon;
grant execute on function public.mf_grade_req_answer(bigint, boolean, text) to authenticated;

-- напомнить преподавателям загрузить силлабус и КТМ: одно уведомление на человека со списком предметов
create or replace function public.mf_remind_files(p_subjects bigint[])
returns jsonb language plpgsql security definer set search_path = public as $$
declare v_sent int := 0; v_reach int := 0; x record; v_map jsonb;
begin
  if not public.mf_is_admin() then raise exception 'Напоминание отправляет только администратор'; end if;
  for x in
    with s as (
      select s.id, s.name, s.grp,
             coalesce(s.teacher_ids, '{}'::uuid[]) || case when s.teacher_id is null then '{}'::uuid[] else array[s.teacher_id] end as tids,
             exists (select 1 from public.mf_files f where f.subject_id = s.id and f.kind = 'syl') hs,
             exists (select 1 from public.mf_files f where f.subject_id = s.id and f.kind = 'ktm') hk
        from public.subjects s where s.id = any (p_subjects) and not coalesce(s.archived, false)
    ), m as (
      select distinct u, s.id, s.name, s.grp, case when not s.hs and not s.hk then 'силлабус и КТМ' when not s.hs then 'силлабус' else 'КТМ' end what
        from s, unnest(s.tids) u where not (s.hs and s.hk) and u is not null
    )
    select m.u, string_agg(m.name || coalesce(' (' || m.grp || ')', '') || ' — ' || m.what, '; ' order by m.name) list
      from m join public.profiles p on p.id = m.u and not p.blocked group by m.u
  loop
    v_sent := v_sent + 1;
    if exists (select 1 from public.mf_push where user_id = x.u) or exists (select 1 from public.mf_tg where user_id = x.u) then v_reach := v_reach + 1; end if;
    perform public.mf_notify(x.u, '📎 Загрузите в журнал файлы курса: ' || x.list, '#journal');
  end loop;
  select coalesce((select value from public.mf_settings where key = 'cf_remind'), '{}'::jsonb) into v_map;
  select v_map || coalesce(jsonb_object_agg(id::text, to_jsonb(now())), '{}'::jsonb) into v_map from unnest(p_subjects) id;
  insert into public.mf_settings (key, value, updated_at) values ('cf_remind', v_map, now())
    on conflict (key) do update set value = excluded.value, updated_at = now();
  return jsonb_build_object('sent', v_sent, 'reached', v_reach);
end $$;
revoke all on function public.mf_remind_files(bigint[]) from public, anon;
grant execute on function public.mf_remind_files(bigint[]) to authenticated;
