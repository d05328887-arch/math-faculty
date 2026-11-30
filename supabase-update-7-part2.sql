-- Обновление 7, часть 2 из 2: панель декана (итоги по предметам и студенты в зоне риска).
-- Вставьте ВЕСЬ текст и нажмите Run. Последняя строка выводит «Готово: 7, часть 2».

-- Итог и оценка студента по предмету: та же формула, что на сайте
-- итог = (рубеж 1 + рубеж 2) / 2 × 60% + экзамен (или пересдача) × 40%
create or replace function public.mf_totals()
returns table (subject_id bigint, student_id uuid, r1 numeric, r2 numeric, ex numeric, rx numeric, total numeric, mark text, absences bigint)
language sql stable security definer set search_path = public as $$
  with e as (
    select en.subject_id, en.student_id from public.enrollments en
    join public.profiles p on p.id = en.student_id and not p.blocked
  ), g as (
    select gr.subject_id, gr.student_id,
      max(gr.value) filter (where gr.kind = 'r1') r1, max(gr.value) filter (where gr.kind = 'r2') r2,
      max(gr.value) filter (where gr.kind = 'ex') ex, max(gr.value) filter (where gr.kind = 'rx') rx
    from public.grades gr where gr.kind in ('r1', 'r2', 'ex', 'rx') group by 1, 2
  ), a as (
    select at.subject_id, at.student_id, count(*) filter (where at.status = 'a') n
    from public.mf_attendance at group by 1, 2
  ), x as (
    select e.subject_id, e.student_id, g.r1, g.r2, g.ex, g.rx, coalesce(a.n, 0) absences,
      round(((coalesce(g.r1, 0) + coalesce(g.r2, 0)) / 2 * 0.6 + coalesce(g.rx, g.ex, 0) * 0.4)::numeric, 1) total,
      (g.r1 is not null and g.r2 is not null and coalesce(g.rx, g.ex) is not null) done
    from e left join g using (subject_id, student_id) left join a using (subject_id, student_id)
  )
  select subject_id, student_id, r1, r2, ex, rx,
    case when r1 is null and r2 is null and ex is null and rx is null then null else total end,
    case when not done then null when total >= 91 then '5' when total >= 76 then '4' when total >= 51 then '3' when total >= 45 then 'Fx' else 'F' end,
    absences
  from x
  where public.mf_is_admin();
$$;
revoke all on function public.mf_totals() from public, anon;
grant execute on function public.mf_totals() to authenticated;

-- Последнее изменение баллов по каждому предмету (для списка неактивных преподавателей)
create or replace function public.mf_last_entry()
returns table (subject_id bigint, last_at timestamptz)
language sql stable security definer set search_path = public as $$
  select l.subject_id, max(l.at) from public.mf_grade_log l where public.mf_is_admin() group by 1;
$$;
revoke all on function public.mf_last_entry() from public, anon;
grant execute on function public.mf_last_entry() to authenticated;

select 'Готово: 7, часть 2' as result;
