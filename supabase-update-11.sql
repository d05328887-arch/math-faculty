-- Обновление 11: файлы предметов (силлабус, КТМ, файлы к домашним заданиям и тестам).
-- Загружать и удалять может администратор и преподаватель предмета, смотреть — ещё студенты предмета и их родители.
create or replace function public.mf_course_ok(p_sid text, p_write boolean)
returns boolean language plpgsql stable security definer set search_path to 'public' as $$
declare v bigint;
begin
  if p_sid is null or p_sid !~ '^[0-9]{1,18}$' then return false; end if;
  v := p_sid::bigint;
  if public.mf_is_admin() or public.mf_teaches(v) then return true; end if;
  if p_write then return false; end if;
  return public.mf_enrolled(v) or public.mf_parent_subject(v);
end $$;

create table if not exists public.mf_files (
  id bigint generated always as identity primary key,
  subject_id bigint not null references public.subjects(id) on delete cascade,
  kind text not null check (kind in ('syl','ktm','hw','test')),
  ref_id bigint,
  path text not null unique,
  name text not null,
  mime text,
  size bigint,
  uploaded_by uuid default auth.uid(),
  created_at timestamptz not null default now()
);
create index if not exists mf_files_subject on public.mf_files(subject_id, kind);
alter table public.mf_files enable row level security;
drop policy if exists "mf files select" on public.mf_files;
drop policy if exists "mf files insert" on public.mf_files;
drop policy if exists "mf files delete" on public.mf_files;
create policy "mf files select" on public.mf_files for select using (public.mf_course_ok(subject_id::text, false));
create policy "mf files insert" on public.mf_files for insert with check (public.mf_course_ok(subject_id::text, true) and uploaded_by = auth.uid());
create policy "mf files delete" on public.mf_files for delete using (public.mf_course_ok(subject_id::text, true));
grant select, insert, delete on public.mf_files to authenticated;

insert into storage.buckets (id, name, public, file_size_limit) values ('course', 'course', false, 20971520)
on conflict (id) do update set file_size_limit = excluded.file_size_limit;
drop policy if exists "mf course read" on storage.objects;
drop policy if exists "mf course upload" on storage.objects;
drop policy if exists "mf course delete" on storage.objects;
create policy "mf course read" on storage.objects for select using (bucket_id = 'course' and public.mf_course_ok((storage.foldername(name))[1], false));
create policy "mf course upload" on storage.objects for insert with check (bucket_id = 'course' and public.mf_course_ok((storage.foldername(name))[1], true));
create policy "mf course delete" on storage.objects for delete using (bucket_id = 'course' and public.mf_course_ok((storage.foldername(name))[1], true));
