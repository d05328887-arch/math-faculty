-- Обновление 9, часть 6 из 7: анонимная анкета «Преподаватель глазами студентов», пароль в Telegram.
-- Вставьте ВЕСЬ текст и нажмите Run. Последняя строка выводит «Готово: 9, часть 6».

-- Анонимная анкета «Преподаватель глазами студентов»
create table if not exists public.mf_surveys (
  id bigserial primary key,
  title text not null,
  is_open boolean not null default true,
  created_at timestamptz not null default now()
);
-- кто уже ответил (без ответов) — чтобы нельзя было голосовать дважды
create table if not exists public.mf_survey_done (
  survey_id bigint not null references public.mf_surveys (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  subject_id bigint not null,
  teacher_id uuid not null,
  primary key (survey_id, user_id, subject_id, teacher_id)
);
-- сами ответы — без автора и без времени, поэтому анонимны
create table if not exists public.mf_survey_answers (
  id uuid primary key default gen_random_uuid(),
  survey_id bigint not null references public.mf_surveys (id) on delete cascade,
  subject_id bigint,
  teacher_id uuid not null,
  q1 smallint check (q1 between 1 and 5), q2 smallint check (q2 between 1 and 5), q3 smallint check (q3 between 1 and 5),
  q4 smallint check (q4 between 1 and 5), q5 smallint check (q5 between 1 and 5),
  comment text check (char_length(comment) <= 1000)
);
alter table public.mf_surveys enable row level security;
alter table public.mf_survey_done enable row level security;
alter table public.mf_survey_answers enable row level security;
drop policy if exists "mf surveys read" on public.mf_surveys;
create policy "mf surveys read" on public.mf_surveys for select to authenticated using (public.mf_is_member());
drop policy if exists "mf surveys admin" on public.mf_surveys;
create policy "mf surveys admin" on public.mf_surveys for all to authenticated using (public.mf_is_admin()) with check (public.mf_is_admin());
revoke all on public.mf_surveys, public.mf_survey_done, public.mf_survey_answers from anon, authenticated;
grant select, insert, update, delete on public.mf_surveys to authenticated;
grant usage, select on sequence public.mf_surveys_id_seq to authenticated;

-- Что студенту осталось оценить
create or replace function public.mf_survey_todo(p_survey bigint)
returns table (subject_id bigint, subject text, teacher_id uuid, teacher text)
language sql stable security definer set search_path = public as $$
  select s.id, s.name, t.id, t.full_name
  from public.enrollments e
  join public.profiles me on me.id = e.student_id and me.role = 'student' and not me.blocked
  join public.subjects s on s.id = e.subject_id and not s.archived
  join public.profiles t on (t.id = s.teacher_id or t.id = any (s.teacher_ids)) and t.role in ('teacher', 'admin')
  where e.student_id = auth.uid()
    and exists (select 1 from public.mf_surveys v where v.id = p_survey and v.is_open)
    and not exists (select 1 from public.mf_survey_done d where d.survey_id = p_survey and d.user_id = auth.uid() and d.subject_id = s.id and d.teacher_id = t.id)
  order by s.name, t.full_name;
$$;

create or replace function public.mf_survey_submit(p_survey bigint, p_subject bigint, p_teacher uuid, p_q smallint[], p_comment text)
returns void
language plpgsql security definer set search_path = public as $$
begin
  if not exists (select 1 from public.mf_survey_todo(p_survey) x where x.subject_id = p_subject and x.teacher_id = p_teacher) then
    raise exception 'Анкета недоступна или уже заполнена';
  end if;
  if coalesce(array_length(p_q, 1), 0) <> 5 then raise exception 'Ответьте на все вопросы'; end if;
  insert into public.mf_survey_done values (p_survey, auth.uid(), p_subject, p_teacher);
  insert into public.mf_survey_answers (survey_id, subject_id, teacher_id, q1, q2, q3, q4, q5, comment)
  values (p_survey, p_subject, p_teacher, p_q[1], p_q[2], p_q[3], p_q[4], p_q[5], nullif(left(trim(coalesce(p_comment, '')), 1000), ''));
end $$;

-- Итоги: администратор видит всех, преподаватель — только себя и только если ответили ≥ 3 студента
create or replace function public.mf_survey_results(p_survey bigint)
returns table (teacher_id uuid, teacher text, n bigint, q1 numeric, q2 numeric, q3 numeric, q4 numeric, q5 numeric, avg numeric, comments text[])
language sql stable security definer set search_path = public as $$
  select a.teacher_id, p.full_name, count(*),
    round(avg(a.q1), 2), round(avg(a.q2), 2), round(avg(a.q3), 2), round(avg(a.q4), 2), round(avg(a.q5), 2),
    round(avg((a.q1 + a.q2 + a.q3 + a.q4 + a.q5) / 5.0), 2),
    array_remove(array_agg(a.comment order by random()), null)
  from public.mf_survey_answers a left join public.profiles p on p.id = a.teacher_id
  where a.survey_id = p_survey and (public.mf_is_admin() or (a.teacher_id = auth.uid() and public.mf_is_member()))
  group by a.teacher_id, p.full_name
  having public.mf_is_admin() or count(*) >= 3
  order by 9 desc;
$$;
create or replace function public.mf_survey_stats(p_survey bigint) returns jsonb
language sql stable security definer set search_path = public as $$
  select case when public.mf_is_admin() then jsonb_build_object(
    'students', (select count(distinct user_id) from public.mf_survey_done where survey_id = p_survey),
    'answers', (select count(*) from public.mf_survey_answers where survey_id = p_survey)) end;
$$;
revoke all on function public.mf_survey_todo(bigint), public.mf_survey_submit(bigint, bigint, uuid, smallint[], text),
  public.mf_survey_results(bigint), public.mf_survey_stats(bigint) from public, anon;
grant execute on function public.mf_survey_todo(bigint), public.mf_survey_submit(bigint, bigint, uuid, smallint[], text),
  public.mf_survey_results(bigint), public.mf_survey_stats(bigint) to authenticated;

-- отправить человеку его новый пароль в его Telegram (только админ)
create or replace function public.mf_tg_pw(p_user uuid) returns boolean
language plpgsql security definer set search_path = public as $$
declare v_pw text; v_login text;
begin
  if not public.mf_is_admin() then raise exception 'Нет прав'; end if;
  if not exists (select 1 from public.mf_tg where user_id = p_user) then return false; end if;
  select password, login into v_pw, v_login from public.mf_credentials where user_id = p_user;
  if v_pw is null then return false; end if;
  perform public.mf_tg_send(p_user, '🔑 Логин: ' || coalesce(v_login, '') || E'\nНовый пароль: ' || v_pw || E'\nПосле входа его можно сменить в разделе «Профиль».');
  return true;
end $$;
revoke all on function public.mf_tg_pw(uuid) from public, anon;
grant execute on function public.mf_tg_pw(uuid) to authenticated;

select 'Готово: 9, часть 6' as result;
