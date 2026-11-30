-- Факультет математики ХГУ — обновление базы Supabase.
-- Как запустить: Supabase → ваш проект → SQL Editor → New query →
-- вставьте весь этот файл → Run. Запускать можно повторно, ничего не сломается.
--
-- Что добавляет:
--   1) удаление пользователей (вход закрывается, баллы и сообщения сохраняются);
--   2) создание сотрудников и студентов администратором, смену пароля;
--   3) настройки сайта: разрешения по разделам и дату начала семестра;
--   4) фото, видео и голосовые сообщения в чате;
--   5) защиту данных: баллы, профили, предметы и чат видят и меняют только те, кому положено;
--   6) создание аккаунтов прямо из базы (без писем и лимитов) — для добавления целой группы.

create extension if not exists pgcrypto with schema extensions;

-- ---------- 1. Пометка «удалён» ----------
alter table public.profiles add column if not exists blocked boolean not null default false;
alter table public.profiles add column if not exists spec text;
alter table public.subjects add column if not exists grp text;
alter table public.subjects add column if not exists teachers text[] not null default '{}';
alter table public.subjects add column if not exists teacher_ids uuid[] not null default '{}';
create index if not exists mf_subjects_grp on public.subjects (grp);

create or replace function public.mf_is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles
                 where id = auth.uid() and role = 'admin' and not blocked);
$$;

create or replace function public.mf_is_member() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles
                 where id = auth.uid() and role in ('student', 'teacher', 'admin') and not blocked);
$$;

-- Роль, кафедру, группу, логин и пометку «удалён» меняет только администратор.
create or replace function public.mf_guard_profile() returns trigger
language plpgsql security definer set search_path = public as $$
begin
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
drop trigger if exists mf_guard_profile on public.profiles;
create trigger mf_guard_profile before update on public.profiles
  for each row execute function public.mf_guard_profile();

-- ---------- 2. Функции администратора ----------
-- Заполнить профиль нового пользователя (вызывается сразу после создания аккаунта).
create or replace function public.mf_admin_setup_user(
  p_id uuid, p_login text, p_full_name text, p_role text, p_dept int, p_grp text
) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not public.mf_is_admin() then raise exception 'Нет прав'; end if;
  if p_role not in ('student', 'teacher', 'admin') then raise exception 'Неверная роль'; end if;
  if not exists (select 1 from auth.users where id = p_id) then raise exception 'Пользователь не найден'; end if;
  update auth.users set email_confirmed_at = coalesce(email_confirmed_at, now()) where id = p_id;
  insert into public.profiles (id, login, full_name, role, dept, grp)
  values (p_id, p_login, p_full_name, p_role, p_dept, nullif(trim(coalesce(p_grp, '')), ''))
  on conflict (id) do update
    set login = excluded.login, full_name = excluded.full_name, role = excluded.role,
        dept = excluded.dept, grp = excluded.grp, blocked = false;
end $$;

-- Удалить (p_blocked = true) или вернуть (false) пользователя.
create or replace function public.mf_admin_set_blocked(p_id uuid, p_blocked boolean) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not public.mf_is_admin() then raise exception 'Нет прав'; end if;
  if p_id = auth.uid() then raise exception 'Нельзя удалить самого себя'; end if;
  update public.profiles set blocked = p_blocked where id = p_id;
  update auth.users
     set banned_until = case when p_blocked then now() + interval '100 years' else null end
   where id = p_id;
  if p_blocked then
    begin delete from auth.sessions where user_id = p_id; exception when others then null; end;
    begin delete from auth.refresh_tokens where user_id = p_id::text; exception when others then null; end;
  end if;
end $$;

-- Новый пароль для пользователя.
create or replace function public.mf_admin_set_password(p_id uuid, p_password text) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not public.mf_is_admin() then raise exception 'Нет прав'; end if;
  if length(coalesce(p_password, '')) < 8 then raise exception 'Пароль — минимум 8 символов'; end if;
  update auth.users
     set encrypted_password = extensions.crypt(p_password, extensions.gen_salt('bf')), updated_at = now()
   where id = p_id;
end $$;

-- ---------- 3. Настройки сайта ----------
create table if not exists public.mf_settings (
  key text primary key,
  value jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);
