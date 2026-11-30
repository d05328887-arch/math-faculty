-- Обновление 5: логины и пароли видны администратору.
-- Вставьте ВЕСЬ текст и нажмите Run. Последняя строка выводит «Готово: обновление 5».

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

select 'Готово: обновление 5' as result;
