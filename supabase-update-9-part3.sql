-- Обновление 9, часть 3 из 7: домашние задания.
-- Вставьте ВЕСЬ текст и нажмите Run. Последняя строка выводит «Готово: 9, часть 3».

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

select 'Готово: 9, часть 3' as result;
