-- Обновление 6, часть 1 из 2: защита от паузы, место для файлов, журнал изменений баллов.
-- Вставьте ВЕСЬ текст и нажмите Run. Последняя строка выводит «Готово: 6, часть 1».

-- Лёгкий запрос, которым GitHub раз в 3 дня «будит» базу, чтобы Supabase не ставил проект на паузу.
create or replace function public.mf_ping() returns text language sql stable as $$ select 'ok'::text $$;
grant execute on function public.mf_ping() to anon, authenticated;

-- Сколько места занимают файлы (видно только администратору).
create or replace function public.mf_storage_usage() returns table (bucket text, files bigint, bytes bigint)
language sql stable security definer set search_path = public as $$
  select o.bucket_id::text, count(*)::bigint, coalesce(sum((o.metadata->>'size')::bigint), 0)::bigint
  from storage.objects o
  where public.mf_is_admin()
  group by o.bucket_id;
$$;
revoke all on function public.mf_storage_usage() from public, anon;
grant execute on function public.mf_storage_usage() to authenticated;

-- Журнал изменений баллов: кто, когда, что поставил, изменил или удалил.
create table if not exists public.mf_grade_log (
  id bigserial primary key,
  at timestamptz not null default now(),
  actor uuid,
  actor_name text,
  subject_id bigint,
  student_id uuid,
  kind text,
  day date,
  old_value numeric,
  new_value numeric,
  op text
);
create index if not exists mf_grade_log_subject on public.mf_grade_log (subject_id, id desc);
alter table public.mf_grade_log enable row level security;
drop policy if exists "mf grade log read" on public.mf_grade_log;
create policy "mf grade log read" on public.mf_grade_log for select to authenticated
  using (public.mf_is_admin() or public.mf_teaches(subject_id));
revoke all on public.mf_grade_log from anon;
grant select on public.mf_grade_log to authenticated;

create or replace function public.mf_log_grade() returns trigger
language plpgsql security definer set search_path = public as $$
declare v_name text;
begin
  select full_name into v_name from public.profiles where id = auth.uid();
  if tg_op = 'DELETE' then
    insert into public.mf_grade_log (actor, actor_name, subject_id, student_id, kind, day, old_value, new_value, op)
    values (auth.uid(), v_name, old.subject_id, old.student_id, old.kind, old.day, old.value, null, 'D');
    return old;
  end if;
  if tg_op = 'UPDATE' and new.value is not distinct from old.value then return new; end if;
  insert into public.mf_grade_log (actor, actor_name, subject_id, student_id, kind, day, old_value, new_value, op)
  values (auth.uid(), v_name, new.subject_id, new.student_id, new.kind, new.day,
          case when tg_op = 'UPDATE' then old.value end, new.value, left(tg_op, 1));
  return new;
end $$;
drop trigger if exists mf_log_grade on public.grades;
create trigger mf_log_grade after insert or update or delete on public.grades
  for each row execute function public.mf_log_grade();

select 'Готово: 6, часть 1' as result;
