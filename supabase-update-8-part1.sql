-- Обновление 8, часть 1 из 3: онлайн-тесты.
-- Студент не видит правильных ответов: вопросы ему выдаёт и проверяет функция в базе.
-- Вставьте ВЕСЬ текст и нажмите Run. Последняя строка выводит «Готово: 8, часть 1».

create table if not exists public.mf_tests (
  id bigserial primary key,
  subject_id bigint not null references public.subjects (id) on delete cascade,
  title text not null,
  questions jsonb not null default '[]'::jsonb,
  minutes int,
  opens_at timestamptz,
  closes_at timestamptz,
  grade_day date,
  published boolean not null default false,
  created_by uuid default auth.uid(),
  created_at timestamptz not null default now()
);
create table if not exists public.mf_test_attempts (
  id bigserial primary key,
  test_id bigint not null references public.mf_tests (id) on delete cascade,
  student_id uuid not null default auth.uid(),
  started_at timestamptz not null default now(),
  finished_at timestamptz,
  answers jsonb,
  score numeric,
  max numeric,
  unique (test_id, student_id)
);
do $$ begin
  perform public.mf_pol('mf_tests', 'SELECT', 'public.mf_is_admin() or public.mf_teaches(subject_id)', null);
  perform public.mf_pol('mf_tests', 'INSERT', null, 'public.mf_is_admin() or public.mf_teaches(subject_id)');
  perform public.mf_pol('mf_tests', 'UPDATE', 'public.mf_is_admin() or public.mf_teaches(subject_id)', 'public.mf_is_admin() or public.mf_teaches(subject_id)');
  perform public.mf_pol('mf_tests', 'DELETE', 'public.mf_is_admin() or public.mf_teaches(subject_id)', null);
  perform public.mf_pol('mf_test_attempts', 'SELECT', 'student_id = auth.uid() or public.mf_is_admin() or exists (select 1 from public.mf_tests t where t.id = test_id and public.mf_teaches(t.subject_id))', null);
  perform public.mf_pol('mf_test_attempts', 'DELETE', 'public.mf_is_admin() or exists (select 1 from public.mf_tests t where t.id = test_id and public.mf_teaches(t.subject_id))', null);
end $$;
revoke all on public.mf_tests, public.mf_test_attempts from anon;
grant select, insert, update, delete on public.mf_tests to authenticated;
grant select, delete on public.mf_test_attempts to authenticated;
grant usage, select on sequence public.mf_tests_id_seq to authenticated;

-- Тесты, доступные студенту (без вопросов)
create or replace function public.mf_my_tests()
returns table (id bigint, subject_id bigint, subject_name text, title text, minutes int, opens_at timestamptz, closes_at timestamptz,
               n int, started_at timestamptz, finished_at timestamptz, score numeric, max numeric)
language sql stable security definer set search_path = public as $$
  select t.id, t.subject_id, s.name, t.title, t.minutes, t.opens_at, t.closes_at, jsonb_array_length(t.questions),
         a.started_at, a.finished_at, a.score, a.max
  from public.mf_tests t
  join public.subjects s on s.id = t.subject_id
  join public.enrollments en on en.subject_id = t.subject_id and en.student_id = auth.uid()
  left join public.mf_test_attempts a on a.test_id = t.id and a.student_id = auth.uid()
  where t.published and public.mf_is_member()
  order by coalesce(t.closes_at, t.created_at) desc;
$$;

