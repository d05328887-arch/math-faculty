-- Обновление безопасности (декабрь 2026). Общая база для сайта факультета и сайта центров.
-- Выполнять целиком в Supabase → SQL Editor. Ничего не удаляет из данных.

-- 1. Пароль, который человек сам себе поставил, больше не хранится в открытом виде.
--    Раньше он записывался в mf_credentials, и его видел любой администратор.
--    Пароли, выданные администратором, остаются (их нужно передавать людям), а после смены
--    пароля самим человеком запись о нём стирается.
create or replace function public.mf_change_password(p_old text, p_new text)
 returns void
 language plpgsql
 security definer
 set search_path to 'public'
as $function$
declare v_hash text;
begin
  if auth.uid() is null then raise exception 'Нужно войти'; end if;
  select encrypted_password into v_hash from auth.users where id = auth.uid();
  if v_hash is null or extensions.crypt(coalesce(p_old, ''), v_hash) <> v_hash then raise exception 'Старый пароль неверный'; end if;
  if length(coalesce(p_new, '')) < 8 then raise exception 'Пароль — минимум 8 символов'; end if;
  update auth.users set encrypted_password = extensions.crypt(p_new, extensions.gen_salt('bf')), updated_at = now() where id = auth.uid();
  delete from public.mf_credentials where user_id = auth.uid();
end $function$;

-- 2. Старые проверки прав (is_admin / is_member) теперь такие же строгие, как новые (mf_*):
--    удалённый (заблокированный) пользователь сразу теряет доступ, а администратор с включённой
--    двухэтапной проверкой должен её пройти.
create or replace function public.is_admin()
 returns boolean language sql stable security definer set search_path to 'public'
as $function$ select public.mf_is_admin() $function$;

create or replace function public.is_member()
 returns boolean language sql stable security definer set search_path to 'public'
as $function$ select public.mf_is_member() $function$;

-- 3. Служебные функции триггеров и внутренние помощники нельзя вызывать снаружи.
--    Триггеры продолжают работать как раньше.
do $$
declare r record;
begin
  for r in select p.oid::regprocedure f from pg_proc p join pg_namespace n on n.oid = p.pronamespace
           where n.nspname = 'public' and p.prorettype = 'trigger'::regtype loop
    execute format('revoke execute on function %s from public, anon, authenticated', r.f);
  end loop;
end $$;
revoke execute on function public.ofs_bx_mine(text), public.ofs_is_master(text), public.ofs_is_owner(public.ofs_users) from public, anon, authenticated;

-- 4. Сайт центров: пароли офисов — минимум 8 символов.
create or replace function public.ofs_admin_add_office(p_token uuid, p_name text, p_login text, p_password text)
 returns integer language plpgsql security definer set search_path to 'public', 'extensions'
as $function$
declare u public.ofs_users := ofs_auth(p_token); nid int;
begin
  if u.role <> 'admin' then raise exception 'FORBIDDEN'; end if;
  if length(trim(coalesce(p_name,''))) < 2 then raise exception 'NONAME'; end if;
  if length(trim(coalesce(p_login,''))) < 3 or length(coalesce(p_password,'')) < 8 then raise exception 'SHORT'; end if;
  if exists (select 1 from ofs_users where lower(login) = lower(trim(p_login))) then raise exception 'TAKEN'; end if;
  insert into ofs_users(role, office_name, sort, login, pass_hash)
  values ('office', trim(p_name), coalesce((select max(sort) from ofs_users), 0) + 1,
          trim(p_login), crypt(p_password, gen_salt('bf')))
  returning id into nid;
  return nid;
end $function$;

create or replace function public.ofs_admin_add_viewer(p_token uuid, p_name text, p_login text, p_password text, p_region text)
 returns integer language plpgsql security definer set search_path to 'public', 'extensions'
as $function$
declare u public.ofs_users := ofs_auth(p_token); nid int;
begin
  if u.role <> 'admin' then raise exception 'FORBIDDEN'; end if;
  if length(trim(coalesce(p_name,''))) < 2 then raise exception 'NONAME'; end if;
  if length(trim(coalesce(p_region,''))) < 2 then raise exception 'NOREGION'; end if;
  if length(trim(coalesce(p_login,''))) < 3 or length(coalesce(p_password,'')) < 8 then raise exception 'SHORT'; end if;
  if exists (select 1 from ofs_users where lower(login) = lower(trim(p_login))) then raise exception 'TAKEN'; end if;
  insert into ofs_users(role, office_name, sort, login, pass_hash, region)
  values ('viewer', trim(p_name), 1000, trim(p_login), crypt(p_password, gen_salt('bf')), trim(p_region)) returning id into nid;
  return nid;
end $function$;

create or replace function public.ofs_admin_set_cred(p_token uuid, p_user integer, p_login text, p_password text)
 returns void language plpgsql security definer set search_path to 'public', 'extensions'
as $function$
declare u public.ofs_users := ofs_auth(p_token);
begin
  if u.role <> 'admin' then raise exception 'FORBIDDEN'; end if;
  if length(trim(p_login)) < 3 or length(p_password) < 8 then raise exception 'SHORT'; end if;
  if exists (select 1 from ofs_users where lower(login) = lower(trim(p_login)) and id <> p_user) then raise exception 'TAKEN'; end if;
  update ofs_users set login = trim(p_login), pass_hash = crypt(p_password, gen_salt('bf')) where id = p_user;
  delete from ofs_sessions where user_id = p_user and token <> p_token;
end $function$;
