\set ON_ERROR_STOP on
\encoding UTF8
\pset pager off
-- Используется отдельная пустая база. CREATE SCHEMA остановит повторную загрузку.
\ir 01_schema.sql
\ir 02_demo.sql
\ir 03_reports.sql
\ir 04_tests.sql
