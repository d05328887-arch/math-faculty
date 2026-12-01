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
--   6) создание аккаунтов прямо из базы (без писем и лимитов) — для добавления целой группы;
--   7) всё из обновлений 6–9: копии, Telegram, журнал, тесты, семестры, домашние задания, кураторы, родители, анкеты, справки.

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

-- ---------- supabase-update-8-part1.sql ----------
create table if not exists public.mf_tests (
  id bigserial primary key,
  subject_id bigint not null references public.subjects (id) on delete cascade,
  title text not null,
  questions jsonb not null default '[]'::jsonb,
  minutes int,
  opens_at timestamptz,
  closes_at timestamptz,
  grade_day date,
  published boolean not null default false,
  created_by uuid default auth.uid(),
  created_at timestamptz not null default now()
);
create table if not exists public.mf_test_attempts (
  id bigserial primary key,
  test_id bigint not null references public.mf_tests (id) on delete cascade,
  student_id uuid not null default auth.uid(),
  started_at timestamptz not null default now(),
  finished_at timestamptz,
  answers jsonb,
  score numeric,
  max numeric,
  unique (test_id, student_id)
);
do $$ begin
  perform public.mf_pol('mf_tests', 'SELECT', 'public.mf_is_admin() or public.mf_teaches(subject_id)', null);
  perform public.mf_pol('mf_tests', 'INSERT', null, 'public.mf_is_admin() or public.mf_teaches(subject_id)');
  perform public.mf_pol('mf_tests', 'UPDATE', 'public.mf_is_admin() or public.mf_teaches(subject_id)', 'public.mf_is_admin() or public.mf_teaches(subject_id)');
  perform public.mf_pol('mf_tests', 'DELETE', 'public.mf_is_admin() or public.mf_teaches(subject_id)', null);
  perform public.mf_pol('mf_test_attempts', 'SELECT', 'student_id = auth.uid() or public.mf_is_admin() or exists (select 1 from public.mf_tests t where t.id = test_id and public.mf_teaches(t.subject_id))', null);
  perform public.mf_pol('mf_test_attempts', 'DELETE', 'public.mf_is_admin() or exists (select 1 from public.mf_tests t where t.id = test_id and public.mf_teaches(t.subject_id))', null);
end $$;
revoke all on public.mf_tests, public.mf_test_attempts from anon;
grant select, insert, update, delete on public.mf_tests to authenticated;
grant select, delete on public.mf_test_attempts to authenticated;
grant usage, select on sequence public.mf_tests_id_seq to authenticated;

-- Тесты, доступные студенту (без вопросов)
create or replace function public.mf_my_tests()
returns table (id bigint, subject_id bigint, subject_name text, title text, minutes int, opens_at timestamptz, closes_at timestamptz,
               n int, started_at timestamptz, finished_at timestamptz, score numeric, max numeric)
language sql stable security definer set search_path = public as $$
  select t.id, t.subject_id, s.name, t.title, t.minutes, t.opens_at, t.closes_at, jsonb_array_length(t.questions),
         a.started_at, a.finished_at, a.score, a.max
  from public.mf_tests t
  join public.subjects s on s.id = t.subject_id
  join public.enrollments en on en.subject_id = t.subject_id and en.student_id = auth.uid()
  left join public.mf_test_attempts a on a.test_id = t.id and a.student_id = auth.uid()
  where t.published and public.mf_is_member()
  order by coalesce(t.closes_at, t.created_at) desc;
$$;

-- Начать тест: вопросы без правильных ответов
create or replace function public.mf_test_start(p_test bigint) returns jsonb
language plpgsql security definer set search_path = public as $$
declare t public.mf_tests; a public.mf_test_attempts;
begin
  select * into t from public.mf_tests where id = p_test and published;
  if t.id is null or not exists (select 1 from public.enrollments where subject_id = t.subject_id and student_id = auth.uid()) or not public.mf_is_member() then
    raise exception 'Тест недоступен';
  end if;
  if t.opens_at is not null and now() < t.opens_at then raise exception 'Тест ещё не открыт'; end if;
  if t.closes_at is not null and now() > t.closes_at then raise exception 'Тест уже закрыт'; end if;
  select * into a from public.mf_test_attempts where test_id = p_test and student_id = auth.uid();
  if a.finished_at is not null then raise exception 'Тест уже пройден'; end if;
  if a.id is null then
    insert into public.mf_test_attempts (test_id, student_id) values (p_test, auth.uid()) returning * into a;
  end if;
  return jsonb_build_object('id', t.id, 'title', t.title, 'minutes', t.minutes, 'started_at', a.started_at, 'now', now(),
    'questions', (select coalesce(jsonb_agg(jsonb_build_object('q', q->'q', 't', q->'t', 'o', q->'o', 'p', q->'p') order by i), '[]'::jsonb)
                  from jsonb_array_elements(t.questions) with ordinality as x(q, i)));
end $$;