alter table public.mf_settings enable row level security;
drop policy if exists "mf_settings read" on public.mf_settings;
create policy "mf_settings read" on public.mf_settings for select to authenticated using (true);
drop policy if exists "mf_settings write" on public.mf_settings;
create policy "mf_settings write" on public.mf_settings for all to authenticated
  using (public.mf_is_admin()) with check (public.mf_is_admin());
grant select, insert, update, delete on public.mf_settings to authenticated;

-- ---------- 4. Файлы в чате ----------
alter table public.messages add column if not exists file_path text;
alter table public.messages add column if not exists file_type text;
alter table public.messages add column if not exists file_name text;

-- Может ли текущий пользователь видеть комнату чата.
create or replace function public.mf_room_ok(p_room text) returns boolean
language sql stable security definer set search_path = public as $$
  select public.mf_is_member() and (
       public.mf_is_admin()
    or exists (select 1 from public.rooms r where r.id::text = p_room and (r.is_general or r.created_by = auth.uid()))
    or exists (select 1 from public.room_members m where m.room_id::text = p_room and m.user_id = auth.uid())
  );
$$;

insert into storage.buckets (id, name, public, file_size_limit)
values ('chat', 'chat', false, 52428800)
on conflict (id) do update set public = false, file_size_limit = 52428800;

-- Путь файла: <комната>/<пользователь>/<имя файла>
drop policy if exists "mf chat read" on storage.objects;
create policy "mf chat read" on storage.objects for select to authenticated
  using (bucket_id = 'chat' and public.mf_room_ok((storage.foldername(name))[1]));
drop policy if exists "mf chat upload" on storage.objects;
create policy "mf chat upload" on storage.objects for insert to authenticated
  with check (bucket_id = 'chat'
              and (storage.foldername(name))[2] = auth.uid()::text
              and public.mf_room_ok((storage.foldername(name))[1]));
drop policy if exists "mf chat delete" on storage.objects;
create policy "mf chat delete" on storage.objects for delete to authenticated
  using (bucket_id = 'chat' and ((storage.foldername(name))[2] = auth.uid()::text or public.mf_is_admin()));

-- ---------- 5. Защита данных ----------
-- Для каждой таблицы задаём точные правила. Политики «mf …» одновременно разрешающие и
-- ограничивающие (restrictive), поэтому действуют именно они, какие бы старые правила ни были.

-- Новые аккаунты (кроме созданных администратором) всегда получают роль «ждёт подтверждения».
create or replace function public.mf_profile_new() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if not public.mf_is_admin() then new.role := 'pending'; new.blocked := false; end if;
  return new;
end $$;
drop trigger if exists mf_profile_new on public.profiles;
create trigger mf_profile_new before insert on public.profiles
  for each row execute function public.mf_profile_new();

create or replace function public.mf_teaches(p_subject bigint) returns boolean
language sql stable security definer set search_path = public as $$
  select public.mf_is_member() and exists (
    select 1 from public.subjects s
    where s.id = p_subject and (s.teacher_id = auth.uid() or auth.uid() = any (s.teacher_ids))
  );
$$;
create or replace function public.mf_room_owner(p_room bigint) returns boolean
language sql stable security definer set search_path = public as $$
  select public.mf_is_member() and exists (select 1 from public.rooms r where r.id = p_room and r.created_by = auth.uid());
$$;

-- Преподаватель меняет у своего предмета только силлабус; остальное — администратор.
create or replace function public.mf_guard_subject() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is not null and not public.mf_is_admin() then
    if new.name is distinct from old.name or new.dept is distinct from old.dept
       or new.teacher_id is distinct from old.teacher_id or new.id is distinct from old.id
       or new.grp is distinct from old.grp or new.teachers is distinct from old.teachers
       or new.teacher_ids is distinct from old.teacher_ids then
      raise exception 'Преподаватель может менять только силлабус';
    end if;
  end if;
  return new;
end $$;
drop trigger if exists mf_guard_subject on public.subjects;
create trigger mf_guard_subject before update on public.subjects
  for each row execute function public.mf_guard_subject();

