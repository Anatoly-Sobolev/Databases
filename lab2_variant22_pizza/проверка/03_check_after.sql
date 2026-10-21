-- ЛР2. Шаг 3. Проверка параметров созданной базы sales (только чтение).
-- Запуск: psql -h localhost -p 5432 -U postgres -d sales -f 03_check_after.sql
\encoding UTF8
\pset pager off
\o 03_check_after_output.txt

\echo '=== Подключение к базе sales ==='
SELECT current_user AS "пользователь", current_database() AS "база", now() AS "время проверки";

\echo '=== Параметры базы sales из системного каталога pg_database ==='
\x on
SELECT d.oid AS "OID",
       d.datname AS "база",
       pg_get_userbyid(d.datdba) AS "владелец",
       pg_encoding_to_char(d.encoding) AS "кодировка",
       d.datlocprovider AS "провайдер локали",
       d.datcollate AS "LC_COLLATE",
       d.datctype AS "LC_CTYPE",
       t.spcname AS "табличное пространство",
       d.datconnlimit AS "лимит подключений",
       d.datistemplate AS "IS_TEMPLATE",
       d.datallowconn AS "разрешены подключения",
       shobj_description(d.oid, 'pg_database') AS "комментарий",
       pg_size_pretty(pg_database_size(d.datname)) AS "размер"
FROM pg_database d
JOIN pg_tablespace t ON t.oid = d.dattablespace
WHERE d.datname = 'sales';
\x off

\echo '=== Список баз данных (\l+ sales) ==='
\l+ sales

\echo '=== Схемы базы sales (пользовательские) ==='
SELECT nspname AS "схема", pg_get_userbyid(nspowner) AS "владелец"
FROM pg_namespace
WHERE nspname NOT LIKE 'pg\_%' AND nspname <> 'information_schema'
ORDER BY nspname;

\echo '=== Количество пользовательских таблиц в sales (по заданию ЛР2 таблицы не создаются) ==='
SELECT count(*) AS "таблиц"
FROM information_schema.tables
WHERE table_schema NOT IN ('pg_catalog', 'information_schema');

\o
