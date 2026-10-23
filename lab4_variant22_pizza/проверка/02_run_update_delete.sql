-- ЛР4. Шаг 2. Исправление введенных данных (UPDATE, DELETE).
-- Запуск: psql -h localhost -p 5432 -U postgres -d sales -f 02_run_update_delete.sql > 02_update_delete_output.txt
\encoding UTF8
\pset pager off
\set ON_ERROR_STOP on
\set ECHO queries

BEGIN;
\i ../02_update_delete.sql
COMMIT;

