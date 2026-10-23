-- ЛР3. Шаг 1. Создание таблиц и ограничений в базе sales, только если в ней
-- ещё нет пользовательских таблиц. Существующие таблицы не удаляются.
-- Запуск: psql -h localhost -p 5432 -U postgres -d sales -f 01_create_if_empty.sql
\encoding UTF8
\set ON_ERROR_STOP on
\set ECHO queries
\o 01_create_output.txt

SELECT current_user AS "пользователь", current_database() AS "база", now() AS "время";

SELECT count(*) = 0 AS can_create
FROM information_schema.tables
WHERE table_schema = 'public' \gset

\if :can_create
    BEGIN;
    \i ../01_create_tables.sql
    \i ../02_constraints.sql
    COMMIT;
    \qecho 'Результат: таблицы и ограничения созданы.'
\else
    \qecho 'В базе sales уже есть таблицы - создание пропущено.'
\endif

\o
