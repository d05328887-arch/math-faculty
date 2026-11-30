-- Обновление 8, часть 2 из 3: уведомления в Telegram (бот и привязка).
-- Нужны расширения http (запрос к Telegram) и pg_net (отправка в фоне) — они есть в Supabase.
-- Вставьте ВЕСЬ текст и нажмите Run. Последняя строка выводит «Готово: 8, часть 2».

create extension if not exists http with schema extensions;
create extension if not exists pg_net;

-- Секреты (токен бота) — без доступа с сайта, только через функции
create table if not exists public.mf_secrets (key text primary key, value text);
alter table public.mf_secrets enable row level security;
revoke all on public.mf_secrets from anon, authenticated;

create table if not exists public.mf_tg (user_id uuid primary key references auth.users (id) on delete cascade, chat_id bigint not null, linked_at timestamptz not null default now());
create table if not exists public.mf_tg_codes (code text primary key, user_id uuid not null, created_at timestamptz not null default now());
alter table public.mf_tg enable row level security;
alter table public.mf_tg_codes enable row level security;
drop policy if exists "mf tg own" on public.mf_tg;
create policy "mf tg own" on public.mf_tg for select to authenticated using (user_id = auth.uid() or public.mf_is_admin());
drop policy if exists "mf tg delete own" on public.mf_tg;
create policy "mf tg delete own" on public.mf_tg for delete to authenticated using (user_id = auth.uid());
revoke all on public.mf_tg, public.mf_tg_codes from anon;
grant select, delete on public.mf_tg to authenticated;

create or replace function public.mf_secret(p_key text) returns text
language sql stable security definer set search_path = public as $$ select value from public.mf_secrets where key = p_key $$;
revoke all on function public.mf_secret(text) from public, anon, authenticated;

-- Отправка сообщения в фоне; ошибки Telegram никогда не мешают сохранению баллов
create or replace function public.mf_tg_post(p_chat text, p_text text) returns void
language plpgsql security definer set search_path = public as $$
declare v_token text := public.mf_secret('tg_token');
begin
  if v_token is null or p_chat is null then return; end if;
  perform net.http_post(url := 'https://api.telegram.org/bot' || v_token || '/sendMessage',
                        body := jsonb_build_object('chat_id', p_chat, 'text', left(p_text, 3500), 'disable_web_page_preview', true));
exception when others then null;
end $$;
create or replace function public.mf_tg_send(p_user uuid, p_text text) returns void
language plpgsql security definer set search_path = public as $$
declare v_chat bigint;
begin
  select chat_id into v_chat from public.mf_tg where user_id = p_user;
  if v_chat is not null then perform public.mf_tg_post(v_chat::text, p_text); end if;
exception when others then null;
end $$;
revoke all on function public.mf_tg_post(text, text), public.mf_tg_send(uuid, text) from public, anon, authenticated;

-- Администратор: подключить бота (токен от @BotFather) и канал для объявлений
create or replace function public.mf_tg_setup(p_token text, p_channel text) returns text
language plpgsql security definer set search_path = public, extensions as $$
declare r extensions.http_response; v_user text;
begin
  if not public.mf_is_admin() then raise exception 'Нет прав'; end if;
  if coalesce(p_token, '') <> '' then
    perform extensions.http_set_curlopt('CURLOPT_TIMEOUT', '8');
    r := extensions.http_get('https://api.telegram.org/bot' || trim(p_token) || '/getMe');
    if r.status <> 200 then raise exception 'Telegram не принял токен. Проверьте его в @BotFather.'; end if;
    v_user := (r.content::jsonb) #>> '{result,username}';
    insert into public.mf_secrets values ('tg_token', trim(p_token)) on conflict (key) do update set value = excluded.value;
    insert into public.mf_secrets values ('tg_bot', v_user) on conflict (key) do update set value = excluded.value;
  end if;
  insert into public.mf_secrets values ('tg_channel', nullif(trim(coalesce(p_channel, '')), '')) on conflict (key) do update set value = excluded.value;
  return coalesce(public.mf_secret('tg_bot'), '');
end $$;
create or replace function public.mf_tg_info() returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object('bot', public.mf_secret('tg_bot'), 'linked', exists (select 1 from public.mf_tg where user_id = auth.uid()),
    'channel', case when public.mf_is_admin() then public.mf_secret('tg_channel') end,
    'users', case when public.mf_is_admin() then (select count(*) from public.mf_tg) end);
$$;

-- Привязка: сайт выдаёт код, человек нажимает Start в боте, сайт проверяет
create or replace function public.mf_tg_link() returns text
language plpgsql security definer set search_path = public as $$
declare v_code text := substr(md5(random()::text || clock_timestamp()::text), 1, 10);
begin
  if not public.mf_is_member() then raise exception 'Нет прав'; end if;
  delete from public.mf_tg_codes where user_id = auth.uid() or created_at < now() - interval '1 day';
  insert into public.mf_tg_codes values (v_code, auth.uid());
  return v_code;
end $$;
create or replace function public.mf_tg_check() returns boolean
language plpgsql security definer set search_path = public, extensions as $$
declare v_token text := public.mf_secret('tg_token'); v_off bigint := coalesce(public.mf_secret('tg_offset')::bigint, 0);
        r extensions.http_response; u jsonb; v_text text; v_uid uuid; v_max bigint := 0;
begin
  if v_token is null or not public.mf_is_member() then return false; end if;
  perform extensions.http_set_curlopt('CURLOPT_TIMEOUT', '8');
  r := extensions.http_get('https://api.telegram.org/bot' || v_token || '/getUpdates?timeout=0&offset=' || v_off);
  if r.status = 200 then
    for u in select * from jsonb_array_elements(coalesce((r.content::jsonb)->'result', '[]'::jsonb)) loop
      v_max := greatest(v_max, (u->>'update_id')::bigint);
      v_text := u #>> '{message,text}';
      if v_text like '/start %' then
        select user_id into v_uid from public.mf_tg_codes where code = trim(substr(v_text, 8));
        if v_uid is not null then
          insert into public.mf_tg values (v_uid, (u #>> '{message,chat,id}')::bigint, now())
          on conflict (user_id) do update set chat_id = excluded.chat_id, linked_at = now();
          delete from public.mf_tg_codes where user_id = v_uid;
          perform public.mf_tg_post(u #>> '{message,chat,id}', '✅ Уведомления сайта факультета математики подключены. / Огоҳиҳо пайваст шуданд.');
        end if;
      end if;
    end loop;
    if v_max > 0 then
      insert into public.mf_secrets values ('tg_offset', (v_max + 1)::text) on conflict (key) do update set value = excluded.value;
    end if;
  end if;
  return exists (select 1 from public.mf_tg where user_id = auth.uid());
end $$;
create or replace function public.mf_tg_test() returns void
language plpgsql security definer set search_path = public as $$
begin perform public.mf_tg_send(auth.uid(), '🔔 Проверка уведомлений / Санҷиши огоҳиҳо'); end $$;
revoke all on function public.mf_tg_setup(text, text), public.mf_tg_info(), public.mf_tg_link(), public.mf_tg_check(), public.mf_tg_test() from public, anon;
grant execute on function public.mf_tg_setup(text, text), public.mf_tg_info(), public.mf_tg_link(), public.mf_tg_check(), public.mf_tg_test() to authenticated;

select 'Готово: 8, часть 2' as result;