-- Сдать тест: проверка на сервере, балл сохраняется; при указанном дне — дневной балл 0–10
create or replace function public.mf_test_submit(p_test bigint, p_answers jsonb) returns jsonb
language plpgsql security definer set search_path = public as $$
declare t public.mf_tests; a public.mf_test_attempts; q jsonb; ans jsonb; i int := 0; pts numeric; sc numeric := 0; mx numeric := 0; ok boolean; v numeric;
begin
  select * into t from public.mf_tests where id = p_test;
  select * into a from public.mf_test_attempts where test_id = p_test and student_id = auth.uid();
  if t.id is null or a.id is null then raise exception 'Сначала начните тест'; end if;
  if a.finished_at is not null then raise exception 'Тест уже пройден'; end if;
  if t.minutes is not null and now() > a.started_at + make_interval(mins => t.minutes + 2) then
    p_answers := '[]'::jsonb; -- время вышло: ответы не засчитываются
  end if;
  for q in select * from jsonb_array_elements(t.questions) loop
    pts := coalesce((q->>'p')::numeric, 1); mx := mx + pts;
    ans := coalesce(p_answers -> i, 'null'::jsonb);
    if q->>'t' = 'text' then
      ok := exists (select 1 from jsonb_array_elements_text(coalesce(q->'a', '[]'::jsonb)) x(v)
                    where lower(trim(x.v)) = lower(trim(coalesce(ans #>> '{}', ''))));
    elsif q->>'t' = 'many' then
      ok := jsonb_typeof(ans) = 'array' and (select coalesce(array_agg(x::int order by x::int), '{}') from jsonb_array_elements_text(ans) x)
                                          = (select coalesce(array_agg(x::int order by x::int), '{}') from jsonb_array_elements_text(coalesce(q->'a', '[]'::jsonb)) x);
    else
      ok := ans is not null and jsonb_typeof(ans) = 'number' and (ans #>> '{}')::int = ((q->'a')->>0)::int;
    end if;
    if ok then sc := sc + pts; end if;
    i := i + 1;
  end loop;
  update public.mf_test_attempts set finished_at = now(), answers = p_answers, score = sc, max = mx where id = a.id;
  if t.grade_day is not null and mx > 0 then
    v := round(sc / mx * 20) / 2; -- 0–10 с шагом 0,5
    insert into public.grades (subject_id, student_id, kind, day, value) values (t.subject_id, auth.uid(), 'w', t.grade_day, v)
    on conflict (subject_id, student_id, kind, day) do update set value = excluded.value;
  end if;
  return jsonb_build_object('score', sc, 'max', mx);
end $$;

revoke all on function public.mf_my_tests(), public.mf_test_start(bigint), public.mf_test_submit(bigint, jsonb) from public, anon;
grant execute on function public.mf_my_tests(), public.mf_test_start(bigint), public.mf_test_submit(bigint, jsonb) to authenticated;

-- ---------- supabase-update-8-part2.sql ----------
create extension if not exists http with schema extensions;
create extension if not exists pg_net;

-- Секреты (токен бота) — без доступа с сайта, только через функции
create table if not exists public.mf_secrets (key text primary key, value text);
alter table public.mf_secrets enable row level security;
revoke all on public.mf_secrets from anon, authenticated;

create table if not exists public.mf_tg (user_id uuid primary key references auth.users (id) on delete cascade, chat_id bigint not null, linked_at timestamptz not null default now());
create table if not exists public.mf_tg_codes (code text primary key, user_id uuid not null, created_at timestamptz not null default now());
alter table public.mf_tg enable row level security;
alter table public.mf_tg_codes enable row level security;
drop policy if exists "mf tg own" on public.mf_tg;
create policy "mf tg own" on public.mf_tg for select to authenticated using (user_id = auth.uid() or public.mf_is_admin());
drop policy if exists "mf tg delete own" on public.mf_tg;
create policy "mf tg delete own" on public.mf_tg for delete to authenticated using (user_id = auth.uid());
revoke all on public.mf_tg, public.mf_tg_codes from anon;
grant select, delete on public.mf_tg to authenticated;

create or replace function public.mf_secret(p_key text) returns text
language sql stable security definer set search_path = public as $$ select value from public.mf_secrets where key = p_key $$;
revoke all on function public.mf_secret(text) from public, anon, authenticated;

-- Отправка сообщения в фоне; ошибки Telegram никогда не мешают сохранению баллов
create or replace function public.mf_tg_post(p_chat text, p_text text) returns void
language plpgsql security definer set search_path = public as $$
declare v_token text := public.mf_secret('tg_token');
begin
  if v_token is null or p_chat is null then return; end if;
  perform net.http_post(url := 'https://api.telegram.org/bot' || v_token || '/sendMessage',
                        body := jsonb_build_object('chat_id', p_chat, 'text', left(p_text, 3500), 'disable_web_page_preview', true));
exception when others then null;
end $$;
create or replace function public.mf_tg_send(p_user uuid, p_text text) returns void
language plpgsql security definer set search_path = public as $$
declare v_chat bigint;
begin
  select chat_id into v_chat from public.mf_tg where user_id = p_user;
  if v_chat is not null then perform public.mf_tg_post(v_chat::text, p_text); end if;
exception when others then null;
end $$;
revoke all on function public.mf_tg_post(text, text), public.mf_tg_send(uuid, text) from public, anon, authenticated;

-- Администратор: подключить бота (токен от @BotFather) и канал для объявлений
create or replace function public.mf_tg_setup(p_token text, p_channel text) returns text
language plpgsql security definer set search_path = public, extensions as $$
declare r extensions.http_response; v_user text;
begin
  if not public.mf_is_admin() then raise exception 'Нет прав'; end if;
  if coalesce(p_token, '') <> '' then
    perform extensions.http_set_curlopt('CURLOPT_TIMEOUT', '8');
    r := extensions.http_get('https://api.telegram.org/bot' || trim(p_token) || '/getMe');
    if r.status <> 200 then raise exception 'Telegram не принял токен. Проверьте его в @BotFather.'; end if;
    v_user := (r.content::jsonb) #>> '{result,username}';
    insert into public.mf_secrets values ('tg_token', trim(p_token)) on conflict (key) do update set value = excluded.value;
    insert into public.mf_secrets values ('tg_bot', v_user) on conflict (key) do update set value = excluded.value;
  end if;
  insert into public.mf_secrets values ('tg_channel', nullif(trim(coalesce(p_channel, '')), '')) on conflict (key) do update set value = excluded.value;
  return coalesce(public.mf_secret('tg_bot'), '');
end $$;
create or replace function public.mf_tg_info() returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object('bot', public.mf_secret('tg_bot'), 'linked', exists (select 1 from public.mf_tg where user_id = auth.uid()),
    'channel', case when public.mf_is_admin() then public.mf_secret('tg_channel') end,
    'users', case when public.mf_is_admin() then (select count(*) from public.mf_tg) end);
$$;

-- Привязка: сайт выдаёт код, человек нажимает Start в боте, сайт проверяет
create or replace function public.mf_tg_link() returns text
language plpgsql security definer set search_path = public as $$
declare v_code text := substr(md5(random()::text || clock_timestamp()::text), 1, 10);
begin
  if not public.mf_is_member() then raise exception 'Нет прав'; end if;
  delete from public.mf_tg_codes where user_id = auth.uid() or created_at < now() - interval '1 day';
  insert into public.mf_tg_codes values (v_code, auth.uid());
  return v_code;
end $$;
create or replace function public.mf_tg_check() returns boolean
language plpgsql security definer set search_path = public, extensions as $$
declare v_token text := public.mf_secret('tg_token'); v_off bigint := coalesce(public.mf_secret('tg_offset')::bigint, 0);
        r extensions.http_response; u jsonb; v_text text; v_uid uuid; v_max bigint := 0;
begin
  if v_token is null or not public.mf_is_member() then return false; end if;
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
create or replace function public.mf_tg_test() returns void
language plpgsql security definer set search_path = public as $$
begin perform public.mf_tg_send(auth.uid(), '🔔 Проверка уведомлений / Санҷиши огоҳиҳо'); end $$;
revoke all on function public.mf_tg_setup(text, text), public.mf_tg_info(), public.mf_tg_link(), public.mf_tg_check(), public.mf_tg_test() from public, anon;
grant execute on function public.mf_tg_setup(text, text), public.mf_tg_info(), public.mf_tg_link(), public.mf_tg_check(), public.mf_tg_test() to authenticated;

-- ---------- supabase-update-8-part3.sql ----------
-- Что отправляем: новые баллы, экзамены, сообщения в группах чата, объявления (в канал)
create or replace function public.mf_tg_on_grade() returns trigger
language plpgsql security definer set search_path = public as $$
declare v_subj text; v_kind text;
begin
  if auth.uid() is not distinct from new.student_id then return new; end if;
  if tg_op = 'UPDATE' and new.value is not distinct from old.value then return new; end if;
  select name into v_subj from public.subjects where id = new.subject_id;
  v_kind := case new.kind when 'w' then 'дневной балл ' || to_char(new.day, 'DD.MM') when 'r1' then 'рубеж 1' when 'r2' then 'рубеж 2'
                          when 'ex' then 'экзамен' when 'rx' then 'пересдача' else new.kind end;
  perform public.mf_tg_send(new.student_id, '📊 ' || coalesce(v_subj, '') || ': ' || v_kind || ' — ' || trim(to_char(new.value, 'FM999990.0')));
  return new;
exception when others then return new;
end $$;
drop trigger if exists mf_tg_grade on public.grades;
create trigger mf_tg_grade after insert or update on public.grades for each row execute function public.mf_tg_on_grade();

create or replace function public.mf_tg_on_exam() returns trigger
language plpgsql security definer set search_path = public as $$
declare p record;
begin
  for p in select id from public.profiles where role = 'student' and not blocked and grp = new.grp loop
    perform public.mf_tg_send(p.id, '📝 ' || case when new.kind = 'rx' then 'Пересдача' else 'Экзамен' end || ': ' || new.subject_name || ' — '
      || to_char(new.at at time zone 'Asia/Dushanbe', 'DD.MM.YYYY HH24:MI') || coalesce(', ауд. ' || new.room, ''));
  end loop;
  return new;
exception when others then return new;
end $$;
drop trigger if exists mf_tg_exam on public.mf_exams;
create trigger mf_tg_exam after insert on public.mf_exams for each row execute function public.mf_tg_on_exam();

create or replace function public.mf_tg_on_message() returns trigger
language plpgsql security definer set search_path = public as $$
declare v_room public.rooms; v_name text; m record;
begin
  select * into v_room from public.rooms where id = new.room_id;
  if v_room.id is null or v_room.is_general then return new; end if;
  select full_name into v_name from public.profiles where id = new.user_id;
  for m in select user_id from public.room_members where room_id = new.room_id and user_id <> new.user_id
           union select v_room.created_by where v_room.created_by is not null and v_room.created_by <> new.user_id loop
    perform public.mf_tg_send(m.user_id, '💬 ' || v_room.name || ' · ' || coalesce(v_name, '') || ': ' || left(coalesce(new.body, ''), 300));
  end loop;
  return new;
exception when others then return new;
end $$;
drop trigger if exists mf_tg_message on public.messages;
create trigger mf_tg_message after insert on public.messages for each row execute function public.mf_tg_on_message();

create or replace function public.mf_tg_on_ann() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  perform public.mf_tg_post(public.mf_secret('tg_channel'), '📢 ' || coalesce(new.body, ''));
  return new;
exception when others then return new;
end $$;
drop trigger if exists mf_tg_ann on public.announcements;
create trigger mf_tg_ann after insert on public.announcements for each row execute function public.mf_tg_on_ann();

-- ---------- supabase-update-9-part1.sql ----------
-- Семестр предмета и архив
alter table public.subjects add column if not exists sem text;
alter table public.subjects add column if not exists archived boolean not null default false;

-- В архивных предметах баллы и посещаемость меняет только администратор
create or replace function public.mf_guard_archived() returns trigger
language plpgsql security definer set search_path = public as $$
declare v_sid bigint := case when tg_op = 'DELETE' then old.subject_id else new.subject_id end;
begin
  if auth.uid() is not null and not public.mf_is_admin()
     and exists (select 1 from public.subjects where id = v_sid and archived) then
    raise exception 'Этот предмет в архиве прошлого семестра — менять баллы нельзя';
  end if;
  return case when tg_op = 'DELETE' then old else new end;
end $$;
drop trigger if exists mf_guard_archived on public.grades;
create trigger mf_guard_archived before insert or update or delete on public.grades
  for each row execute function public.mf_guard_archived();
drop trigger if exists mf_guard_archived on public.mf_attendance;
create trigger mf_guard_archived before insert or update or delete on public.mf_attendance
  for each row execute function public.mf_guard_archived();

-- Преподаватель меняет у своего предмета только силлабус
create or replace function public.mf_guard_subject() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is not null and not public.mf_is_admin() then
    if new.name is distinct from old.name or new.dept is distinct from old.dept
       or new.teacher_id is distinct from old.teacher_id or new.id is distinct from old.id
       or new.grp is distinct from old.grp or new.teachers is distinct from old.teachers
       or new.teacher_ids is distinct from old.teacher_ids
       or new.sem is distinct from old.sem or new.archived is distinct from old.archived then
      raise exception 'Преподаватель может менять только силлабус';
    end if;
  end if;
  return new;
end $$;

-- Панель декана считает только текущий (не архивный) семестр
create or replace function public.mf_totals()
returns table (subject_id bigint, student_id uuid, r1 numeric, r2 numeric, ex numeric, rx numeric, total numeric, mark text, absences bigint)
language sql stable security definer set search_path = public as $$
  with e as (
    select en.subject_id, en.student_id from public.enrollments en
    join public.profiles p on p.id = en.student_id and not p.blocked
    join public.subjects s on s.id = en.subject_id and not s.archived
  ), g as (
    select gr.subject_id, gr.student_id,
      max(gr.value) filter (where gr.kind = 'r1') r1, max(gr.value) filter (where gr.kind = 'r2') r2,
      max(gr.value) filter (where gr.kind = 'ex') ex, max(gr.value) filter (where gr.kind = 'rx') rx
    from public.grades gr where gr.kind in ('r1', 'r2', 'ex', 'rx') group by 1, 2
  ), a as (
    select x.subject_id, x.student_id, count(*) filter (where x.status = 'a') n
    from public.mf_attendance x group by 1, 2
  ), t as (
    select e.subject_id, e.student_id, g.r1, g.r2, g.ex, g.rx, coalesce(a.n, 0) absences,
      round(((coalesce(g.r1, 0) + coalesce(g.r2, 0)) / 2 * 0.6 + coalesce(g.rx, g.ex, 0) * 0.4)::numeric, 1) total,
      (g.r1 is not null and g.r2 is not null and coalesce(g.rx, g.ex) is not null) done
    from e left join g using (subject_id, student_id) left join a using (subject_id, student_id)
  )
  select subject_id, student_id, r1, r2, ex, rx,
    case when r1 is null and r2 is null and ex is null and rx is null then null else total end,
    case when not done then null when total >= 91 then '5' when total >= 76 then '4' when total >= 51 then '3' when total >= 45 then 'Fx' else 'F' end,
    absences
  from t
  where public.mf_is_admin();
$$;

-- ---------- supabase-update-9-part2.sql ----------
-- Смена своего пароля (нужен старый пароль); новый пароль виден администратору
create or replace function public.mf_change_password(p_old text, p_new text) returns void
language plpgsql security definer set search_path = public as $$
declare v_hash text;
begin
  if auth.uid() is null then raise exception 'Нужно войти'; end if;
  select encrypted_password into v_hash from auth.users where id = auth.uid();
  if v_hash is null or extensions.crypt(coalesce(p_old, ''), v_hash) <> v_hash then raise exception 'Старый пароль неверный'; end if;
  if length(coalesce(p_new, '')) < 8 then raise exception 'Пароль — минимум 8 символов'; end if;
  update auth.users set encrypted_password = extensions.crypt(p_new, extensions.gen_salt('bf')), updated_at = now() where id = auth.uid();
  insert into public.mf_credentials (user_id, login, password, updated_at)
  select auth.uid(), login, p_new, now() from public.profiles where id = auth.uid()
  on conflict (user_id) do update set password = excluded.password, updated_at = now();
end $$;
revoke all on function public.mf_change_password(text, text) from public, anon;
grant execute on function public.mf_change_password(text, text) to authenticated;

-- Заявки: pw — забыли пароль (со страницы входа), cert — справка
create table if not exists public.mf_requests (
  id bigserial primary key,
  kind text not null check (kind in ('pw', 'cert')),
  user_id uuid,
  login text, full_name text, grp text,
  cert_type text, qty int, note text,
  status text not null default 'new' check (status in ('new', 'ready', 'done', 'rejected')),
  answer text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.mf_requests enable row level security;
drop policy if exists "mf requests read" on public.mf_requests;
create policy "mf requests read" on public.mf_requests for select to authenticated using (user_id = auth.uid() or public.mf_is_admin());
drop policy if exists "mf requests admin" on public.mf_requests;
create policy "mf requests admin" on public.mf_requests for update to authenticated using (public.mf_is_admin()) with check (public.mf_is_admin());
drop policy if exists "mf requests delete" on public.mf_requests;
create policy "mf requests delete" on public.mf_requests for delete to authenticated using (public.mf_is_admin());
revoke all on public.mf_requests from anon;
grant select, update, delete on public.mf_requests to authenticated;

create or replace function public.mf_request_password(p_login text, p_note text) returns void
language plpgsql security definer set search_path = public as $$
declare v_login text := lower(trim(coalesce(p_login, ''))); p public.profiles;
begin
  if v_login !~ '^[a-z0-9._-]{3,30}$' then raise exception 'Проверьте логин'; end if;
  if (select count(*) from public.mf_requests where kind = 'pw' and login = v_login and created_at > now() - interval '1 day') >= 2
     or (select count(*) from public.mf_requests where kind = 'pw' and created_at > now() - interval '1 hour') >= 100 then
    return; -- заявка уже есть — молча не дублируем
  end if;
  select * into p from public.profiles where login = v_login;
  insert into public.mf_requests (kind, user_id, login, full_name, grp, note)
  values ('pw', p.id, v_login, p.full_name, p.grp, left(coalesce(p_note, ''), 300));
end $$;
grant execute on function public.mf_request_password(text, text) to anon, authenticated;

create or replace function public.mf_request_cert(p_type text, p_qty int, p_note text) returns void
language plpgsql security definer set search_path = public as $$
declare p public.profiles;
begin
  select * into p from public.profiles where id = auth.uid();
  if p.id is null or p.blocked or p.role <> 'student' then raise exception 'Справку может заказать студент'; end if;
  if (select count(*) from public.mf_requests where user_id = p.id and kind = 'cert' and status = 'new') >= 5 then raise exception 'Слишком много заявок в работе'; end if;
  insert into public.mf_requests (kind, user_id, login, full_name, grp, cert_type, qty, note)
  values ('cert', p.id, p.login, p.full_name, p.grp, left(coalesce(p_type, ''), 100), greatest(1, least(coalesce(p_qty, 1), 10)), left(coalesce(p_note, ''), 300));
end $$;
revoke all on function public.mf_request_cert(text, int, text) from public, anon;
grant execute on function public.mf_request_cert(text, int, text) to authenticated;

-- ---------- supabase-update-9-part3.sql ----------
-- Домашние задания: задание со сроком, сдача текста или файла, оценка преподавателем.
create table if not exists public.mf_hw (
  id bigserial primary key,
  subject_id bigint not null references public.subjects (id) on delete cascade,
  title text not null,
  body text,
  due_at timestamptz,
  grade_day date,
  max_points numeric not null default 10,
  created_by uuid default auth.uid(),
  created_at timestamptz not null default now()
);
create table if not exists public.mf_hw_sub (
  id bigserial primary key,
  hw_id bigint not null references public.mf_hw (id) on delete cascade,
  student_id uuid not null default auth.uid(),
  body text,
  file_path text, file_type text, file_name text,
  submitted_at timestamptz not null default now(),
  points numeric,
  comment text,
  graded_at timestamptz,
  unique (hw_id, student_id)
);
create or replace function public.mf_hw_subject(p_hw bigint) returns bigint
language sql stable security definer set search_path = public as $$ select subject_id from public.mf_hw where id = p_hw $$;
create or replace function public.mf_enrolled(p_subject bigint) returns boolean
language sql stable security definer set search_path = public as $$
  select public.mf_is_member() and exists (select 1 from public.enrollments where subject_id = p_subject and student_id = auth.uid());
$$;
grant execute on function public.mf_hw_subject(bigint), public.mf_enrolled(bigint) to authenticated;
do $$ begin
  perform public.mf_pol('mf_hw', 'SELECT', 'public.mf_is_admin() or public.mf_teaches(subject_id) or public.mf_enrolled(subject_id)', null);
  perform public.mf_pol('mf_hw', 'INSERT', null, 'public.mf_is_admin() or public.mf_teaches(subject_id)');
  perform public.mf_pol('mf_hw', 'UPDATE', 'public.mf_is_admin() or public.mf_teaches(subject_id)', 'public.mf_is_admin() or public.mf_teaches(subject_id)');
  perform public.mf_pol('mf_hw', 'DELETE', 'public.mf_is_admin() or public.mf_teaches(subject_id)', null);
  perform public.mf_pol('mf_hw_sub', 'SELECT', 'student_id = auth.uid() or public.mf_is_admin() or public.mf_teaches(public.mf_hw_subject(hw_id))', null);
  perform public.mf_pol('mf_hw_sub', 'INSERT', null, 'student_id = auth.uid() and points is null and graded_at is null and public.mf_enrolled(public.mf_hw_subject(hw_id))');
  perform public.mf_pol('mf_hw_sub', 'UPDATE', '(student_id = auth.uid() and graded_at is null) or public.mf_is_admin() or public.mf_teaches(public.mf_hw_subject(hw_id))',
                                              '(student_id = auth.uid() and points is null and graded_at is null) or public.mf_is_admin() or public.mf_teaches(public.mf_hw_subject(hw_id))');
  perform public.mf_pol('mf_hw_sub', 'DELETE', '(student_id = auth.uid() and graded_at is null) or public.mf_is_admin()', null);
end $$;
revoke all on public.mf_hw, public.mf_hw_sub from anon;
grant select, insert, update, delete on public.mf_hw, public.mf_hw_sub to authenticated;
grant usage, select on sequence public.mf_hw_id_seq, public.mf_hw_sub_id_seq to authenticated;

-- Файлы домашних заданий: <задание>/<студент>/<файл>, до 20 МБ
insert into storage.buckets (id, name, public, file_size_limit) values ('hw', 'hw', false, 20971520)
on conflict (id) do update set public = false, file_size_limit = 20971520;
create or replace function public.mf_hw_file_ok(p_hw text, p_owner text, p_write boolean) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.mf_hw h where h.id::text = p_hw and (
    (p_owner = auth.uid()::text and public.mf_enrolled(h.subject_id))
    or (not p_write and (public.mf_is_admin() or public.mf_teaches(h.subject_id)))));
$$;
grant execute on function public.mf_hw_file_ok(text, text, boolean) to authenticated;
drop policy if exists "mf hw read" on storage.objects;
create policy "mf hw read" on storage.objects for select to authenticated
  using (bucket_id = 'hw' and public.mf_hw_file_ok((storage.foldername(name))[1], (storage.foldername(name))[2], false));
drop policy if exists "mf hw upload" on storage.objects;
create policy "mf hw upload" on storage.objects for insert to authenticated
  with check (bucket_id = 'hw' and public.mf_hw_file_ok((storage.foldername(name))[1], (storage.foldername(name))[2], true));
drop policy if exists "mf hw delete" on storage.objects;
create policy "mf hw delete" on storage.objects for delete to authenticated
  using (bucket_id = 'hw' and ((storage.foldername(name))[2] = auth.uid()::text or public.mf_is_admin()));

-- ---------- supabase-update-9-part4.sql ----------
-- Кураторы групп и доступ для родителей.
create table if not exists public.mf_curators (grp text primary key, teacher_id uuid not null references public.profiles (id) on delete cascade);
alter table public.mf_curators enable row level security;
drop policy if exists "mf curators read" on public.mf_curators;
create policy "mf curators read" on public.mf_curators for select to authenticated using (public.mf_is_member());
drop policy if exists "mf curators admin" on public.mf_curators;
create policy "mf curators admin" on public.mf_curators for all to authenticated using (public.mf_is_admin()) with check (public.mf_is_admin());
revoke all on public.mf_curators from anon;
grant select, insert, update, delete on public.mf_curators to authenticated;
create or replace function public.mf_curates(p_student uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select public.mf_is_member() and exists (select 1 from public.profiles p join public.mf_curators c on c.grp = p.grp
                                           where p.id = p_student and c.teacher_id = auth.uid());
$$;

-- Роль «родитель»
do $$ declare c record; begin
  for c in select conname from pg_constraint where conrelid = 'public.profiles'::regclass and contype = 'c' and pg_get_constraintdef(oid) ilike '%role%' loop
    execute format('alter table public.profiles drop constraint %I', c.conname);
  end loop;
  alter table public.profiles add constraint mf_profiles_role check (role in ('pending', 'student', 'teacher', 'admin', 'parent')) not valid;
end $$;
create table if not exists public.mf_parents (
  parent_id uuid not null references public.profiles (id) on delete cascade,
  student_id uuid not null references public.profiles (id) on delete cascade,
  primary key (parent_id, student_id)
);
alter table public.mf_parents enable row level security;
drop policy if exists "mf parents read" on public.mf_parents;
create policy "mf parents read" on public.mf_parents for select to authenticated using (parent_id = auth.uid() or public.mf_is_admin());
drop policy if exists "mf parents admin" on public.mf_parents;
create policy "mf parents admin" on public.mf_parents for all to authenticated using (public.mf_is_admin()) with check (public.mf_is_admin());
revoke all on public.mf_parents from anon;
grant select, insert, update, delete on public.mf_parents to authenticated;
create or replace function public.mf_parent_of(p_student uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.mf_parents x join public.profiles me on me.id = auth.uid() and me.role = 'parent' and not me.blocked
                 where x.parent_id = auth.uid() and x.student_id = p_student);
$$;
create or replace function public.mf_parent_subject(p_subject bigint) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.enrollments e where e.subject_id = p_subject and public.mf_parent_of(e.student_id));
$$;
create or replace function public.mf_parent_grp(p_grp text) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles s where s.grp = p_grp and public.mf_parent_of(s.id));
$$;
grant execute on function public.mf_curates(uuid), public.mf_parent_of(uuid), public.mf_parent_subject(bigint), public.mf_parent_grp(text) to authenticated;

-- Кто что видит: + куратор своей группы, + родитель своего ребёнка
do $$
declare w text := 'public.mf_is_admin() or public.mf_teaches(subject_id) or (student_id = auth.uid() and public.mf_is_member()) or public.mf_curates(student_id) or public.mf_parent_of(student_id)';
begin
  perform public.mf_pol('profiles', 'SELECT', 'id = auth.uid() or public.mf_is_member() or public.mf_parent_of(id)', null);
  perform public.mf_pol('subjects', 'SELECT', 'public.mf_is_member() or public.mf_parent_subject(id)', null);
  perform public.mf_pol('enrollments', 'SELECT', w, null);
  perform public.mf_pol('grades', 'SELECT', w, null);
  perform public.mf_pol('mf_attendance', 'SELECT', w, null);
  perform public.mf_pol('mf_exams', 'SELECT', 'public.mf_is_member() or public.mf_parent_grp(grp)', null);
end $$;

-- ---------- supabase-update-9-part5.sql ----------
-- Администратор может создавать родителей
create or replace function public.mf_admin_setup_user(
  p_id uuid, p_login text, p_full_name text, p_role text, p_dept int, p_grp text
) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not public.mf_is_admin() then raise exception 'Нет прав'; end if;
  if p_role not in ('student', 'teacher', 'admin', 'parent') then raise exception 'Неверная роль'; end if;
  if not exists (select 1 from auth.users where id = p_id) then raise exception 'Пользователь не найден'; end if;
  update auth.users set email_confirmed_at = coalesce(email_confirmed_at, now()) where id = p_id;
  insert into public.profiles (id, login, full_name, role, dept, grp)
  values (p_id, p_login, p_full_name, p_role, p_dept, nullif(trim(coalesce(p_grp, '')), ''))
  on conflict (id) do update
    set login = excluded.login, full_name = excluded.full_name, role = excluded.role,
        dept = excluded.dept, grp = excluded.grp, blocked = false;
end $$;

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
  if p_role not in ('student', 'teacher', 'admin', 'parent') then raise exception 'Неверная роль'; end if;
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

-- Графики: средний дневной балл и посещаемость по неделям
create or replace function public.mf_weekly()
returns table (wk date, grp text, avg_w numeric, n_w bigint, present bigint, absent bigint)
language sql stable security definer set search_path = public as $$
  with g as (
    select date_trunc('week', gr.day)::date wk, coalesce(s.grp, p.grp, '—') grp, avg(gr.value) a, count(*) n
    from public.grades gr join public.subjects s on s.id = gr.subject_id and not s.archived
    left join public.profiles p on p.id = gr.student_id
    where gr.kind = 'w' and gr.value is not null group by 1, 2
  ), x as (
    select date_trunc('week', at.day)::date wk, coalesce(s.grp, p.grp, '—') grp,
      count(*) filter (where at.status in ('p', 'l')) pr, count(*) filter (where at.status = 'a') ab
    from public.mf_attendance at join public.subjects s on s.id = at.subject_id and not s.archived
    left join public.profiles p on p.id = at.student_id group by 1, 2
  )
  select coalesce(g.wk, x.wk), coalesce(g.grp, x.grp), round(g.a, 2), coalesce(g.n, 0), coalesce(x.pr, 0), coalesce(x.ab, 0)
  from g full join x on x.wk = g.wk and x.grp = g.grp
  where public.mf_is_admin()
  order by 1, 2;
$$;
-- Нагрузка: сколько занятий реально проведено (по журналу посещаемости)
create or replace function public.mf_workload(p_from date, p_to date)
returns table (teacher_id uuid, subject_id bigint, lessons bigint)
language sql stable security definer set search_path = public as $$
  select marked_by, subject_id, count(distinct (day, slot))
  from public.mf_attendance
  where public.mf_is_admin() and marked_by is not null and day between p_from and p_to
  group by 1, 2;
$$;
revoke all on function public.mf_weekly(), public.mf_workload(date, date) from public, anon;
grant execute on function public.mf_weekly(), public.mf_workload(date, date) to authenticated;

-- ---------- supabase-update-9-part6.sql ----------
-- Анонимная анкета «Преподаватель глазами студентов»
create table if not exists public.mf_surveys (
  id bigserial primary key,
  title text not null,
  is_open boolean not null default true,
  created_at timestamptz not null default now()
);
-- кто уже ответил (без ответов) — чтобы нельзя было голосовать дважды
create table if not exists public.mf_survey_done (
  survey_id bigint not null references public.mf_surveys (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  subject_id bigint not null,
  teacher_id uuid not null,
  primary key (survey_id, user_id, subject_id, teacher_id)
);
-- сами ответы — без автора и без времени, поэтому анонимны
create table if not exists public.mf_survey_answers (
  id uuid primary key default gen_random_uuid(),
  survey_id bigint not null references public.mf_surveys (id) on delete cascade,
  subject_id bigint,
  teacher_id uuid not null,
  q1 smallint check (q1 between 1 and 5), q2 smallint check (q2 between 1 and 5), q3 smallint check (q3 between 1 and 5),
  q4 smallint check (q4 between 1 and 5), q5 smallint check (q5 between 1 and 5),
  comment text check (char_length(comment) <= 1000)
);
alter table public.mf_surveys enable row level security;
alter table public.mf_survey_done enable row level security;
alter table public.mf_survey_answers enable row level security;
drop policy if exists "mf surveys read" on public.mf_surveys;
create policy "mf surveys read" on public.mf_surveys for select to authenticated using (public.mf_is_member());
drop policy if exists "mf surveys admin" on public.mf_surveys;
create policy "mf surveys admin" on public.mf_surveys for all to authenticated using (public.mf_is_admin()) with check (public.mf_is_admin());
revoke all on public.mf_surveys, public.mf_survey_done, public.mf_survey_answers from anon, authenticated;
grant select, insert, update, delete on public.mf_surveys to authenticated;
grant usage, select on sequence public.mf_surveys_id_seq to authenticated;

-- Что студенту осталось оценить
create or replace function public.mf_survey_todo(p_survey bigint)
returns table (subject_id bigint, subject text, teacher_id uuid, teacher text)
language sql stable security definer set search_path = public as $$
  select s.id, s.name, t.id, t.full_name
  from public.enrollments e
  join public.profiles me on me.id = e.student_id and me.role = 'student' and not me.blocked
  join public.subjects s on s.id = e.subject_id and not s.archived
  join public.profiles t on (t.id = s.teacher_id or t.id = any (s.teacher_ids)) and t.role in ('teacher', 'admin')
  where e.student_id = auth.uid()
    and exists (select 1 from public.mf_surveys v where v.id = p_survey and v.is_open)
    and not exists (select 1 from public.mf_survey_done d where d.survey_id = p_survey and d.user_id = auth.uid() and d.subject_id = s.id and d.teacher_id = t.id)
  order by s.name, t.full_name;
$$;

create or replace function public.mf_survey_submit(p_survey bigint, p_subject bigint, p_teacher uuid, p_q smallint[], p_comment text)
returns void
language plpgsql security definer set search_path = public as $$
begin
  if not exists (select 1 from public.mf_survey_todo(p_survey) x where x.subject_id = p_subject and x.teacher_id = p_teacher) then
    raise exception 'Анкета недоступна или уже заполнена';
  end if;
  if coalesce(array_length(p_q, 1), 0) <> 5 then raise exception 'Ответьте на все вопросы'; end if;
  insert into public.mf_survey_done values (p_survey, auth.uid(), p_subject, p_teacher);
  insert into public.mf_survey_answers (survey_id, subject_id, teacher_id, q1, q2, q3, q4, q5, comment)
  values (p_survey, p_subject, p_teacher, p_q[1], p_q[2], p_q[3], p_q[4], p_q[5], nullif(left(trim(coalesce(p_comment, '')), 1000), ''));
end $$;

-- Итоги: администратор видит всех, преподаватель — только себя и только если ответили ≥ 3 студента
create or replace function public.mf_survey_results(p_survey bigint)
returns table (teacher_id uuid, teacher text, n bigint, q1 numeric, q2 numeric, q3 numeric, q4 numeric, q5 numeric, avg numeric, comments text[])
language sql stable security definer set search_path = public as $$
  select a.teacher_id, p.full_name, count(*),
    round(avg(a.q1), 2), round(avg(a.q2), 2), round(avg(a.q3), 2), round(avg(a.q4), 2), round(avg(a.q5), 2),
    round(avg((a.q1 + a.q2 + a.q3 + a.q4 + a.q5) / 5.0), 2),
    array_remove(array_agg(a.comment order by random()), null)
  from public.mf_survey_answers a left join public.profiles p on p.id = a.teacher_id
  where a.survey_id = p_survey and (public.mf_is_admin() or (a.teacher_id = auth.uid() and public.mf_is_member()))
  group by a.teacher_id, p.full_name
  having public.mf_is_admin() or count(*) >= 3
  order by 9 desc;
$$;
create or replace function public.mf_survey_stats(p_survey bigint) returns jsonb
language sql stable security definer set search_path = public as $$
  select case when public.mf_is_admin() then jsonb_build_object(
    'students', (select count(distinct user_id) from public.mf_survey_done where survey_id = p_survey),
    'answers', (select count(*) from public.mf_survey_answers where survey_id = p_survey)) end;
$$;
revoke all on function public.mf_survey_todo(bigint), public.mf_survey_submit(bigint, bigint, uuid, smallint[], text),
  public.mf_survey_results(bigint), public.mf_survey_stats(bigint) from public, anon;
grant execute on function public.mf_survey_todo(bigint), public.mf_survey_submit(bigint, bigint, uuid, smallint[], text),
  public.mf_survey_results(bigint), public.mf_survey_stats(bigint) to authenticated;

-- отправить человеку его новый пароль в его Telegram (только админ)
create or replace function public.mf_tg_pw(p_user uuid) returns boolean
language plpgsql security definer set search_path = public as $$
declare v_pw text; v_login text;
begin
  if not public.mf_is_admin() then raise exception 'Нет прав'; end if;
  if not exists (select 1 from public.mf_tg where user_id = p_user) then return false; end if;
  select password, login into v_pw, v_login from public.mf_credentials where user_id = p_user;
  if v_pw is null then return false; end if;
  perform public.mf_tg_send(p_user, '🔑 Логин: ' || coalesce(v_login, '') || E'\nНовый пароль: ' || v_pw || E'\nПосле входа его можно сменить в разделе «Профиль».');
  return true;
end $$;
revoke all on function public.mf_tg_pw(uuid) from public, anon;
grant execute on function public.mf_tg_pw(uuid) to authenticated;

-- ---------- supabase-update-9-part7.sql ----------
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