-- Баллы: дневные 0–10, рубежи и экзамен 0–100; рубеж 1 открывается через 8 недель,
-- рубеж 2 и экзамен — через 16 недель от начала семестра (администратор может всегда).
create or replace function public.mf_guard_grade() returns trigger
language plpgsql security definer set search_path = public as $$
declare v_start date; v_today date := (now() at time zone 'Asia/Dushanbe')::date;
begin
  if new.kind = 'w' and (new.value < 0 or new.value > 10) then raise exception 'Дневной балл — от 0 до 10'; end if;
  if new.kind in ('r1', 'r2', 'ex') and (new.value < 0 or new.value > 100) then raise exception 'Рубеж и экзамен — от 0 до 100'; end if;
  if auth.uid() is not null and not public.mf_is_admin() and new.kind in ('r1', 'r2', 'ex') then
    begin
      select (value->>'start')::date into v_start from public.mf_settings where key = 'semester';
    exception when others then v_start := null;
    end;
    if v_start is not null then
      if new.kind = 'r1' and v_today < v_start + 56 then
        raise exception 'Рубеж 1 откроется %', to_char(v_start + 56, 'DD.MM.YYYY');
      end if;
      if new.kind in ('r2', 'ex') and v_today < v_start + 112 then
        raise exception 'Рубеж 2 и экзамен откроются %', to_char(v_start + 112, 'DD.MM.YYYY');
      end if;
    end if;
  end if;
  return new;
end $$;
drop trigger if exists mf_guard_grade on public.grades;
create trigger mf_guard_grade before insert or update on public.grades
  for each row execute function public.mf_guard_grade();

-- Создаёт пару политик «разрешающая + ограничивающая» с одним условием.
create or replace function public.mf_pol(p_table text, p_cmd text, p_using text, p_check text)
returns void language plpgsql as $$
declare n text := 'mf ' || p_table || ' ' || lower(p_cmd);
begin
  execute format('alter table public.%I enable row level security', p_table);
  execute format('drop policy if exists %I on public.%I', n, p_table);
  execute format('drop policy if exists %I on public.%I', n || ' strict', p_table);
  if p_cmd = 'INSERT' then
    execute format('create policy %I on public.%I for insert to authenticated with check (%s)', n, p_table, p_check);
    execute format('create policy %I on public.%I as restrictive for insert to authenticated with check (%s)', n || ' strict', p_table, p_check);
  elsif p_cmd = 'UPDATE' then
    execute format('create policy %I on public.%I for update to authenticated using (%s) with check (%s)', n, p_table, p_using, p_check);
    execute format('create policy %I on public.%I as restrictive for update to authenticated using (%s) with check (%s)', n || ' strict', p_table, p_using, p_check);
  else
    execute format('create policy %I on public.%I for %s to authenticated using (%s)', n, p_table, lower(p_cmd), p_using);
    execute format('create policy %I on public.%I as restrictive for %s to authenticated using (%s)', n || ' strict', p_table, lower(p_cmd), p_using);
  end if;
end $$;
revoke all on function public.mf_pol(text, text, text, text) from public, anon, authenticated;

