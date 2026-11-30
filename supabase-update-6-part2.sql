-- Обновление 6, часть 2 из 2: двухэтапный вход администратора.
-- Если администратор включил код из приложения, его права работают только после ввода кода.
-- Вставьте ВЕСЬ текст и нажмите Run. Последняя строка выводит «Готово: 6, часть 2».

create or replace function public.mf_is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles where id = auth.uid() and role = 'admin' and not blocked)
     and (
       coalesce(auth.jwt() ->> 'aal', 'aal1') = 'aal2'
       or not exists (select 1 from auth.mfa_factors f where f.user_id = auth.uid() and f.status = 'verified')
     );
$$;

select 'Готово: 6, часть 2' as result;
