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
\ir lab3_variant22_pizza/01_create_tables.sql
\ir lab3_variant22_pizza/02_constraints.sql
\ir lab4_variant22_pizza/01_insert_data.sql
\ir lab4_variant22_pizza/02_update_delete.sql
DO $$
BEGIN
    IF (SELECT count(*) FROM change_tests) <> 4
       OR EXISTS (SELECT FROM change_tests WHERE response = 'Принято') THEN
        RAISE EXCEPTION 'Нарушена проверка ограничений ЛР 4';
    END IF;
END $$;
COMMIT;

\echo ЛР 5. Выборки
\ir lab5_variant22_pizza/01_select_queries.sql
\echo ЛР 6. Представления
\ir lab6_variant22_pizza/01_views.sql
\echo ЛР 7. Массивы и JSON
\ir lab7_variant22_pizza/01_arrays_json.sql
\echo ЛР 8. Перекрёстные запросы
\ir lab8_variant22_pizza/01_pivot.sql
\ir check_sales.sql