-- профили: свой профиль видят все, остальных — только подтверждённые пользователи
do $$ begin
  perform public.mf_pol('profiles', 'SELECT', 'id = auth.uid() or public.mf_is_member()', null);
  perform public.mf_pol('profiles', 'UPDATE', 'id = auth.uid() or public.mf_is_admin()', 'id = auth.uid() or public.mf_is_admin()');
  perform public.mf_pol('profiles', 'DELETE', 'public.mf_is_admin()', null);
  -- предметы
  perform public.mf_pol('subjects', 'SELECT', 'public.mf_is_member()', null);
  perform public.mf_pol('subjects', 'INSERT', null, 'public.mf_is_admin()');
  perform public.mf_pol('subjects', 'UPDATE', 'public.mf_is_admin() or public.mf_teaches(id)', 'public.mf_is_admin() or public.mf_teaches(id)');
  perform public.mf_pol('subjects', 'DELETE', 'public.mf_is_admin()', null);
  -- списки студентов по предметам
  perform public.mf_pol('enrollments', 'SELECT', 'public.mf_is_admin() or public.mf_teaches(subject_id) or (student_id = auth.uid() and public.mf_is_member())', null);
  perform public.mf_pol('enrollments', 'INSERT', null, 'public.mf_is_admin() or public.mf_teaches(subject_id)');
  perform public.mf_pol('enrollments', 'UPDATE', 'public.mf_is_admin() or public.mf_teaches(subject_id)', 'public.mf_is_admin() or public.mf_teaches(subject_id)');
  perform public.mf_pol('enrollments', 'DELETE', 'public.mf_is_admin() or public.mf_teaches(subject_id)', null);
  -- баллы: студент видит только свои, преподаватель — только по своим предметам
  perform public.mf_pol('grades', 'SELECT', 'public.mf_is_admin() or public.mf_teaches(subject_id) or (student_id = auth.uid() and public.mf_is_member())', null);
  perform public.mf_pol('grades', 'INSERT', null, 'public.mf_is_admin() or public.mf_teaches(subject_id)');
  perform public.mf_pol('grades', 'UPDATE', 'public.mf_is_admin() or public.mf_teaches(subject_id)', 'public.mf_is_admin() or public.mf_teaches(subject_id)');
  perform public.mf_pol('grades', 'DELETE', 'public.mf_is_admin() or public.mf_teaches(subject_id)', null);
  -- чат: комнаты и сообщения видят только участники
  perform public.mf_pol('rooms', 'SELECT', 'public.mf_room_ok(id::text)', null);
  perform public.mf_pol('rooms', 'INSERT', null, 'public.mf_is_member() and coalesce(created_by, auth.uid()) = auth.uid()');
  perform public.mf_pol('rooms', 'UPDATE', 'public.mf_is_admin() or public.mf_room_owner(id)', 'public.mf_is_admin() or public.mf_room_owner(id)');
  perform public.mf_pol('rooms', 'DELETE', 'public.mf_is_admin() or (public.mf_room_owner(id) and not is_general)', null);
  perform public.mf_pol('room_members', 'SELECT', 'public.mf_room_ok(room_id::text)', null);
  perform public.mf_pol('room_members', 'INSERT', null, 'public.mf_is_admin() or public.mf_room_owner(room_id)');
  perform public.mf_pol('room_members', 'UPDATE', 'public.mf_is_admin()', 'public.mf_is_admin()');
  perform public.mf_pol('room_members', 'DELETE', 'public.mf_is_admin() or public.mf_room_owner(room_id) or (user_id = auth.uid() and public.mf_is_member())', null);
  perform public.mf_pol('messages', 'SELECT', 'public.mf_room_ok(room_id::text)', null);
  perform public.mf_pol('messages', 'INSERT', null, 'public.mf_room_ok(room_id::text) and user_id = auth.uid()');
  perform public.mf_pol('messages', 'UPDATE', 'public.mf_is_admin() or (user_id = auth.uid() and public.mf_is_member())', 'public.mf_is_admin() or (user_id = auth.uid() and public.mf_is_member())');
  perform public.mf_pol('messages', 'DELETE', 'public.mf_is_admin() or (user_id = auth.uid() and public.mf_is_member())', null);
end $$;
-- гостям (без входа) эти таблицы не нужны
revoke all on public.profiles, public.subjects, public.enrollments, public.grades,
  public.rooms, public.room_members, public.messages, public.mf_settings from anon;

