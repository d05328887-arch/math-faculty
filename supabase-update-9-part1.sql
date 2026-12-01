-- Обновление 9, часть 1 из 7: семестры: архив предметов, переход на новый семестр.
-- Вставьте ВЕСЬ текст и нажмите Run. Последняя строка выводит «Готово: 9, часть 1».

-- Семестр предмета и архив
alter table public.subjects add column if not exists sem text;
alter table public.subjects add column if not exists archived boolean not null default false;

-- В архивных предметах баллы и посещаемость меняет только администратор
create or replace function public.mf_guard_archived() returns trigger
language plpgsql security definer set search_path = public as $$
declare v_sid bigint := case when tg_op = 'DELETE' then old.subject_id else new.subject_id end;
begin
  if auth.uid() is not null and not public.mf_is_admin()
     and exists (select 1 from public.subjects where id = v_sid and archived) then
    raise exception 'Этот предмет в архиве прошлого семестра — менять баллы нельзя';
  end if;
  return case when tg_op = 'DELETE' then old else new end;
end $$;
drop trigger if exists mf_guard_archived on public.grades;
create trigger mf_guard_archived before insert or update or delete on public.grades
  for each row execute function public.mf_guard_archived();
drop trigger if exists mf_guard_archived on public.mf_attendance;
create trigger mf_guard_archived before insert or update or delete on public.mf_attendance
  for each row execute function public.mf_guard_archived();

-- Преподаватель меняет у своего предмета только силлабус
create or replace function public.mf_guard_subject() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is not null and not public.mf_is_admin() then
    if new.name is distinct from old.name or new.dept is distinct from old.dept
       or new.teacher_id is distinct from old.teacher_id or new.id is distinct from old.id
       or new.grp is distinct from old.grp or new.teachers is distinct from old.teachers
       or new.teacher_ids is distinct from old.teacher_ids
       or new.sem is distinct from old.sem or new.archived is distinct from old.archived then
      raise exception 'Преподаватель может менять только силлабус';
    end if;
  end if;
  return new;
end $$;

-- Панель декана считает только текущий (не архивный) семестр
create or replace function public.mf_totals()
returns table (subject_id bigint, student_id uuid, r1 numeric, r2 numeric, ex numeric, rx numeric, total numeric, mark text, absences bigint)
language sql stable security definer set search_path = public as $$
  with e as (
    select en.subject_id, en.student_id from public.enrollments en
    join public.profiles p on p.id = en.student_id and not p.blocked
    join public.subjects s on s.id = en.subject_id and not s.archived
  ), g as (
    select gr.subject_id, gr.student_id,
      max(gr.value) filter (where gr.kind = 'r1') r1, max(gr.value) filter (where gr.kind = 'r2') r2,
      max(gr.value) filter (where gr.kind = 'ex') ex, max(gr.value) filter (where gr.kind = 'rx') rx
    from public.grades gr where gr.kind in ('r1', 'r2', 'ex', 'rx') group by 1, 2
  ), a as (
    select x.subject_id, x.student_id, count(*) filter (where x.status = 'a') n
    from public.mf_attendance x group by 1, 2
  ), t as (
    select e.subject_id, e.student_id, g.r1, g.r2, g.ex, g.rx, coalesce(a.n, 0) absences,
      round(((coalesce(g.r1, 0) + coalesce(g.r2, 0)) / 2 * 0.6 + coalesce(g.rx, g.ex, 0) * 0.4)::numeric, 1) total,
      (g.r1 is not null and g.r2 is not null and coalesce(g.rx, g.ex) is not null) done
    from e left join g using (subject_id, student_id) left join a using (subject_id, student_id)
  )
  select subject_id, student_id, r1, r2, ex, rx,
    case when r1 is null and r2 is null and ex is null and rx is null then null else total end,
    case when not done then null when total >= 91 then '5' when total >= 76 then '4' when total >= 51 then '3' when total >= 45 then 'Fx' else 'F' end,
    absences
  from t
  where public.mf_is_admin();
$$;

select 'Готово: 9, часть 1' as result;