-- Начать тест: вопросы без правильных ответов
create or replace function public.mf_test_start(p_test bigint) returns jsonb
language plpgsql security definer set search_path = public as $$
declare t public.mf_tests; a public.mf_test_attempts;
begin
  select * into t from public.mf_tests where id = p_test and published;
  if t.id is null or not exists (select 1 from public.enrollments where subject_id = t.subject_id and student_id = auth.uid()) or not public.mf_is_member() then
    raise exception 'Тест недоступен';
  end if;
  if t.opens_at is not null and now() < t.opens_at then raise exception 'Тест ещё не открыт'; end if;
  if t.closes_at is not null and now() > t.closes_at then raise exception 'Тест уже закрыт'; end if;
  select * into a from public.mf_test_attempts where test_id = p_test and student_id = auth.uid();
  if a.finished_at is not null then raise exception 'Тест уже пройден'; end if;
  if a.id is null then
    insert into public.mf_test_attempts (test_id, student_id) values (p_test, auth.uid()) returning * into a;
  end if;
  return jsonb_build_object('id', t.id, 'title', t.title, 'minutes', t.minutes, 'started_at', a.started_at, 'now', now(),
    'questions', (select coalesce(jsonb_agg(jsonb_build_object('q', q->'q', 't', q->'t', 'o', q->'o', 'p', q->'p') order by i), '[]'::jsonb)
                  from jsonb_array_elements(t.questions) with ordinality as x(q, i)));
end $$;

-- Сдать тест: проверка на сервере, балл сохраняется; при указанном дне — дневной балл 0–10
create or replace function public.mf_test_submit(p_test bigint, p_answers jsonb) returns jsonb
language plpgsql security definer set search_path = public as $$
declare t public.mf_tests; a public.mf_test_attempts; q jsonb; ans jsonb; i int := 0; pts numeric; sc numeric := 0; mx numeric := 0; ok boolean; v numeric;
begin
  select * into t from public.mf_tests where id = p_test;
  select * into a from public.mf_test_attempts where test_id = p_test and student_id = auth.uid();
  if t.id is null or a.id is null then raise exception 'Сначала начните тест'; end if;
  if a.finished_at is not null then raise exception 'Тест уже пройден'; end if;
  if t.minutes is not null and now() > a.started_at + make_interval(mins => t.minutes + 2) then
    p_answers := '[]'::jsonb; -- время вышло: ответы не засчитываются
  end if;
  for q in select * from jsonb_array_elements(t.questions) loop
    pts := coalesce((q->>'p')::numeric, 1); mx := mx + pts;
    ans := coalesce(p_answers -> i, 'null'::jsonb);
    if q->>'t' = 'text' then
      ok := exists (select 1 from jsonb_array_elements_text(coalesce(q->'a', '[]'::jsonb)) x(v)
                    where lower(trim(x.v)) = lower(trim(coalesce(ans #>> '{}', ''))));
    elsif q->>'t' = 'many' then
      ok := jsonb_typeof(ans) = 'array' and (select coalesce(array_agg(x::int order by x::int), '{}') from jsonb_array_elements_text(ans) x)
                                          = (select coalesce(array_agg(x::int order by x::int), '{}') from jsonb_array_elements_text(coalesce(q->'a', '[]'::jsonb)) x);
    else
      ok := ans is not null and jsonb_typeof(ans) = 'number' and (ans #>> '{}')::int = ((q->'a')->>0)::int;
    end if;
    if ok then sc := sc + pts; end if;
    i := i + 1;
  end loop;
  update public.mf_test_attempts set finished_at = now(), answers = p_answers, score = sc, max = mx where id = a.id;
  if t.grade_day is not null and mx > 0 then
    v := round(sc / mx * 20) / 2; -- 0–10 с шагом 0,5
    insert into public.grades (subject_id, student_id, kind, day, value) values (t.subject_id, auth.uid(), 'w', t.grade_day, v)
    on conflict (subject_id, student_id, kind, day) do update set value = excluded.value;
  end if;
  return jsonb_build_object('score', sc, 'max', mx);
end $$;

revoke all on function public.mf_my_tests(), public.mf_test_start(bigint), public.mf_test_submit(bigint, jsonb) from public, anon;
grant execute on function public.mf_my_tests(), public.mf_test_start(bigint), public.mf_test_submit(bigint, jsonb) to authenticated;

select 'Готово: 8, часть 1' as result;
