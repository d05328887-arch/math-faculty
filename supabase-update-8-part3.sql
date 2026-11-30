-- Обновление 8, часть 3 из 3: что отправлять в Telegram — баллы, экзамены, сообщения групп, объявления.
-- Запускать после части 2. Вставьте ВЕСЬ текст и нажмите Run. Последняя строка выводит «Готово: 8, часть 3».

-- Что отправляем: новые баллы, экзамены, сообщения в группах чата, объявления (в канал)
create or replace function public.mf_tg_on_grade() returns trigger
language plpgsql security definer set search_path = public as $$
declare v_subj text; v_kind text;
begin
  if auth.uid() is not distinct from new.student_id then return new; end if;
  if tg_op = 'UPDATE' and new.value is not distinct from old.value then return new; end if;
  select name into v_subj from public.subjects where id = new.subject_id;
  v_kind := case new.kind when 'w' then 'дневной балл ' || to_char(new.day, 'DD.MM') when 'r1' then 'рубеж 1' when 'r2' then 'рубеж 2'
                          when 'ex' then 'экзамен' when 'rx' then 'пересдача' else new.kind end;
  perform public.mf_tg_send(new.student_id, '📊 ' || coalesce(v_subj, '') || ': ' || v_kind || ' — ' || trim(to_char(new.value, 'FM999990.0')));
  return new;
exception when others then return new;
end $$;
drop trigger if exists mf_tg_grade on public.grades;
create trigger mf_tg_grade after insert or update on public.grades for each row execute function public.mf_tg_on_grade();

create or replace function public.mf_tg_on_exam() returns trigger
language plpgsql security definer set search_path = public as $$
declare p record;
begin
  for p in select id from public.profiles where role = 'student' and not blocked and grp = new.grp loop
    perform public.mf_tg_send(p.id, '📝 ' || case when new.kind = 'rx' then 'Пересдача' else 'Экзамен' end || ': ' || new.subject_name || ' — '
      || to_char(new.at at time zone 'Asia/Dushanbe', 'DD.MM.YYYY HH24:MI') || coalesce(', ауд. ' || new.room, ''));
  end loop;
  return new;
exception when others then return new;
end $$;
drop trigger if exists mf_tg_exam on public.mf_exams;
create trigger mf_tg_exam after insert on public.mf_exams for each row execute function public.mf_tg_on_exam();

create or replace function public.mf_tg_on_message() returns trigger
language plpgsql security definer set search_path = public as $$
declare v_room public.rooms; v_name text; m record;
begin
  select * into v_room from public.rooms where id = new.room_id;
  if v_room.id is null or v_room.is_general then return new; end if;
  select full_name into v_name from public.profiles where id = new.user_id;
  for m in select user_id from public.room_members where room_id = new.room_id and user_id <> new.user_id
           union select v_room.created_by where v_room.created_by is not null and v_room.created_by <> new.user_id loop
    perform public.mf_tg_send(m.user_id, '💬 ' || v_room.name || ' · ' || coalesce(v_name, '') || ': ' || left(coalesce(new.body, ''), 300));
  end loop;
  return new;
exception when others then return new;
end $$;
drop trigger if exists mf_tg_message on public.messages;
create trigger mf_tg_message after insert on public.messages for each row execute function public.mf_tg_on_message();

create or replace function public.mf_tg_on_ann() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  perform public.mf_tg_post(public.mf_secret('tg_channel'), '📢 ' || coalesce(new.body, ''));
  return new;
exception when others then return new;
end $$;
drop trigger if exists mf_tg_ann on public.announcements;
create trigger mf_tg_ann after insert on public.announcements for each row execute function public.mf_tg_on_ann();

select 'Готово: 8, часть 3' as result;
