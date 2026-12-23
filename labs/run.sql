\set ON_ERROR_STOP on
\encoding UTF8
\pset pager off
-- Запускать через psql в новой базе после ЛР 2.
SET search_path = public;

\echo ЛР 3 и 4. Схема и учебные данные
BEGIN;
DO $$
BEGIN
    IF EXISTS (SELECT FROM pg_class WHERE relnamespace = 'public'::regnamespace
               AND relkind IN ('r','p','f','v','m','S')) THEN
        RAISE EXCEPTION 'Схема public занята. Создайте пустую учебную базу.';
    END IF;
END $$;
\ir 03a_tables.sql
\ir 03b_constraints.sql
\ir 04a_insert.sql
\ir 04b_update_delete.sql
COMMIT;

\echo ЛР 5. Выборки
\ir 05_select.sql
\echo ЛР 6. Представления
\ir 06_views.sql
\echo ЛР 7. Массивы и JSON
\ir 07_arrays_json.sql
\echo ЛР 8. Перекрёстные запросы
\ir 08_pivot.sql
\ir check.sql
