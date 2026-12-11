-- Обновление 17.
-- 1) Главный администратор и заместители: заместитель (любой другой администратор) может всё,
--    кроме изменений главного администратора и назначения/снятия администраторов.
-- 2) Перевод студентов на следующий курс 1 сентября автоматически (последний курс — 5-й), с отменой в течение 30 дней.

-- ===== 1. Главный администратор =====
create table if not exists public.mf_owner (
  id int primary key default 1 check (id = 1),
  user_id uuid not null references public.profiles(id),
  set_at timestamptz not null default now()
);
alter table public.mf_owner enable row level security;
drop policy if exists "mf owner read" on public.mf_owner;
create policy "mf owner read" on public.mf_owner for select using (public.mf_is_member());
revoke all on public.mf_owner from anon;
grant select on public.mf_owner to authenticated;
-- главный — нынешний (первый) администратор
insert into public.mf_owner (id, user_id)
  select 1, id from public.profiles where role = 'admin' and not blocked order by created_at limit 1
  on conflict (id) do nothing;

create or replace function public.mf_owner_id() returns uuid
language sql stable security definer set search_path = public as $$ select user_id from public.mf_owner where id = 1 $$;
create or replace function public.mf_is_owner() returns boolean
language sql stable security definer set search_path = public as $$ select public.mf_is_admin() and auth.uid() = public.mf_owner_id() $$;
revoke all on function public.mf_owner_id() from public, anon;
revoke all on function public.mf_is_owner() from public, anon;
grant execute on function public.mf_owner_id() to authenticated;
grant execute on function public.mf_is_owner() to authenticated;

-- главного администратора меняет только он сам
create or replace function public.mf_owner_guard(p_target uuid) returns void
language plpgsql stable security definer set search_path = public as $$
begin
  if auth.uid() is not null and p_target is not distinct from public.mf_owner_id() and auth.uid() is distinct from p_target then
    raise exception 'Главного администратора может менять только он сам';
  end if;
end $$;
revoke all on function public.mf_owner_guard(uuid) from public, anon, authenticated;

create or replace function public.mf_admin_set_password(p_id uuid, p_password text) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not public.mf_is_admin() then raise exception 'Нет прав'; end if;
  perform public.mf_owner_guard(p_id);
  if length(coalesce(p_password, '')) < 8 then raise exception 'Пароль — минимум 8 символов'; end if;
  update auth.users set encrypted_password = extensions.crypt(p_password, extensions.gen_salt('bf')), updated_at = now() where id = p_id;
end $$;

create or replace function public.mf_admin_set_blocked(p_id uuid, p_blocked boolean) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not public.mf_is_admin() then raise exception 'Нет прав'; end if;
  if p_id = auth.uid() then raise exception 'Нельзя удалить самого себя'; end if;
  perform public.mf_owner_guard(p_id);
  if not public.mf_is_owner() and exists (select 1 from public.profiles where id = p_id and role = 'admin') then
    raise exception 'Администраторов удаляет только главный администратор';
  end if;
  update public.profiles set blocked = p_blocked where id = p_id;
  update auth.users set banned_until = case when p_blocked then now() + interval '100 years' else null end where id = p_id;
  if p_blocked then
    begin delete from auth.sessions where user_id = p_id; exception when others then null; end;
    begin delete from auth.refresh_tokens where user_id = p_id::text; exception when others then null; end;
  end if;
end $$;

create or replace function public.mf_admin_setup_user(p_id uuid, p_login text, p_full_name text, p_role text, p_dept integer, p_grp text) returns void
language plpgsql security definer set search_path = public as $$
declare v_old text;
begin
  if not public.mf_is_admin() then raise exception 'Нет прав'; end if;
  if p_role not in ('student', 'teacher', 'admin', 'parent') then raise exception 'Неверная роль'; end if;
  if not exists (select 1 from auth.users where id = p_id) then raise exception 'Пользователь не найден'; end if;
  perform public.mf_owner_guard(p_id);
  select role into v_old from public.profiles where id = p_id;
  if not public.mf_is_owner() then
    if p_role = 'admin' and v_old is distinct from 'admin' then raise exception 'Назначать администраторов может только главный администратор'; end if;
    if v_old = 'admin' and p_role <> 'admin' then raise exception 'Снимать права администратора может только главный администратор'; end if;
  end if;
  update auth.users set email_confirmed_at = coalesce(email_confirmed_at, now()) where id = p_id;
  insert into public.profiles (id, login, full_name, role, dept, grp)
  values (p_id, p_login, p_full_name, p_role, p_dept, nullif(trim(coalesce(p_grp, '')), ''))
  on conflict (id) do update
    set login = excluded.login, full_name = excluded.full_name, role = excluded.role,
        dept = excluded.dept, grp = excluded.grp, blocked = false;
end $$;

