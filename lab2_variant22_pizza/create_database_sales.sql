-- Лабораторная работа № 2. Создание базы данных в среде PostgreSQL.
-- Вариант 22 «Пицца на заказ».
-- Database: sales
--
-- Параметры соответствуют примеру из пособия «Работа с СУБД PostgreSQL», с. 69.
-- Локаль Russian_Russia.1251 поддерживается локальным сервером PostgreSQL 18.1
-- (Windows): она задана в postgresql.conf кластера и проверена запросом
-- к pg_database перед созданием базы.
--
-- Удаление существующей базы намеренно не выполняется:
-- DROP DATABASE IF EXISTS sales;

CREATE DATABASE sales
    WITH
    OWNER = postgres                      -- владелец — суперпользователь postgres
    ENCODING = 'UTF8'                     -- кодировка хранения текста
    LC_COLLATE = 'Russian_Russia.1251'    -- порядок сортировки строк
    LC_CTYPE = 'Russian_Russia.1251'      -- классификация символов
    TABLESPACE = pg_default                -- табличное пространство по умолчанию
    CONNECTION LIMIT = -1                 -- без ограничения числа подключений
    IS_TEMPLATE = False;                  -- клонировать могут только суперпользователи и владелец

COMMENT ON DATABASE sales
    IS 'База данных для службы оформления заказов на пиццу (вариант 22 «Пицца на заказ»)';
