-- Обновление 16: создатель группового чата сразу видит свою комнату.
-- Раньше сайт создавал чат и сразу читал его номер, но в этот момент создатель ещё не участник,
-- поэтому у всех, кроме администратора, была ошибка «new row violates row-level security policy for table "rooms"».
-- Имя создателя подставляет сама база (триггер rooms_guard), подделать нельзя.
alter policy "mf rooms select" on public.rooms using (public.mf_room_ok(id::text) or (created_by = auth.uid() and public.mf_is_member()));
alter policy "mf rooms select strict" on public.rooms using (public.mf_room_ok(id::text) or (created_by = auth.uid() and public.mf_is_member()));
