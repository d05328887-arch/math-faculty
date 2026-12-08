-- supabase-update-12.sql — уведомления на телефон (Web Push) без Telegram.
-- Ключи (vapid_public, vapid_private) и секрет вызова (push_hook) лежат в public.mf_secrets
-- и задаются отдельно — в этот файл они не попадают.

create table if not exists public.mf_push (
  endpoint   text primary key,
  user_id    uuid not null references public.profiles(id) on delete cascade,
  p256dh     text not null,
  auth       text not null,
  ua         text,
  created_at timestamptz not null default now()
);
alter table public.mf_push enable row level security;
drop policy if exists mf_push_sel on public.mf_push;
create policy mf_push_sel on public.mf_push for select to authenticated using (user_id = auth.uid());
revoke all on public.mf_push from anon, authenticated;
grant select on public.mf_push to authenticated;

-- очередь уведомлений: пишут только триггеры, читает только функция рассылки
create table if not exists public.mf_push_q (
  id         bigserial primary key,
  user_id    uuid not null,
  body       text not null,
  url        text,
  created_at timestamptz not null default now()
);
alter table public.mf_push_q enable row level security;
revoke all on public.mf_push_q from anon, authenticated;

create table if not exists public.mf_push_kick (id int primary key default 1, at timestamptz not null default 'epoch');
insert into public.mf_push_kick(id) values (1) on conflict do nothing;
alter table public.mf_push_kick enable row level security;
revoke all on public.mf_push_kick from anon, authenticated;

-- подписка текущего пользователя: сохранить (телефон переходит к тому, кто вошёл) / удалить
create or replace function public.mf_push_save(p_endpoint text, p_p256dh text, p_auth text, p_ua text default null)
returns void language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is null then raise exception 'not signed in'; end if;
  if p_endpoint !~ '^https://' or length(p_endpoint) > 1000 or length(p_p256dh) > 200 or length(p_auth) > 100 then
    raise exception 'bad subscription';
  end if;
  insert into public.mf_push(endpoint, user_id, p256dh, auth, ua)
  values (p_endpoint, auth.uid(), p_p256dh, p_auth, left(p_ua, 200))
  on conflict (endpoint) do update
    set user_id = excluded.user_id, p256dh = excluded.p256dh, auth = excluded.auth, ua = excluded.ua, created_at = now();
end $$;

create or replace function public.mf_push_drop(p_endpoint text)
returns void language sql security definer set search_path = public as $$
  delete from public.mf_push where endpoint = p_endpoint and user_id = auth.uid();
$$;

create or replace function public.mf_push_key()
returns text language sql stable security definer set search_path = public as $$
  select public.mf_secret('vapid_public');
$$;

revoke all on function public.mf_push_save(text, text, text, text) from public, anon;
revoke all on function public.mf_push_drop(text) from public, anon;
revoke all on function public.mf_push_key() from public, anon;
grant execute on function public.mf_push_save(text, text, text, text) to authenticated;
grant execute on function public.mf_push_drop(text) to authenticated;
grant execute on function public.mf_push_key() to authenticated;

-- поставить уведомление в очередь (только если у человека включены уведомления)
create or replace function public.mf_push_add(p_user uuid, p_text text, p_url text default null)
returns void language plpgsql security definer set search_path = public as $$
begin
  if p_user is null or not exists (select 1 from public.mf_push where user_id = p_user) then return; end if;
  insert into public.mf_push_q(user_id, body, url) values (p_user, left(coalesce(p_text, ''), 400), p_url);
exception when others then null;
end $$;
revoke all on function public.mf_push_add(uuid, text, text) from public, anon, authenticated;

-- разбудить рассылку (не чаще раза в 3 секунды; остальное подберёт ежеминутная проверка)
create or replace function public.mf_push_kick_fn()
returns trigger language plpgsql security definer set search_path = public as $$
declare v_key text := public.mf_secret('push_hook');
begin
  if v_key is null then return null; end if;
  perform 1 from public.mf_push_kick where id = 1 and at < now() - interval '3 seconds' for update skip locked;
  if found then
    update public.mf_push_kick set at = now() where id = 1;
    perform net.http_post(
      url := 'https://daanwwkyefyzfipudjff.supabase.co/functions/v1/mf-push',
      headers := jsonb_build_object('Content-Type', 'application/json', 'x-mf-key', v_key),
      body := '{}'::jsonb, timeout_milliseconds := 20000);
  end if;
  return null;
