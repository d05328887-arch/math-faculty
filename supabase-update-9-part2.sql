-- Обновление 9, часть 2 из 7: смена пароля, «Забыли пароль?», заявки на справки.
-- Вставьте ВЕСЬ текст и нажмите Run. Последняя строка выводит «Готово: 9, часть 2».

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

select 'Готово: 9, часть 2' as result;
