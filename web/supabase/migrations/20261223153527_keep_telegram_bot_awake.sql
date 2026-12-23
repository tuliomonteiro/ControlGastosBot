-- Keep the Render free-plan Telegram bot (ControlGastosBot) awake.
-- Since 2026-12-17 Render answers Telegram's webhook calls to a sleeping free
-- service with 429 and never starts it, so the bot must already be awake when
-- Telegram calls. Render sleeps a free service after 15 min with no inbound
-- traffic; a GET every 10 min prevents that.
--
-- Window: 06:00-23:59 Paraguay time (UTC-3) = 09:00-02:59 UTC, ~18h/day.
-- Pinging 24/7 would use ~744 of the workspace's 750 free Render hours per
-- month, and going over suspends every free service (the bot included) until
-- the month ends. Messages sent overnight are delivered at the 06:00 wake-up:
-- the bot re-registers its webhook on startup and Telegram flushes the queue.
-- To ping 24/7 instead, reschedule with '*/10 * * * *'.

create extension if not exists pg_cron with schema pg_catalog;
create extension if not exists pg_net with schema extensions;

select cron.schedule(
  'keep-telegram-bot-awake',
  '*/10 0-2,9-23 * * *',
  $$
  select net.http_get(
    url := 'https://controlgastosbot.onrender.com/',
    timeout_milliseconds := 90000
  );
  $$
);
