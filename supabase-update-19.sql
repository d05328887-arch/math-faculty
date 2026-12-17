-- Объявления кафедр видны только после входа (раньше их мог прочитать кто угодно через API).
-- Все, кто вошёл, видят объявления как раньше.
alter policy "a_sel" on public.announcements to authenticated using (true);

-- Откат (вернуть как было до 17.12.2026):
-- alter policy "a_sel" on public.announcements to public using (true);
