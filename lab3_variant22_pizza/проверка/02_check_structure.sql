-- ЛР3. Шаг 2. Проверка структуры базы sales: таблицы, столбцы, ограничения,
-- индексы, а также проверка работы ограничений (изменения откатываются).
-- Запуск: psql -h localhost -p 5432 -U postgres -d sales -f 02_check_structure.sql
\encoding UTF8
\pset pager off
\o 02_check_structure_output.txt

\qecho '=== Таблицы базы sales ==='
\dt+ public.*

\qecho '=== Структура таблиц ==='
\d items
\d products
\d bakers
\d orders
\d order_items
\d recipes
\d production

\qecho '=== Ограничения целостности (кроме NOT NULL) ==='
SELECT conrelid::regclass AS "таблица",
       conname AS "ограничение",
       CASE contype WHEN 'p' THEN 'PRIMARY KEY' WHEN 'f' THEN 'FOREIGN KEY'
                    WHEN 'u' THEN 'UNIQUE' WHEN 'c' THEN 'CHECK' END AS "тип",
       pg_get_constraintdef(oid) AS "определение"
FROM pg_constraint
WHERE connamespace = 'public'::regnamespace AND contype IN ('p', 'f', 'u', 'c')
ORDER BY conrelid::regclass::text, contype, conname;

\qecho '=== Индексы ==='
SELECT tablename AS "таблица", indexname AS "индекс", indexdef AS "определение"
FROM pg_indexes
WHERE schemaname = 'public'
ORDER BY tablename, indexname;

\qecho '=== Проверка работы ограничений ==='
-- Каждая проверочная инструкция выполняется во вложенном блоке; любые её
-- изменения откатываются, а текст ответа СУБД записывается во временную
-- таблицу. «Принято» означает, что СУБД выполнила инструкцию.
CREATE TEMP TABLE constraint_tests (
    test_no  serial,
    test     text,
    response text
);

DO $$
DECLARE
    t record;
BEGIN
    FOR t IN SELECT * FROM (VALUES
        ('UNIQUE: два изделия с одинаковым наименованием',
         $q$INSERT INTO items (item_name, item_price) VALUES ('Тест', 100), ('Тест', 200)$q$),
        ('CHECK: отрицательная цена изделия',
         $q$INSERT INTO items (item_name, item_price) VALUES ('Тест', -1)$q$),
        ('CHECK: недопустимая единица измерения продукта',
         $q$INSERT INTO products (prod_name, prod_unit, prod_unit_price) VALUES ('Тест', 'ящик', 10)$q$),
        ('CHECK: дата заказа в будущем',
         $q$INSERT INTO orders (ord_date, ord_time, ord_address) VALUES (CURRENT_DATE + 1, '12:00', 'Омск')$q$),
        ('CHECK: нулевое количество изготовленных изделий',
         $q$WITH i AS (INSERT INTO items (item_name, item_price) VALUES ('Тест', 100) RETURNING item_ID),
                 b AS (INSERT INTO bakers (baker_full_name) VALUES ('Тест') RETURNING baker_ID)
            INSERT INTO production (prd_item_ID, prd_baker_ID, prd_qty) SELECT item_ID, baker_ID, 0 FROM i, b$q$),
        ('FOREIGN KEY: позиция ссылается на несуществующий заказ',
         $q$WITH i AS (INSERT INTO items (item_name, item_price) VALUES ('Тест', 100) RETURNING item_ID)
            INSERT INTO order_items (oi_ord_ID, oi_item_ID, oi_qty) SELECT 999, item_ID, 1 FROM i$q$),
        ('NOT NULL: заказ без адреса клиента',
         $q$INSERT INTO orders (ord_time) VALUES ('12:00')$q$),
        ('Корректные данные: изделие, заказ и позиция заказа',
         $q$WITH i AS (INSERT INTO items (item_name, item_price) VALUES ('Тест', 100) RETURNING item_ID),
                 o AS (INSERT INTO orders (ord_time, ord_address) VALUES ('12:00', 'Омск') RETURNING ord_ID)
            INSERT INTO order_items (oi_ord_ID, oi_item_ID, oi_qty) SELECT ord_ID, item_ID, 2 FROM i, o$q$)
    ) AS v(test, sql) LOOP
        BEGIN
            EXECUTE t.sql;
            RAISE EXCEPTION 'Принято';  -- откат изменений проверочной инструкции
        EXCEPTION WHEN others THEN
            INSERT INTO constraint_tests (test, response) VALUES (t.test, SQLERRM);
        END;
    END LOOP;
END $$;

SELECT test_no AS "№", test AS "проверка", response AS "ответ СУБД"
FROM constraint_tests ORDER BY test_no;

\qecho '=== Количество строк после проверки (таблицы должны остаться пустыми) ==='
SELECT 'items' AS "таблица", count(*) AS "строк" FROM items
UNION ALL SELECT 'products',    count(*) FROM products
UNION ALL SELECT 'bakers',      count(*) FROM bakers
UNION ALL SELECT 'orders',      count(*) FROM orders
UNION ALL SELECT 'order_items', count(*) FROM order_items
UNION ALL SELECT 'production',  count(*) FROM production;

\o
