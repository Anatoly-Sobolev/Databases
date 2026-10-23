-- ЛР4. Шаг 1. Заполнение таблиц базы sales данными.
-- Запуск: psql -h localhost -p 5432 -U postgres -d sales -f 01_run_insert.sql > 01_insert_output.txt
\encoding UTF8
\pset pager off
\set ON_ERROR_STOP on
\set ECHO queries

BEGIN;
\i ../01_insert_data.sql
COMMIT;

