-- Лабораторная работа № 5. Создание запросов на выборку.
-- Вариант 22 «Пицца на заказ». База данных: sales.
--
-- Запросы построены для структуры и данных, созданных в ЛР № 3–4.
-- Перекрестный запрос не выполняется согласно заданию ЛР № 5.

\pset null 'NULL'

-------------------------------------------------------------------
-- 1. Количество заказанных за неделю изделий по каждому изделию.
-- За конец отчетной недели принимается последняя дата заказа в базе.
-------------------------------------------------------------------
WITH report_period AS (
    SELECT MAX(ord_date) AS date_to
    FROM orders
)
SELECT
    i.item_name AS "Изделие",
    COALESCE(SUM(oi.oi_qty) FILTER (
        WHERE o.ord_date BETWEEN p.date_to - 6 AND p.date_to
    ), 0) AS "Заказано за неделю, шт."
FROM items AS i
CROSS JOIN report_period AS p
LEFT JOIN order_items AS oi ON oi.oi_item_ID = i.item_ID
LEFT JOIN orders AS o ON o.ord_ID = oi.oi_ord_ID
GROUP BY i.item_ID, i.item_name
ORDER BY "Заказано за неделю, шт." DESC, i.item_name;

-------------------------------------------------------------------
-- 2. Количество «Французской пиццы», изготовленной за последний
-- календарный месяц, представленный в журнале изготовления.
-------------------------------------------------------------------
WITH report_month AS (
    SELECT date_trunc('month', MAX(prd_date))::date AS month_start
    FROM production
)
SELECT
    i.item_name AS "Изделие",
    to_char(m.month_start, 'YYYY-MM') AS "Отчетный месяц",
    COALESCE(SUM(p.prd_qty), 0) AS "Изготовлено, шт."
FROM report_month AS m
JOIN items AS i ON i.item_name = 'Французская пицца'
LEFT JOIN production AS p
       ON p.prd_item_ID = i.item_ID
      AND p.prd_date >= m.month_start
      AND p.prd_date <  m.month_start + INTERVAL '1 month'
GROUP BY i.item_name, m.month_start;

-------------------------------------------------------------------
-- 3. Продукция, изготовленная в указанный день.
-- Дату в CTE params можно заменить на требуемую.
-------------------------------------------------------------------
WITH params(report_date) AS (
    VALUES (DATE '2026-10-21')
)
SELECT
    p.prd_date AS "Дата",
    i.item_name AS "Изделие",
    b.baker_full_name AS "Пекарь",
    p.prd_qty AS "Изготовлено, шт."
FROM production AS p
JOIN items AS i ON i.item_ID = p.prd_item_ID
JOIN bakers AS b ON b.baker_ID = p.prd_baker_ID
JOIN params AS x ON x.report_date = p.prd_date
ORDER BY i.item_name, b.baker_full_name;

-------------------------------------------------------------------
-- 4. Изделие, пользующееся наибольшим спросом.
-- DENSE_RANK сохраняет все изделия при одинаковом максимуме.
-------------------------------------------------------------------
WITH demand AS (
    SELECT
        i.item_ID,
        i.item_name,
        COALESCE(SUM(oi.oi_qty), 0) AS ordered_qty
    FROM items AS i
    LEFT JOIN order_items AS oi ON oi.oi_item_ID = i.item_ID
    GROUP BY i.item_ID, i.item_name
),
ranked AS (
    SELECT
        item_name,
        ordered_qty,
        DENSE_RANK() OVER (ORDER BY ordered_qty DESC) AS demand_rank
    FROM demand
)
SELECT
    item_name AS "Изделие",
    ordered_qty AS "Заказано всего, шт."
FROM ranked
WHERE demand_rank = 1
ORDER BY item_name;