exception when others then return null;
end $$;
revoke all on function public.mf_push_kick_fn() from public, anon, authenticated;
drop trigger if exists mf_push_kick on public.mf_push_q;
create trigger mf_push_kick after insert on public.mf_push_q for each statement execute function public.mf_push_kick_fn();

-- забрать очередь (вызывает только функция рассылки)
create or replace function public.mf_push_take()
returns setof public.mf_push_q language sql security definer set search_path = public as $$
  delete from public.mf_push_q
  where id in (select id from public.mf_push_q order by id limit 500 for update skip locked)
  returning *;
$$;
revoke all on function public.mf_push_take() from public, anon, authenticated;
grant execute on function public.mf_push_take() to service_role;

-- те же события, что уходят в Telegram, теперь идут и на телефон
create or replace function public.mf_tg_send(p_user uuid, p_text text)
returns void language plpgsql security definer set search_path = public as $$
declare v_chat bigint;
begin
  perform public.mf_push_add(p_user, p_text,
    case when p_text like '📊%' then '#scores' when p_text like '💬%' then '#chat' when p_text like '📢%' then '#ann' else '#home' end);
  select chat_id into v_chat from public.mf_tg where user_id = p_user;
  if v_chat is not null then perform public.mf_tg_post(v_chat::text, p_text); end if;
exception when others then null;
end $$;

create or replace function public.mf_tg_on_ann()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  begin
    insert into public.mf_push_q(user_id, body, url)
    select distinct s.user_id, '📢 ' || left(coalesce(new.body, ''), 300), '#ann'
    from public.mf_push s join public.profiles p on p.id = s.user_id and not p.blocked
    where s.user_id is distinct from new.author_id;
  exception when others then null;
  end;
  perform public.mf_tg_post(public.mf_secret('tg_channel'), '📢 ' || coalesce(new.body, ''));
  return new;
exception when others then return new;
end $$;

-- в уведомлении о балле — «недельный», как на сайте
create or replace function public.mf_tg_on_grade()
returns trigger language plpgsql security definer set search_path = public as $$
declare v_subj text; v_kind text; v_name text; v_txt text; r record;
begin
  if auth.uid() is not distinct from new.student_id then return new; end if;
  if tg_op = 'UPDATE' and new.value is not distinct from old.value then return new; end if;
  select name into v_subj from public.subjects where id = new.subject_id;
  v_kind := case new.kind when 'w' then 'недельный балл ' || to_char(new.day, 'DD.MM') when 'r1' then 'рубеж 1' when 'r2' then 'рубеж 2'
                          when 'ex' then 'экзамен' when 'rx' then 'пересдача' else new.kind end;
  v_txt := coalesce(v_subj, '') || ': ' || v_kind || ' — ' || trim(to_char(new.value, 'FM999990.0'));
  perform public.mf_tg_send(new.student_id, '📊 ' || v_txt);
  select full_name into v_name from public.profiles where id = new.student_id;
  for r in select parent_id from public.mf_parents where student_id = new.student_id loop
    perform public.mf_tg_send(r.parent_id, '👪 ' || coalesce(v_name, '') || ' · ' || v_txt);
  end loop;
  return new;
exception when others then return new;
end $$;

-- запасная ежеминутная проверка очереди
select cron.schedule('mf_push_drain', '* * * * *', $cron$
  select net.http_post(
    url := 'https://daanwwkyefyzfipudjff.supabase.co/functions/v1/mf-push',
    headers := jsonb_build_object('Content-Type', 'application/json', 'x-mf-key', public.mf_secret('push_hook')),
    body := '{}'::jsonb, timeout_milliseconds := 20000)
  where exists (select 1 from public.mf_push_q) and public.mf_secret('push_hook') is not null
$cron$);