-- ---------- 6. Создание аккаунта администратором ----------
-- Аккаунт создаётся прямо в базе: без писем и без лимитов Supabase на регистрацию.
create or replace function public.mf_admin_create_user(
  p_login text, p_password text, p_full_name text, p_role text, p_dept int, p_grp text
) returns uuid
language plpgsql security definer set search_path = public as $$
declare v_id uuid := gen_random_uuid(); v_email text; c text;
begin
  if not public.mf_is_admin() then raise exception 'Нет прав'; end if;
  p_login := lower(trim(coalesce(p_login, '')));
  if p_login !~ '^[a-z0-9._-]{3,30}$' then raise exception 'Логин: латинские буквы, цифры, точка, дефис; 3–30 символов'; end if;
  if length(coalesce(p_password, '')) < 8 then raise exception 'Пароль — минимум 8 символов'; end if;
  if p_role not in ('student', 'teacher', 'admin') then raise exception 'Неверная роль'; end if;
  if trim(coalesce(p_full_name, '')) = '' then raise exception 'Укажите ФИО'; end if;
  v_email := p_login || '@mf.example.com';
  if exists (select 1 from auth.users where lower(email) = v_email)
     or exists (select 1 from public.profiles where lower(login) = p_login) then
    raise exception 'Такой логин уже занят: %', p_login;
  end if;
  insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
                          raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
  values ('00000000-0000-0000-0000-000000000000', v_id, 'authenticated', 'authenticated', v_email,
          extensions.crypt(p_password, extensions.gen_salt('bf')), now(),
          '{"provider":"email","providers":["email"]}'::jsonb,
          jsonb_build_object('full_name', trim(p_full_name)), now(), now());
  -- служебные поля входа должны быть пустой строкой, а не NULL
  for c in select column_name from information_schema.columns
           where table_schema = 'auth' and table_name = 'users'
             and column_name in ('confirmation_token', 'recovery_token', 'email_change_token_new', 'email_change',
                                 'email_change_token_current', 'phone_change', 'phone_change_token', 'reauthentication_token')
  loop
    execute format('update auth.users set %I = coalesce(%I, %L) where id = $1', c, c, '') using v_id;
  end loop;
  if exists (select 1 from information_schema.columns
             where table_schema = 'auth' and table_name = 'identities' and column_name = 'provider_id') then
    insert into auth.identities (provider_id, user_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
    values (v_id::text, v_id, jsonb_build_object('sub', v_id::text, 'email', v_email, 'email_verified', true),
            'email', now(), now(), now());
  else
    execute 'insert into auth.identities (id, user_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
             values ($1, $2, $3, $4, now(), now(), now())'
      using v_id::text, v_id, jsonb_build_object('sub', v_id::text, 'email', v_email), 'email';
  end if;
  perform public.mf_admin_setup_user(v_id, p_login, trim(p_full_name), p_role, p_dept, p_grp);
  return v_id;
end $$;
revoke all on function public.mf_admin_create_user(text, text, text, text, int, text) from public, anon;
grant execute on function public.mf_admin_create_user(text, text, text, text, int, text) to authenticated;
grant execute on function public.mf_teaches(bigint) to authenticated;
grant execute on function public.mf_room_owner(bigint) to authenticated;

-- ---------- 7. Логины и пароли для администратора ----------
create table if not exists public.mf_credentials (
  user_id uuid primary key references auth.users (id) on delete cascade,
  login text,
  password text not null,
  updated_at timestamptz not null default now()
);
alter table public.mf_credentials enable row level security;
drop policy if exists "mf credentials admin" on public.mf_credentials;
create policy "mf credentials admin" on public.mf_credentials for all to authenticated
  using (public.mf_is_admin()) with check (public.mf_is_admin());
revoke all on public.mf_credentials from anon;
grant select, insert, update, delete on public.mf_credentials to authenticated;

-- ---------- supabase-update-6-part1.sql ----------
-- Лёгкий запрос, которым GitHub раз в 3 дня «будит» базу, чтобы Supabase не ставил проект на паузу.
create or replace function public.mf_ping() returns text language sql stable as $$ select 'ok'::text $$;
grant execute on function public.mf_ping() to anon, authenticated;

-- Сколько места занимают файлы (видно только администратору).
create or replace function public.mf_storage_usage() returns table (bucket text, files bigint, bytes bigint)
language sql stable security definer set search_path = public as $$
  select o.bucket_id::text, count(*)::bigint, coalesce(sum((o.metadata->>'size')::bigint), 0)::bigint
  from storage.objects o
  where public.mf_is_admin()
  group by o.bucket_id;
$$;
revoke all on function public.mf_storage_usage() from public, anon;
grant execute on function public.mf_storage_usage() to authenticated;

-- Журнал изменений баллов: кто, когда, что поставил, изменил или удалил.
create table if not exists public.mf_grade_log (
  id bigserial primary key,
  at timestamptz not null default now(),
  actor uuid,
  actor_name text,
  subject_id bigint,
  student_id uuid,
  kind text,
  day date,
  old_value numeric,
  new_value numeric,
  op text
);
create index if not exists mf_grade_log_subject on public.mf_grade_log (subject_id, id desc);
alter table public.mf_grade_log enable row level security;
drop policy if exists "mf grade log read" on public.mf_grade_log;
create policy "mf grade log read" on public.mf_grade_log for select to authenticated
  using (public.mf_is_admin() or public.mf_teaches(subject_id));
revoke all on public.mf_grade_log from anon;
grant select on public.mf_grade_log to authenticated;

create or replace function public.mf_log_grade() returns trigger
language plpgsql security definer set search_path = public as $$
declare v_name text;
begin
  select full_name into v_name from public.profiles where id = auth.uid();
  if tg_op = 'DELETE' then
    insert into public.mf_grade_log (actor, actor_name, subject_id, student_id, kind, day, old_value, new_value, op)
    values (auth.uid(), v_name, old.subject_id, old.student_id, old.kind, old.day, old.value, null, 'D');
    return old;
  end if;
  if tg_op = 'UPDATE' and new.value is not distinct from old.value then return new; end if;
  insert into public.mf_grade_log (actor, actor_name, subject_id, student_id, kind, day, old_value, new_value, op)
  values (auth.uid(), v_name, new.subject_id, new.student_id, new.kind, new.day,
          case when tg_op = 'UPDATE' then old.value end, new.value, left(tg_op, 1));
  return new;
end $$;
drop trigger if exists mf_log_grade on public.grades;
create trigger mf_log_grade after insert or update or delete on public.grades
  for each row execute function public.mf_log_grade();

-- ---------- supabase-update-6-part2.sql ----------
create or replace function public.mf_is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles where id = auth.uid() and role = 'admin' and not blocked)
     and (
       coalesce(auth.jwt() ->> 'aal', 'aal1') = 'aal2'
       or not exists (select 1 from auth.mfa_factors f where f.user_id = auth.uid() and f.status = 'verified')
     );
