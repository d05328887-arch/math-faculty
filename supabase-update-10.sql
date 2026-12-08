-- Обновление 10: записывать и отписывать студентов от предметов может только администратор.
-- Преподаватель видит своих студентов и ставит им баллы, но менять состав группы не может.
alter policy "e_ins" on public.enrollments with check (public.mf_is_admin());
alter policy "mf enrollments insert" on public.enrollments with check (public.mf_is_admin());
alter policy "mf enrollments insert strict" on public.enrollments with check (public.mf_is_admin());
alter policy "e_del" on public.enrollments using (public.mf_is_admin());
alter policy "mf enrollments delete" on public.enrollments using (public.mf_is_admin());
alter policy "mf enrollments delete strict" on public.enrollments using (public.mf_is_admin());
alter policy "mf enrollments update" on public.enrollments using (public.mf_is_admin()) with check (public.mf_is_admin());
alter policy "mf enrollments update strict" on public.enrollments using (public.mf_is_admin()) with check (public.mf_is_admin());

-- Пересдача: разрешить тип оценки rx (раньше база её не принимала).
alter table public.grades drop constraint if exists grades_kind_check;
alter table public.grades add constraint grades_kind_check check (kind = any (array['w','r1','r2','ex','rx']));
