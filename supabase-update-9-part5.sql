-- Обновление 9, часть 5 из 7: создание родителей, графики, нагрузка преподавателей.
-- Вставьте ВЕСЬ текст и нажмите Run. Последняя строка выводит «Готово: 9, часть 5».

-- Администратор может создавать родителей
create or replace function public.mf_admin_setup_user(
  p_id uuid, p_login text, p_full_name text, p_role text, p_dept int, p_grp text
) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not public.mf_is_admin() then raise exception 'Нет прав'; end if;
  if p_role not in ('student', 'teacher', 'admin', 'parent') then raise exception 'Неверная роль'; end if;
  if not exists (select 1 from auth.users where id = p_id) then raise exception 'Пользователь не найден'; end if;
  update auth.users set email_confirmed_at = coalesce(email_confirmed_at, now()) where id = p_id;
  insert into public.profiles (id, login, full_name, role, dept, grp)
  values (p_id, p_login, p_full_name, p_role, p_dept, nullif(trim(coalesce(p_grp, '')), ''))
  on conflict (id) do update
    set login = excluded.login, full_name = excluded.full_name, role = excluded.role,
        dept = excluded.dept, grp = excluded.grp, blocked = false;
end $$;

create or replace function public.mf_admin_create_user(
  p_login text, p_password text, p_full_name text, p_role text, p_dept int, p_grp text
) returns uuid
language plpgsql security definer set search_path = public as $$
declare v_id uuid := gen_random_uuid(); v_email text; c text;
begin
  if not public.mf_is_admin() then raise exception 'Нет прав'; end if;
  p_login := lower(trim(coalesce(p_login, '')));
  if p_login !~ '^[a-z0-9._-]{3,30}$' then raise exception 'Логин: латинские буквы, цифры, точка, дефис; 3–30 символов'; end if;
  if length(coalesce(p_password, '')) < 8 then raise exception 'Пароль — минимум 8 символов'; end if;
  if p_role not in ('student', 'teacher', 'admin', 'parent') then raise exception 'Неверная роль'; end if;
  if trim(coalesce(p_full_name, '')) = '' then raise exception 'Укажите ФИО'; end if;
  v_email := p_login || '@mf.example.com';
  if exists (select 1 from auth.users where lower(email) = v_email)
     or exists (select 1 from public.profiles where lower(login) = p_login) then
    raise exception 'Такой логин уже занят: %', p_login;
  end if;
  insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
                          raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
  values ('00000000-0000-0000-0000-000000000000', v_id, 'authenticated', 'authenticated', v_email,
          extensions.crypt(p_password, extensions.gen_salt('bf')), now(),
          '{"provider":"email","providers":["email"]}'::jsonb,
          jsonb_build_object('full_name', trim(p_full_name)), now(), now());
  -- служебные поля входа должны быть пустой строкой, а не NULL
  for c in select column_name from information_schema.columns
           where table_schema = 'auth' and table_name = 'users'
             and column_name in ('confirmation_token', 'recovery_token', 'email_change_token_new', 'email_change',
                                 'email_change_token_current', 'phone_change', 'phone_change_token', 'reauthentication_token')
  loop
    execute format('update auth.users set %I = coalesce(%I, %L) where id = $1', c, c, '') using v_id;
  end loop;
  if exists (select 1 from information_schema.columns
             where table_schema = 'auth' and table_name = 'identities' and column_name = 'provider_id') then
    insert into auth.identities (provider_id, user_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
    values (v_id::text, v_id, jsonb_build_object('sub', v_id::text, 'email', v_email, 'email_verified', true),
            'email', now(), now(), now());
  else
    execute 'insert into auth.identities (id, user_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
             values ($1, $2, $3, $4, now(), now(), now())'
      using v_id::text, v_id, jsonb_build_object('sub', v_id::text, 'email', v_email), 'email';
  end if;
  perform public.mf_admin_setup_user(v_id, p_login, trim(p_full_name), p_role, p_dept, p_grp);
  return v_id;
end $$;

-- Графики: средний дневной балл и посещаемость по неделям
create or replace function public.mf_weekly()
returns table (wk date, grp text, avg_w numeric, n_w bigint, present bigint, absent bigint)
language sql stable security definer set search_path = public as $$
  with g as (
    select date_trunc('week', gr.day)::date wk, coalesce(s.grp, p.grp, '—') grp, avg(gr.value) a, count(*) n
    from public.grades gr join public.subjects s on s.id = gr.subject_id and not s.archived
    left join public.profiles p on p.id = gr.student_id
    where gr.kind = 'w' and gr.value is not null group by 1, 2
  ), x as (
    select date_trunc('week', at.day)::date wk, coalesce(s.grp, p.grp, '—') grp,
      count(*) filter (where at.status in ('p', 'l')) pr, count(*) filter (where at.status = 'a') ab
    from public.mf_attendance at join public.subjects s on s.id = at.subject_id and not s.archived
    left join public.profiles p on p.id = at.student_id group by 1, 2
  )
  select coalesce(g.wk, x.wk), coalesce(g.grp, x.grp), round(g.a, 2), coalesce(g.n, 0), coalesce(x.pr, 0), coalesce(x.ab, 0)
  from g full join x on x.wk = g.wk and x.grp = g.grp
  where public.mf_is_admin()
  order by 1, 2;
$$;
-- Нагрузка: сколько занятий реально проведено (по журналу посещаемости)
create or replace function public.mf_workload(p_from date, p_to date)
returns table (teacher_id uuid, subject_id bigint, lessons bigint)
language sql stable security definer set search_path = public as $$
  select marked_by, subject_id, count(distinct (day, slot))
  from public.mf_attendance
  where public.mf_is_admin() and marked_by is not null and day between p_from and p_to
  group by 1, 2;
$$;
revoke all on function public.mf_weekly(), public.mf_workload(date, date) from public, anon;
grant execute on function public.mf_weekly(), public.mf_workload(date, date) to authenticated;

select 'Готово: 9, часть 5' as result;
