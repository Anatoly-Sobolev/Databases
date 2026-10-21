-- ЛР2. Шаг 1. Проверка сервера и наличия базы sales ДО создания.
-- Только чтение: никаких изменений на сервере не выполняется.
-- Запуск: psql -h localhost -p 5432 -U postgres -d postgres -f 01_check_before.sql
\encoding UTF8
\pset pager off
\o 01_check_before_output.txt

\echo '=== Подключение ==='
SELECT current_user AS "пользователь", current_database() AS "база",
       inet_server_addr() AS "адрес", inet_server_port() AS "порт",
       now() AS "время проверки";

\echo '=== Версия сервера ==='
SELECT version();

\echo '=== Параметры сервера: кодировка и локаль ==='
SELECT name, setting
FROM pg_settings
WHERE name IN ('server_version', 'server_encoding', 'lc_messages',
               'lc_monetary', 'lc_numeric', 'lc_time', 'TimeZone')
ORDER BY name;

\echo '=== Существует ли база sales? ==='
SELECT EXISTS (SELECT 1 FROM pg_database WHERE datname = 'sales') AS "sales существует";

\echo '=== Список баз данных и их параметры ==='
SELECT d.datname AS "база",
       pg_get_userbyid(d.datdba) AS "владелец",
       pg_encoding_to_char(d.encoding) AS "кодировка",
       d.datlocprovider AS "провайдер локали",
       d.datcollate AS "LC_COLLATE",
       d.datctype AS "LC_CTYPE",
       t.spcname AS "табл. пространство",
       d.datconnlimit AS "лимит подключений",
       d.datistemplate AS "шаблон"
FROM pg_database d
JOIN pg_tablespace t ON t.oid = d.dattablespace
ORDER BY d.datname;

\echo '=== Табличные пространства ==='
SELECT spcname AS "табличное пространство", pg_get_userbyid(spcowner) AS "владелец"
FROM pg_tablespace ORDER BY spcname;

\echo '=== Роль postgres ==='
SELECT rolname, rolsuper, rolcreatedb FROM pg_roles WHERE rolname = 'postgres';

\o
\echo 'Проверка завершена, результат записан в 01_check_before_output.txt'
