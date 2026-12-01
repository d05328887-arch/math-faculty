-- Обновление 9, часть 7 из 7: Telegram: родители, домашние задания, заявки.
-- Вставьте ВЕСЬ текст и нажмите Run. Последняя строка выводит «Готово: 9, часть 7».

-- Telegram для новых разделов: родители, домашние задания, заявки
create or replace function public.mf_tg_link() returns text
language plpgsql security definer set search_path = public as $$
declare v_code text := substr(md5(random()::text || clock_timestamp()::text), 1, 10);
begin
  if not (public.mf_is_member() or exists (select 1 from public.profiles where id = auth.uid() and role = 'parent' and not blocked)) then
    raise exception 'Нет прав';
  end if;
  delete from public.mf_tg_codes where user_id = auth.uid() or created_at < now() - interval '1 day';
  insert into public.mf_tg_codes values (v_code, auth.uid());
  return v_code;
end $$;

create or replace function public.mf_tg_check() returns boolean
language plpgsql security definer set search_path = public, extensions as $$
declare v_token text := public.mf_secret('tg_token'); v_off bigint := coalesce(public.mf_secret('tg_offset')::bigint, 0);
        r extensions.http_response; u jsonb; v_text text; v_uid uuid; v_max bigint := 0;
begin
  if v_token is null or not (public.mf_is_member() or exists (select 1 from public.profiles where id = auth.uid() and role = 'parent' and not blocked)) then return false; end if;
  perform extensions.http_set_curlopt('CURLOPT_TIMEOUT', '8');
  r := extensions.http_get('https://api.telegram.org/bot' || v_token || '/getUpdates?timeout=0&offset=' || v_off);
  if r.status = 200 then
    for u in select * from jsonb_array_elements(coalesce((r.content::jsonb)->'result', '[]'::jsonb)) loop
      v_max := greatest(v_max, (u->>'update_id')::bigint);
      v_text := u #>> '{message,text}';
      if v_text like '/start %' then
        select user_id into v_uid from public.mf_tg_codes where code = trim(substr(v_text, 8));
        if v_uid is not null then
          insert into public.mf_tg values (v_uid, (u #>> '{message,chat,id}')::bigint, now())
          on conflict (user_id) do update set chat_id = excluded.chat_id, linked_at = now();
          delete from public.mf_tg_codes where user_id = v_uid;
          perform public.mf_tg_post(u #>> '{message,chat,id}', '✅ Уведомления сайта факультета математики подключены. / Огоҳиҳо пайваст шуданд.');
        end if;
      end if;
    end loop;
    if v_max > 0 then
      insert into public.mf_secrets values ('tg_offset', (v_max + 1)::text) on conflict (key) do update set value = excluded.value;
    end if;
  end if;
  return exists (select 1 from public.mf_tg where user_id = auth.uid());
end $$;

-- баллы: студенту и его родителям
create or replace function public.mf_tg_on_grade() returns trigger
language plpgsql security definer set search_path = public as $$
declare v_subj text; v_kind text; v_name text; v_txt text; r record;
begin
  if auth.uid() is not distinct from new.student_id then return new; end if;
  if tg_op = 'UPDATE' and new.value is not distinct from old.value then return new; end if;
  select name into v_subj from public.subjects where id = new.subject_id;
  v_kind := case new.kind when 'w' then 'дневной балл ' || to_char(new.day, 'DD.MM') when 'r1' then 'рубеж 1' when 'r2' then 'рубеж 2'
                          when 'ex' then 'экзамен' when 'rx' then 'пересдача' else new.kind end;
  v_txt := coalesce(v_subj, '') || ': ' || v_kind || ' — ' || trim(to_char(new.value, 'FM999990.0'));
  perform public.mf_tg_send(new.student_id, '📊 ' || v_txt);
  select full_name into v_name from public.profiles where id = new.student_id;
  for r in select parent_id from public.mf_parents where student_id = new.student_id loop
    perform public.mf_tg_send(r.parent_id, '👪 ' || coalesce(v_name, '') || ' · ' || v_txt);
  end loop;
  return new;
exception when others then return new;
end $$;

-- новое домашнее задание — студентам предмета
create or replace function public.mf_tg_on_hw() returns trigger
language plpgsql security definer set search_path = public as $$
declare v_subj text; r record;
begin
  select name into v_subj from public.subjects where id = new.subject_id;
  for r in select e.student_id from public.enrollments e join public.profiles p on p.id = e.student_id and not p.blocked where e.subject_id = new.subject_id loop
    perform public.mf_tg_send(r.student_id, '📚 ' || coalesce(v_subj, '') || ': новое задание «' || new.title || '»'
      || coalesce(', срок ' || to_char(new.due_at at time zone 'Asia/Dushanbe', 'DD.MM HH24:MI'), ''));
  end loop;
  return new;
exception when others then return new;
end $$;
drop trigger if exists mf_tg_hw on public.mf_hw;
create trigger mf_tg_hw after insert on public.mf_hw for each row execute function public.mf_tg_on_hw();

-- проверенное задание — студенту
create or replace function public.mf_tg_on_hw_sub() returns trigger
language plpgsql security definer set search_path = public as $$
declare h public.mf_hw;
begin
  if new.points is null or new.points is not distinct from old.points then return new; end if;
  select * into h from public.mf_hw where id = new.hw_id;
  perform public.mf_tg_send(new.student_id, '✅ Задание «' || coalesce(h.title, '') || '» проверено: ' || trim(to_char(new.points, 'FM999990.0'))
    || ' / ' || trim(to_char(h.max_points, 'FM999990.0')) || coalesce(E'\n' || nullif(new.comment, ''), ''));
  return new;
exception when others then return new;
end $$;
drop trigger if exists mf_tg_hw_sub on public.mf_hw_sub;
create trigger mf_tg_hw_sub after update on public.mf_hw_sub for each row execute function public.mf_tg_on_hw_sub();

-- заявки: новая — администраторам, ответ — автору
create or replace function public.mf_tg_on_req() returns trigger
language plpgsql security definer set search_path = public as $$
declare r record;
begin
  if tg_op = 'INSERT' then
    for r in select id from public.profiles where role = 'admin' and not blocked loop
      perform public.mf_tg_send(r.id, '📨 Новая заявка: ' || case when new.kind = 'pw' then 'забыли пароль' else 'справка «' || coalesce(new.cert_type, '') || '»' end
        || ' — ' || coalesce(new.full_name, new.login, '') || coalesce(' (' || new.grp || ')', ''));
    end loop;
  elsif new.status is distinct from old.status and new.user_id is not null and new.status <> 'new' then
    perform public.mf_tg_send(new.user_id, '📨 ' || case when new.kind = 'pw' then 'Заявка о пароле' else 'Справка «' || coalesce(new.cert_type, '') || '»' end || ': '
      || case new.status when 'ready' then 'готова, заберите в деканате' when 'done' then 'выполнена' else 'отклонена' end
      || coalesce(E'\n' || nullif(new.answer, ''), ''));
  end if;
  return new;
exception when others then return new;
end $$;
drop trigger if exists mf_tg_req on public.mf_requests;
create trigger mf_tg_req after insert or update on public.mf_requests for each row execute function public.mf_tg_on_req();

select 'Готово: 9, часть 7' as result;
