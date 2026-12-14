-- Обновление 18: смена логина любому пользователю (главный администратор и заместители).
-- Заместитель не может менять главного администратора (mf_owner_guard).
create or replace function public.mf_admin_set_login(p_id uuid, p_login text) returns void
language plpgsql security definer set search_path = public as $$
declare v_email text;
begin
  if not public.mf_is_admin() then raise exception 'Нет прав'; end if;
  perform public.mf_owner_guard(p_id);
  p_login := lower(trim(coalesce(p_login, '')));
  if p_login !~ '^[a-z0-9._-]{3,30}$' then raise exception 'Логин: латинские буквы, цифры, точка, дефис; 3–30 символов'; end if;
  if not exists (select 1 from auth.users where id = p_id) then raise exception 'Пользователь не найден'; end if;
  v_email := p_login || '@mf.example.com';
  if exists (select 1 from auth.users where lower(email) = v_email and id <> p_id)
     or exists (select 1 from public.profiles where lower(login) = p_login and id <> p_id) then
    raise exception 'Такой логин уже занят: %', p_login;
  end if;
  update auth.users set email = v_email, updated_at = now() where id = p_id;
  update auth.identities set identity_data = coalesce(identity_data, '{}'::jsonb) || jsonb_build_object('email', v_email), updated_at = now()
   where user_id = p_id and provider = 'email';
  update public.profiles set login = p_login where id = p_id;
  update public.mf_credentials set login = p_login, updated_at = now() where user_id = p_id;
end $$;
revoke all on function public.mf_admin_set_login(uuid, text) from public, anon;
grant execute on function public.mf_admin_set_login(uuid, text) to authenticated;