$$;

-- ---------- supabase-update-7-part1.sql ----------
-- Посещаемость: p — был, a — нб, l — опоздал, e — уважительная причина
create table if not exists public.mf_attendance (
  subject_id bigint not null references public.subjects (id) on delete cascade,
  student_id uuid not null,
  day date not null,
  slot int not null default 0,
  status text not null check (status in ('p', 'a', 'l', 'e')),
  marked_by uuid default auth.uid(),
  at timestamptz not null default now(),
  primary key (subject_id, student_id, day, slot)
);
do $$ begin
  perform public.mf_pol('mf_attendance', 'SELECT', 'public.mf_is_admin() or public.mf_teaches(subject_id) or (student_id = auth.uid() and public.mf_is_member())', null);
  perform public.mf_pol('mf_attendance', 'INSERT', null, 'public.mf_is_admin() or public.mf_teaches(subject_id)');
  perform public.mf_pol('mf_attendance', 'UPDATE', 'public.mf_is_admin() or public.mf_teaches(subject_id)', 'public.mf_is_admin() or public.mf_teaches(subject_id)');
  perform public.mf_pol('mf_attendance', 'DELETE', 'public.mf_is_admin() or public.mf_teaches(subject_id)', null);
end $$;
revoke all on public.mf_attendance from anon;
grant select, insert, update, delete on public.mf_attendance to authenticated;

-- Баллы: rx — пересдача экзамена (0–100), открывается вместе с экзаменом
create or replace function public.mf_guard_grade() returns trigger
language plpgsql security definer set search_path = public as $$
declare v_start date; v_today date := (now() at time zone 'Asia/Dushanbe')::date;
begin
  if new.kind = 'w' and (new.value < 0 or new.value > 10) then raise exception 'Дневной балл — от 0 до 10'; end if;
  if new.kind in ('r1', 'r2', 'ex', 'rx') and (new.value < 0 or new.value > 100) then raise exception 'Рубеж и экзамен — от 0 до 100'; end if;
  if auth.uid() is not null and not public.mf_is_admin() and new.kind in ('r1', 'r2', 'ex', 'rx') then
    begin
      select (value->>'start')::date into v_start from public.mf_settings where key = 'semester';
    exception when others then v_start := null;
    end;
    if v_start is not null then
      if new.kind = 'r1' and v_today < v_start + 56 then
        raise exception 'Рубеж 1 откроется %', to_char(v_start + 56, 'DD.MM.YYYY');
      end if;
      if new.kind in ('r2', 'ex', 'rx') and v_today < v_start + 112 then
        raise exception 'Рубеж 2 и экзамен откроются %', to_char(v_start + 112, 'DD.MM.YYYY');
      end if;
    end if;
  end if;
  return new;
end $$;

