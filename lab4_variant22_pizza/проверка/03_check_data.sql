-- ЛР4. Шаг 3. Контроль согласованности введенных данных (только чтение).
-- Проверяется, что в таблицах есть данные для запросов варианта 22;
-- сами запросы на выборку строятся в лабораторной работе № 6.
-- Дата отсчета 21.10.2026 - последний день, за который введены данные.
-- Запуск: psql -h localhost -p 5432 -U postgres -d sales -q -f 03_check_data.sql > 03_check_data_output.txt
\encoding UTF8
\pset pager off

\qecho '=== Количество строк в таблицах ==='
SELECT 'items' AS "таблица", count(*) AS "строк" FROM items
UNION ALL SELECT 'products',    count(*) FROM products
UNION ALL SELECT 'bakers',      count(*) FROM bakers
UNION ALL SELECT 'recipes',     count(*) FROM recipes
UNION ALL SELECT 'orders',      count(*) FROM orders
UNION ALL SELECT 'order_items', count(*) FROM order_items
UNION ALL SELECT 'production',  count(*) FROM production;

\qecho '=== Строки без родительской записи (должно быть 0) ==='
SELECT
    (SELECT count(*) FROM order_items oi LEFT JOIN orders o ON o.ord_ID = oi.oi_ord_ID WHERE o.ord_ID IS NULL) AS "позиции без заказа",
    (SELECT count(*) FROM orders o WHERE NOT EXISTS (SELECT 1 FROM order_items oi WHERE oi.oi_ord_ID = o.ord_ID)) AS "заказы без позиций",
    (SELECT count(*) FROM items i WHERE NOT EXISTS (SELECT 1 FROM recipes r WHERE r.rec_item_ID = i.item_ID)) AS "изделия без рецептуры";

\qecho '=== Период данных ==='
SELECT (SELECT min(ord_date) FROM orders) AS "первый заказ",
       (SELECT max(ord_date) FROM orders) AS "последний заказ",
       (SELECT min(prd_date) FROM production) AS "начало изготовления",
       (SELECT max(prd_date) FROM production) AS "конец изготовления";

\qecho '=== Заказано изделий за неделю 15.10-21.10.2026 ==='
SELECT i.item_name AS "изделие", sum(oi.oi_qty) AS "заказано, шт."
FROM order_items oi
JOIN orders o ON o.ord_ID = oi.oi_ord_ID
JOIN items i ON i.item_ID = oi.oi_item_ID
WHERE o.ord_date > DATE '2026-10-21' - 7
GROUP BY i.item_name
ORDER BY 2 DESC, 1;

\qecho '=== Изготовлено «Французской пиццы» за месяц до 21.10.2026 ==='
SELECT sum(p.prd_qty) AS "изготовлено, шт."
FROM production p
JOIN items i ON i.item_ID = p.prd_item_ID
WHERE i.item_name = 'Французская пицца'
  AND p.prd_date > DATE '2026-10-21' - INTERVAL '1 month';

\qecho '=== Заказано изделий за весь период ==='
SELECT i.item_name AS "изделие", sum(oi.oi_qty) AS "заказано, шт."
FROM order_items oi
JOIN items i ON i.item_ID = oi.oi_item_ID
GROUP BY i.item_name
ORDER BY 2 DESC, 1;
