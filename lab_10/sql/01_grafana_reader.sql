\set ON_ERROR_STOP on
\getenv grafana_password GRAFANA_DB_PASSWORD
\if :{?grafana_password}
\else
  \echo 'Set GRAFANA_DB_PASSWORD before running this file.'
  \quit 1
\endif

BEGIN;
SELECT 'CREATE ROLE messenger_grafana_reader LOGIN'
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'messenger_grafana_reader')
\gexec
ALTER ROLE messenger_grafana_reader WITH LOGIN PASSWORD :'grafana_password'
  NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION CONNECTION LIMIT 10;
ALTER ROLE messenger_grafana_reader SET default_transaction_read_only = on;
ALTER ROLE messenger_grafana_reader SET statement_timeout = '10s';
GRANT CONNECT ON DATABASE messenger_db TO messenger_grafana_reader;
GRANT USAGE ON SCHEMA public TO messenger_grafana_reader;
GRANT SELECT ON public.users, public.chats, public.messages,
  public.message_sendings, public.attachments, public.chat_settings
  TO messenger_grafana_reader;
COMMIT;
