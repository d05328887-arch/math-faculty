-- supabase-update-13.sql — поставленный балл может изменить или удалить только администратор.
-- Преподаватель ставит баллы только в пустые клетки. Онлайн-тест тоже не перезаписывает уже стоящий балл.

create or replace function public.mf_grade_lock()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is null or public.mf_is_admin() then return coalesce(new, old); end if;
  if tg_op = 'DELETE' then
    if old.value is not null then raise exception 'Поставленный балл может изменить только администратор'; end if;
    return old;
  end if;
  if old.value is not null and new.value is distinct from old.value then
    raise exception 'Поставленный балл может изменить только администратор';
  end if;
  return new;
end $$;
revoke all on function public.mf_grade_lock() from public, anon, authenticated;
drop trigger if exists mf_grade_lock on public.grades;
create trigger mf_grade_lock before update or delete on public.grades for each row execute function public.mf_grade_lock();

do $$
declare d text;
begin
  d := pg_get_functiondef('public.mf_test_submit'::regproc);
  if position('do update set value = excluded.value' in d) > 0 then
    d := replace(d, 'do update set value = excluded.value', 'do nothing');
    execute d;
  end if;
end $$;