create or replace function public.mf_guard_profile() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is not null and old.id = public.mf_owner_id() and auth.uid() is distinct from old.id then
    raise exception 'Главного администратора может менять только он сам';
  end if;
  if auth.uid() is not null and public.mf_is_admin() and not public.mf_is_owner()
     and new.role is distinct from old.role and (new.role = 'admin' or old.role = 'admin') then
    raise exception 'Администраторов назначает и снимает только главный администратор';
  end if;
  if auth.uid() is not null and not public.mf_is_admin() then
    if new.blocked is distinct from old.blocked then
      raise exception 'Только администратор может удалять пользователей';
    end if;
    if new.role is distinct from old.role or new.login is distinct from old.login
       or new.dept is distinct from old.dept or new.grp is distinct from old.grp
       or new.spec is distinct from old.spec or new.id is distinct from old.id then
      raise exception 'Эти данные меняет только администратор';
    end if;
  end if;
  return new;
end $$;

-- профиль главного не удалить, его пароль (если хранится) видит только он
alter policy "mf profiles delete" on public.profiles using (public.mf_is_admin() and (id is distinct from public.mf_owner_id() or public.mf_is_owner()));
alter policy "mf profiles delete strict" on public.profiles using (public.mf_is_admin() and (id is distinct from public.mf_owner_id() or public.mf_is_owner()));
alter policy "mf credentials admin" on public.mf_credentials
  using (public.mf_is_admin() and (user_id is distinct from public.mf_owner_id() or public.mf_is_owner()))
  with check (public.mf_is_admin() and (user_id is distinct from public.mf_owner_id() or public.mf_is_owner()));

-- ===== 2. Перевод на следующий курс =====
-- настройки: mf_settings 'promote' = {"auto": true, "max": 5, "grad_block": true, "last_year": 2027}
create table if not exists public.mf_promotions (
  id bigserial primary key,
  at timestamptz not null default now(),
  year int not null,
  by_user uuid,
  max_course int not null,
  students jsonb not null,   -- [{id, grp, blocked}] до перевода
  curators jsonb not null,   -- [{grp, teacher_id}] до перевода
  subjects jsonb not null,   -- [id] предметы, отправленные в архив
  summary jsonb,
  undone_at timestamptz
);
alter table public.mf_promotions enable row level security;
drop policy if exists "mf promotions read" on public.mf_promotions;
create policy "mf promotions read" on public.mf_promotions for select using (public.mf_is_admin());
revoke all on public.mf_promotions from anon;
grant select on public.mf_promotions to authenticated;

create or replace function public.mf_course_of(p_grp text) returns int
language sql immutable as $$ select case when btrim(coalesce(p_grp, '')) ~ '^[1-9]' then substring(btrim(p_grp) from 1 for 1)::int end $$;
create or replace function public.mf_next_grp(p_grp text) returns text
language sql immutable as $$ select (public.mf_course_of(p_grp) + 1)::text || substring(btrim(p_grp) from 2) $$;

-- p_force: перевести, даже если в этом году уже переводили (кнопка администратора)
create or replace function public.mf_promote_year(p_force boolean default false) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_set jsonb; v_auto boolean; v_max int; v_grad boolean;
  v_year int := extract(year from (now() at time zone 'Asia/Dushanbe'))::int;
  v_st jsonb; v_cu jsonb; v_su jsonb; v_map jsonb; v_id bigint; v_moved int := 0; v_gone int := 0; v_arch int := 0; d int; a record;
