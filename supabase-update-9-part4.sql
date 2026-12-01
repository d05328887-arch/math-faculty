-- Обновление 9, часть 4 из 7: кураторы групп, доступ для родителей.
-- Вставьте ВЕСЬ текст и нажмите Run. Последняя строка выводит «Готово: 9, часть 4».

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

select 'Готово: 9, часть 4' as result;