-- Расписание сессии: экзамены и пересдачи групп
create table if not exists public.mf_exams (
  id bigserial primary key,
  grp text not null,
  subject_id bigint references public.subjects (id) on delete set null,
  subject_name text not null,
  kind text not null default 'ex' check (kind in ('ex', 'rx')),
  at timestamptz not null,
  room text,
  teacher text,
  note text,
  created_by uuid default auth.uid()
);
create index if not exists mf_exams_grp on public.mf_exams (grp, at);
do $$ begin
  perform public.mf_pol('mf_exams', 'SELECT', 'public.mf_is_member()', null);
  perform public.mf_pol('mf_exams', 'INSERT', null, 'public.mf_is_admin()');
  perform public.mf_pol('mf_exams', 'UPDATE', 'public.mf_is_admin()', 'public.mf_is_admin()');
  perform public.mf_pol('mf_exams', 'DELETE', 'public.mf_is_admin()', null);
end $$;
revoke all on public.mf_exams from anon;
grant select, insert, update, delete on public.mf_exams to authenticated;
grant usage, select on sequence public.mf_exams_id_seq to authenticated;

-- ---------- supabase-update-7-part2.sql ----------
-- Итог и оценка студента по предмету: та же формула, что на сайте
-- итог = (рубеж 1 + рубеж 2) / 2 × 60% + экзамен (или пересдача) × 40%
create or replace function public.mf_totals()
returns table (subject_id bigint, student_id uuid, r1 numeric, r2 numeric, ex numeric, rx numeric, total numeric, mark text, absences bigint)
language sql stable security definer set search_path = public as $$
  with e as (
    select en.subject_id, en.student_id from public.enrollments en
    join public.profiles p on p.id = en.student_id and not p.blocked
  ), g as (
    select gr.subject_id, gr.student_id,
      max(gr.value) filter (where gr.kind = 'r1') r1, max(gr.value) filter (where gr.kind = 'r2') r2,
      max(gr.value) filter (where gr.kind = 'ex') ex, max(gr.value) filter (where gr.kind = 'rx') rx
    from public.grades gr where gr.kind in ('r1', 'r2', 'ex', 'rx') group by 1, 2
  ), a as (
    select at.subject_id, at.student_id, count(*) filter (where at.status = 'a') n
    from public.mf_attendance at group by 1, 2
  ), x as (
    select e.subject_id, e.student_id, g.r1, g.r2, g.ex, g.rx, coalesce(a.n, 0) absences,
      round(((coalesce(g.r1, 0) + coalesce(g.r2, 0)) / 2 * 0.6 + coalesce(g.rx, g.ex, 0) * 0.4)::numeric, 1) total,
      (g.r1 is not null and g.r2 is not null and coalesce(g.rx, g.ex) is not null) done
    from e left join g using (subject_id, student_id) left join a using (subject_id, student_id)
  )
  select subject_id, student_id, r1, r2, ex, rx,
    case when r1 is null and r2 is null and ex is null and rx is null then null else total end,
    case when not done then null when total >= 91 then '5' when total >= 76 then '4' when total >= 51 then '3' when total >= 45 then 'Fx' else 'F' end,
    absences
  from x
  where public.mf_is_admin();
$$;
revoke all on function public.mf_totals() from public, anon;
grant execute on function public.mf_totals() to authenticated;

-- Последнее изменение баллов по каждому предмету (для списка неактивных преподавателей)
create or replace function public.mf_last_entry()
returns table (subject_id bigint, last_at timestamptz)
language sql stable security definer set search_path = public as $$
  select l.subject_id, max(l.at) from public.mf_grade_log l where public.mf_is_admin() group by 1;
$$;
revoke all on function public.mf_last_entry() from public, anon;
grant execute on function public.mf_last_entry() to authenticated;

-- ---------- права на функции ----------
revoke all on function public.mf_admin_setup_user(uuid, text, text, text, int, text) from public, anon;
revoke all on function public.mf_admin_set_blocked(uuid, boolean) from public, anon;
revoke all on function public.mf_admin_set_password(uuid, text) from public, anon;
grant execute on function public.mf_admin_setup_user(uuid, text, text, text, int, text) to authenticated;
grant execute on function public.mf_admin_set_blocked(uuid, boolean) to authenticated;
grant execute on function public.mf_admin_set_password(uuid, text) to authenticated;
grant execute on function public.mf_is_admin() to authenticated;
grant execute on function public.mf_is_member() to authenticated;
grant execute on function public.mf_room_ok(text) to authenticated;

select 'Готово: база обновлена' as result;
