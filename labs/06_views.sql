-- Лабораторная работа № 6. Создание представлений.
-- Вариант 22 «Пицца на заказ». База данных sales (ЛР № 3–4).

CREATE OR REPLACE VIEW v_pizza_menu AS
SELECT item_id, item_name, item_price
FROM items
WHERE item_price <= 1000
ORDER BY item_name
WITH LOCAL CHECK OPTION;

CREATE OR REPLACE VIEW v_delivered_order_lines AS
SELECT o.ord_id, o.ord_date, i.item_id, i.item_name,
       oi.oi_qty, i.item_price, oi.oi_qty * i.item_price AS line_total
FROM orders AS o
JOIN order_items AS oi ON oi.oi_ord_id = o.ord_id
JOIN items AS i ON i.item_id = oi.oi_item_id
WHERE o.ord_delivery_time IS NOT NULL
ORDER BY o.ord_date, o.ord_id, i.item_name;

-- Материализованные представления хранят итоги на момент заполнения.
CREATE MATERIALIZED VIEW IF NOT EXISTS mv_delivered_sales_by_item AS
SELECT item_id, item_name, sum(oi_qty) AS units, sum(line_total) AS amount
FROM v_delivered_order_lines
GROUP BY item_id, item_name;

CREATE MATERIALIZED VIEW IF NOT EXISTS mv_delivered_sales_by_day AS
SELECT ord_date, count(DISTINCT ord_id) AS order_count,
       sum(oi_qty) AS units, sum(line_total) AS amount
FROM v_delivered_order_lines
GROUP BY ord_date;

REFRESH MATERIALIZED VIEW mv_delivered_sales_by_item;
REFRESH MATERIALIZED VIEW mv_delivered_sales_by_day;

ALTER VIEW v_pizza_menu SET (security_barrier = true);
CREATE VIEW v_lab6_temporary AS SELECT item_id FROM items;
DROP VIEW v_lab6_temporary;

-- Контроль на примере «Маргариты» в заказе за 01.10.2026.
-- Все изменения цен и результаты REFRESH ниже откатываются.
BEGIN;

CREATE TEMP VIEW lab6_control AS
SELECT m.item_price AS menu_price, l.line_total AS order_line_amount,
       i.amount AS item_snapshot, d.amount AS day_snapshot
FROM v_pizza_menu AS m
JOIN v_delivered_order_lines AS l USING (item_id)
JOIN mv_delivered_sales_by_item AS i USING (item_id)
JOIN mv_delivered_sales_by_day AS d USING (ord_date)
WHERE m.item_name = 'Маргарита' AND l.ord_date = DATE '2026-10-01';

CREATE TEMP TABLE lab6_initial ON COMMIT DROP AS
SELECT * FROM lab6_control;

SELECT 'Исходные значения' AS stage, * FROM lab6_control;

UPDATE items
SET item_price = item_price + 10
WHERE item_name = 'Маргарита';

SELECT 'После UPDATE таблицы' AS stage, * FROM lab6_control;

UPDATE v_pizza_menu
SET item_price = item_price + 5
WHERE item_name = 'Маргарита'
RETURNING item_name, item_price;

SELECT 'После UPDATE представления' AS stage, * FROM lab6_control;
SELECT item_price AS price_in_base_table
FROM items WHERE item_name = 'Маргарита';

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM lab6_control AS c CROSS JOIN lab6_initial AS a
        WHERE c.menu_price = a.menu_price + 15
          AND c.order_line_amount = a.order_line_amount + 30
          AND c.item_snapshot = a.item_snapshot
          AND c.day_snapshot = a.day_snapshot
    ) THEN
        RAISE EXCEPTION 'Не подтверждено автоматическое обновление VIEW';
    END IF;
END $$;

REFRESH MATERIALIZED VIEW mv_delivered_sales_by_item;
REFRESH MATERIALIZED VIEW mv_delivered_sales_by_day;
SELECT 'После REFRESH' AS stage, * FROM lab6_control;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM lab6_control AS c CROSS JOIN lab6_initial AS a
        WHERE c.item_snapshot > a.item_snapshot
          AND c.day_snapshot = a.day_snapshot + 30
    ) THEN
        RAISE EXCEPTION 'Не подтверждено обновление материализованных итогов';
    END IF;
END $$;

ROLLBACK;
