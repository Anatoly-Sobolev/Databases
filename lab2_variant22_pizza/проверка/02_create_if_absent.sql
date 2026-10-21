-- ЛР2. Шаг 2. Создание базы sales только при её отсутствии.
-- Существующая база не удаляется и не изменяется.
-- Запуск: psql -h localhost -p 5432 -U postgres -d postgres -v ON_ERROR_STOP=1 -f 02_create_if_absent.sql
\encoding UTF8
\set ON_ERROR_STOP on
\set ECHO queries
\o 02_create_output.txt

SELECT NOT EXISTS (SELECT 1 FROM pg_database WHERE datname = 'sales') AS can_create \gset

\if :can_create
    \i ../create_database_sales.sql
    \qecho 'Результат: база sales создана.'
\else
    \qecho 'База sales уже существует - создание пропущено, существующая база не изменялась.'
\endif

\o
