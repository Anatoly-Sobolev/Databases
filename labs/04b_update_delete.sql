-- Лабораторная работа № 4. Исправление введенных данных (UPDATE, DELETE).
-- Вариант 22 «Пицца на заказ». База данных: sales.
-- Выполняется после 04a_insert.sql. После изменений выполняются
-- контрольные запросы. Запускать один раз на исходных данных.

-------------------------------------------------------------------
-- 1. UPDATE: исправление опечатки в адресе клиента заказа № 13
-------------------------------------------------------------------
SELECT ord_ID, ord_address FROM orders WHERE ord_address LIKE '%Гагрина%';

UPDATE orders
SET ord_address = 'Омск, ул. Гагарина, 7, кв. 16'
WHERE ord_address = 'Омск, ул. Гагрина, 7, кв. 16';

SELECT ord_ID, ord_address FROM orders WHERE ord_address LIKE '%Гагарина%';

-------------------------------------------------------------------
-- 2. UPDATE: отметка о доставке заказа № 14
-------------------------------------------------------------------
UPDATE orders
SET ord_delivery_time = '13:15'
WHERE ord_ID = 14 AND ord_delivery_time IS NULL;

SELECT * FROM orders WHERE ord_ID = 14;

-------------------------------------------------------------------
-- 3. UPDATE: повышение цены изделия «Пепперони» на 5 %
-------------------------------------------------------------------
UPDATE items
SET item_price = round(item_price * 1.05, 2)
WHERE item_name = 'Пепперони';

SELECT * FROM items WHERE item_name = 'Пепперони';

-------------------------------------------------------------------
-- 4. UPDATE с подзапросом: исправление количества изготовленной
--    «Французской пиццы» за 20.10.2026 (введено 4 вместо 5)
-------------------------------------------------------------------
UPDATE production
SET prd_qty = 5
WHERE prd_date = '2026-10-20'
  AND prd_item_ID = (SELECT item_ID FROM items WHERE item_name = 'Французская пицца');

SELECT * FROM production WHERE prd_date = '2026-10-20' ORDER BY prd_ID;

-------------------------------------------------------------------
-- 5. DELETE: клиент отказался от «Вегетарианской» в заказе № 14
-------------------------------------------------------------------
DELETE FROM order_items
WHERE oi_ord_ID = 14
  AND oi_item_ID = (SELECT item_ID FROM items WHERE item_name = 'Вегетарианская');

SELECT * FROM order_items WHERE oi_ord_ID = 14 ORDER BY oi_ID;

-------------------------------------------------------------------
-- 6. DELETE с каскадом: удаление ошибочно оформленного тестового заказа.
--    Позиции заказа удаляются автоматически (fk_oi_order, ON DELETE CASCADE).
-------------------------------------------------------------------
INSERT INTO orders (ord_date, ord_time, ord_address)
VALUES ('2026-10-21', '12:40', 'Тестовый заказ');

INSERT INTO order_items (oi_ord_ID, oi_item_ID, oi_qty)
SELECT ord_ID, 1, 1 FROM orders WHERE ord_address = 'Тестовый заказ';

SELECT o.ord_ID, o.ord_address, oi.oi_ID, oi.oi_item_ID, oi.oi_qty
FROM orders o JOIN order_items oi ON oi.oi_ord_ID = o.ord_ID
WHERE o.ord_address = 'Тестовый заказ';

DELETE FROM orders WHERE ord_address = 'Тестовый заказ';

SELECT count(*) AS "позиций без заказа"
FROM order_items WHERE oi_ord_ID NOT IN (SELECT ord_ID FROM orders);

-------------------------------------------------------------------
-- 7. Проверка ограничений: ошибочные изменения отклоняются СУБД.
--    Каждая инструкция выполняется во вложенном блоке, ответ СУБД
--    записывается во временную таблицу.
-------------------------------------------------------------------
CREATE TEMP TABLE change_tests (
    test_no  serial,
    test     text,
    response text
);

DO $$
DECLARE
    t record;
    failed_constraint text;
BEGIN
    FOR t IN SELECT * FROM (VALUES
        ('fk_oi_item', 'DELETE изделия, которое уже заказывали (fk_oi_item, RESTRICT)',
         $q$DELETE FROM items WHERE item_name = 'Маргарита'$q$),
        ('ch_oi_qty', 'UPDATE: отрицательное количество в позиции заказа (ch_oi_qty)',
         $q$UPDATE order_items SET oi_qty = -1 WHERE oi_ID = 1$q$),
        ('ch_prod_unit', 'INSERT: неизвестная единица измерения (ch_prod_unit)',
         $q$INSERT INTO products (prod_name, prod_unit, prod_unit_price) VALUES ('Соль', 'пачка', 30.00)$q$),
        ('uq_rec_item_prod', 'INSERT: повторный продукт в рецептуре изделия (uq_rec_item_prod)',
         $q$INSERT INTO recipes (rec_item_ID, rec_prod_ID, rec_prod_qty) VALUES (1, 1, 0.1)$q$)
    ) AS v(expected_constraint, test, sql) LOOP
        BEGIN
            EXECUTE t.sql;
            RAISE EXCEPTION 'Операция не отклонена: %', t.test;
        EXCEPTION WHEN integrity_constraint_violation THEN
            GET STACKED DIAGNOSTICS failed_constraint = CONSTRAINT_NAME;
            IF failed_constraint IS DISTINCT FROM t.expected_constraint THEN
                RAISE;
            END IF;
            INSERT INTO change_tests (test, response) VALUES (t.test, SQLERRM);
        END;
    END LOOP;
END $$;

SELECT test_no AS "№", test AS "проверка", response AS "ответ СУБД"
FROM change_tests ORDER BY test_no;

-------------------------------------------------------------------
-- Итоговое количество строк в таблицах
-------------------------------------------------------------------
SELECT 'items' AS "таблица", count(*) AS "строк" FROM items
UNION ALL SELECT 'products',    count(*) FROM products
UNION ALL SELECT 'bakers',      count(*) FROM bakers
UNION ALL SELECT 'recipes',     count(*) FROM recipes
UNION ALL SELECT 'orders',      count(*) FROM orders
UNION ALL SELECT 'order_items', count(*) FROM order_items
UNION ALL SELECT 'production',  count(*) FROM production;
