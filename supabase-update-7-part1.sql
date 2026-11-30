-- Обновление 7, часть 1 из 2: посещаемость, пересдачи, расписание сессии.
-- Вставьте ВЕСЬ текст и нажмите Run. Последняя строка выводит «Готово: 7, часть 1».

-- Посещаемость: p — был, a — нб, l — опоздал, e — уважительная причина
create table if not exists public.mf_attendance (
  subject_id bigint not null references public.subjects (id) on delete cascade,
  student_id uuid not null,
  day date not null,
  slot int not null default 0,
  status text not null check (status in ('p', 'a', 'l', 'e')),
  marked_by uuid default auth.uid(),
  at timestamptz not null default now(),
  primary key (subject_id, student_id, day, slot)
);
do $$ begin
  perform public.mf_pol('mf_attendance', 'SELECT', 'public.mf_is_admin() or public.mf_teaches(subject_id) or (student_id = auth.uid() and public.mf_is_member())', null);
  perform public.mf_pol('mf_attendance', 'INSERT', null, 'public.mf_is_admin() or public.mf_teaches(subject_id)');
  perform public.mf_pol('mf_attendance', 'UPDATE', 'public.mf_is_admin() or public.mf_teaches(subject_id)', 'public.mf_is_admin() or public.mf_teaches(subject_id)');
  perform public.mf_pol('mf_attendance', 'DELETE', 'public.mf_is_admin() or public.mf_teaches(subject_id)', null);
end $$;
revoke all on public.mf_attendance from anon;
grant select, insert, update, delete on public.mf_attendance to authenticated;

-- Баллы: rx — пересдача экзамена (0–100), открывается вместе с экзаменом
create or replace function public.mf_guard_grade() returns trigger
language plpgsql security definer set search_path = public as $$
declare v_start date; v_today date := (now() at time zone 'Asia/Dushanbe')::date;
begin
  if new.kind = 'w' and (new.value < 0 or new.value > 10) then raise exception 'Дневной балл — от 0 до 10'; end if;
  if new.kind in ('r1', 'r2', 'ex', 'rx') and (new.value < 0 or new.value > 100) then raise exception 'Рубеж и экзамен — от 0 до 100'; end if;
  if auth.uid() is not null and not public.mf_is_admin() and new.kind in ('r1', 'r2', 'ex', 'rx') then
    begin
      select (value->>'start')::date into v_start from public.mf_settings where key = 'semester';
    exception when others then v_start := null;
    end;
    if v_start is not null then
      if new.kind = 'r1' and v_today < v_start + 56 then
        raise exception 'Рубеж 1 откроется %', to_char(v_start + 56, 'DD.MM.YYYY');
      end if;
      if new.kind in ('r2', 'ex', 'rx') and v_today < v_start + 112 then
        raise exception 'Рубеж 2 и экзамен откроются %', to_char(v_start + 112, 'DD.MM.YYYY');
      end if;
    end if;
  end if;
  return new;
end $$;

-- Расписание сессии: экзамены и пересдачи групп
create table if not exists public.mf_exams (
  id bigserial primary key,
  grp text not null,
  subject_id bigint references public.subjects (id) on delete set null,
  subject_name text not null,
  kind text not null default 'ex' check (kind in ('ex', 'rx')),
  at timestamptz not null,
  room text,
  teacher text,
  note text,
  created_by uuid default auth.uid()
);
create index if not exists mf_exams_grp on public.mf_exams (grp, at);
do $$ begin
  perform public.mf_pol('mf_exams', 'SELECT', 'public.mf_is_member()', null);
  perform public.mf_pol('mf_exams', 'INSERT', null, 'public.mf_is_admin()');
  perform public.mf_pol('mf_exams', 'UPDATE', 'public.mf_is_admin()', 'public.mf_is_admin()');
  perform public.mf_pol('mf_exams', 'DELETE', 'public.mf_is_admin()', null);
end $$;
revoke all on public.mf_exams from anon;
grant select, insert, update, delete on public.mf_exams to authenticated;
grant usage, select on sequence public.mf_exams_id_seq to authenticated;

select 'Готово: 7, часть 1' as result;
