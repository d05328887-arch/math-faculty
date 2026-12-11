-- Обновление 15: расписание сессии (даты экзаменов и пересдач) ставят администратор и сотрудники деканата.
-- Список сотрудников деканата ведёт администратор: mf_settings, ключ 'deanat' = ["uuid", ...].

create or replace function public.mf_is_dean()
returns boolean language sql stable security definer set search_path = public as $$
  -- только сотрудники (преподаватель или администратор), не заблокированные, и внесённые в список деканата
  select exists (select 1 from public.profiles p where p.id = auth.uid() and p.role in ('teacher', 'admin') and not p.blocked)
     and exists (select 1 from public.mf_settings s
                  where s.key = 'deanat' and jsonb_typeof(s.value) = 'array' and s.value ? auth.uid()::text)
$$;
revoke all on function public.mf_is_dean() from public, anon;
grant execute on function public.mf_is_dean() to authenticated;

alter policy "mf mf_exams insert" on public.mf_exams with check (public.mf_is_admin() or public.mf_is_dean());
alter policy "mf mf_exams insert strict" on public.mf_exams with check (public.mf_is_admin() or public.mf_is_dean());
alter policy "mf mf_exams update" on public.mf_exams using (public.mf_is_admin() or public.mf_is_dean()) with check (public.mf_is_admin() or public.mf_is_dean());
alter policy "mf mf_exams update strict" on public.mf_exams using (public.mf_is_admin() or public.mf_is_dean()) with check (public.mf_is_admin() or public.mf_is_dean());
alter policy "mf mf_exams delete" on public.mf_exams using (public.mf_is_admin() or public.mf_is_dean());
alter policy "mf mf_exams delete strict" on public.mf_exams using (public.mf_is_admin() or public.mf_is_dean());