begin
  if auth.uid() is not null and not public.mf_is_admin() then raise exception 'Переводит на следующий курс только администратор'; end if;
  select value into v_set from public.mf_settings where key = 'promote';
  v_set := coalesce(v_set, '{}'::jsonb);
  v_auto := coalesce((v_set->>'auto')::boolean, true);
  v_max := coalesce((v_set->>'max')::int, 5);
  v_grad := coalesce((v_set->>'grad_block')::boolean, true);
  if auth.uid() is null and not v_auto then return jsonb_build_object('skipped', 'auto_off'); end if;
  if not p_force and coalesce((v_set->>'last_year')::int, 0) = v_year then return jsonb_build_object('skipped', 'already', 'year', v_year); end if;

  -- запоминаем всё, что меняем, чтобы можно было отменить
  select coalesce(jsonb_agg(jsonb_build_object('id', id, 'grp', grp, 'blocked', blocked)), '[]'::jsonb) into v_st
    from public.profiles where role = 'student' and not blocked and public.mf_course_of(grp) is not null;
  select coalesce(jsonb_agg(jsonb_build_object('grp', grp, 'teacher_id', teacher_id)), '[]'::jsonb) into v_cu from public.mf_curators;
  select coalesce(jsonb_agg(id), '[]'::jsonb) into v_su from public.subjects where not coalesce(archived, false);
  select coalesce(jsonb_agg(x), '[]'::jsonb) into v_map from (
    select jsonb_build_object('from', grp, 'to', case when public.mf_course_of(grp) >= v_max then null else public.mf_next_grp(grp) end, 'n', count(*)) x
      from public.profiles where role = 'student' and not blocked and public.mf_course_of(grp) is not null group by grp order by grp) q;

  -- выпускники (последний курс)
  if v_grad then
    update public.profiles set blocked = true
     where role = 'student' and not blocked and public.mf_course_of(grp) >= v_max;
    get diagnostics v_gone = row_count;
    update auth.users u set banned_until = now() + interval '100 years'
      from public.profiles p where p.id = u.id and p.role = 'student' and p.blocked and public.mf_course_of(p.grp) >= v_max
       and exists (select 1 from jsonb_array_elements(v_st) s where (s->>'id')::uuid = p.id);
  end if;
  -- остальные — на курс выше: 403а → 503а (одним запросом, чтобы 101→201 и 201→301 не смешались)
  update public.profiles set grp = public.mf_next_grp(grp)
   where role = 'student' and not blocked and public.mf_course_of(grp) is not null and public.mf_course_of(grp) < v_max;
  get diagnostics v_moved = row_count;
  -- кураторы переходят вместе с группами (с последнего курса вниз, чтобы номера не пересеклись)
  delete from public.mf_curators where public.mf_course_of(grp) >= v_max;
  for d in reverse (v_max - 1)..1 loop
    update public.mf_curators set grp = public.mf_next_grp(grp) where public.mf_course_of(grp) = d;
  end loop;
  -- предметы прошлого учебного года — в архив (баллы остаются в зачётке)
  update public.subjects set archived = true, sem = coalesce(nullif(sem, ''), (v_year - 1)::text || '–' || v_year::text)
   where not coalesce(archived, false);
  get diagnostics v_arch = row_count;

  insert into public.mf_promotions (year, by_user, max_course, students, curators, subjects, summary)
    values (v_year, auth.uid(), v_max, v_st, v_cu, v_su, jsonb_build_object('moved', v_moved, 'graduated', v_gone, 'archived', v_arch, 'groups', v_map))
    returning id into v_id;
  insert into public.mf_settings (key, value, updated_at)
    values ('promote', v_set || jsonb_build_object('last_year', v_year), now())
    on conflict (key) do update set value = excluded.value, updated_at = now();

  for a in select id from public.profiles where role = 'admin' and not blocked loop
    perform public.mf_notify(a.id, '🎓 Студенты переведены на следующий курс: ' || v_moved || ', выпускников: ' || v_gone
      || '. Отменить можно в течение 30 дней: Админ → Учёба.', '#admin');
  end loop;
  return jsonb_build_object('id', v_id, 'moved', v_moved, 'graduated', v_gone, 'archived', v_arch, 'groups', v_map);
end $$;
revoke all on function public.mf_promote_year(boolean) from public, anon;
grant execute on function public.mf_promote_year(boolean) to authenticated;

-- отмена последнего перевода (в течение 30 дней)
create or replace function public.mf_promote_undo(p_id bigint) returns jsonb
language plpgsql security definer set search_path = public as $$
declare r public.mf_promotions; s jsonb; n int := 0; v_set jsonb;
begin
  if not public.mf_is_admin() then raise exception 'Отменяет только администратор'; end if;
  select * into r from public.mf_promotions where id = p_id for update;
  if not found then raise exception 'Перевод не найден'; end if;
  if r.undone_at is not null then raise exception 'Этот перевод уже отменён'; end if;
  if r.at < now() - interval '30 days' then raise exception 'Отменить можно только в течение 30 дней'; end if;
  if exists (select 1 from public.mf_promotions where id > p_id and undone_at is null) then raise exception 'Сначала отмените более поздний перевод'; end if;
  for s in select * from jsonb_array_elements(r.students) loop
    update public.profiles set grp = s->>'grp', blocked = (s->>'blocked')::boolean where id = (s->>'id')::uuid;
    if not (s->>'blocked')::boolean then update auth.users set banned_until = null where id = (s->>'id')::uuid; end if;
    n := n + 1;
  end loop;
  delete from public.mf_curators;
  insert into public.mf_curators (grp, teacher_id)
    select x->>'grp', (x->>'teacher_id')::uuid from jsonb_array_elements(r.curators) x
    where exists (select 1 from public.profiles p where p.id = (x->>'teacher_id')::uuid)
    on conflict (grp) do nothing;
  update public.subjects set archived = false where id in (select (x)::text::bigint from jsonb_array_elements(r.subjects) x);
  update public.mf_promotions set undone_at = now() where id = p_id;
  select value into v_set from public.mf_settings where key = 'promote';
  update public.mf_settings set value = coalesce(v_set, '{}'::jsonb) - 'last_year', updated_at = now() where key = 'promote';
  return jsonb_build_object('restored', n);
end $$;
revoke all on function public.mf_promote_undo(bigint) from public, anon;
grant execute on function public.mf_promote_undo(bigint) to authenticated;

-- 1 сентября в 00:05 по Душанбе (31 августа 19:05 по UTC)
select cron.unschedule('mf_promote_year') where exists (select 1 from cron.job where jobname = 'mf_promote_year');
select cron.schedule('mf_promote_year', '5 19 31 8 *', $$select public.mf_promote_year(false)$$);
