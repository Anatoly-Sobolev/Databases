-- Демонстрация в Query Tool или psql после run_labs.sql или восстановления sales.backup.
-- Только чтение. Временная сводка ЛР 8 создаётся отдельным скриптом 01_pivot.sql.

-- ЛР 2. Свойства открытой базы.
SELECT datname, pg_encoding_to_char(encoding) AS encoding, datcollate, datctype
FROM pg_database WHERE datname = current_database();

-- ЛР 3. Все внешние ключи учебной схемы.
SELECT conrelid::regclass AS "Таблица", conname AS "Связь",
       pg_get_constraintdef(oid) AS "Определение"
FROM pg_constraint
WHERE connamespace = 'public'::regnamespace AND contype = 'f'
ORDER BY 1, 2;

-- ЛР 4. Исправленные строки заказа и выпуска.
SELECT ord_id, ord_address, ord_delivery_time
FROM orders WHERE ord_id IN (13, 14) ORDER BY ord_id;

SELECT prd_date, item_name, prd_qty
FROM production JOIN items ON item_id = prd_item_id
WHERE prd_date = DATE '2026-10-20' AND item_name = 'Французская пицца';

-- ЛР 5. Спрос за неделю и с начала наблюдений.
SELECT i.item_name,
       sum(oi.oi_qty) FILTER (WHERE o.ord_date BETWEEN DATE '2026-10-15' AND DATE '2026-10-21') AS "За неделю",
       sum(oi.oi_qty) AS "За весь период"
FROM order_items oi JOIN items i ON i.item_id = oi.oi_item_id
JOIN orders o ON o.ord_id = oi.oi_ord_id
GROUP BY i.item_id, i.item_name
ORDER BY 2 DESC, 1;

-- ЛР 6. Стоимость позиции и сохранённые итоги после отката опыта с ценой.
SELECT l.item_name, l.item_price, l.line_total, i.amount AS "По изделию", d.amount AS "За день"
FROM v_delivered_order_lines l
JOIN mv_delivered_sales_by_item i USING (item_id)
JOIN mv_delivered_sales_by_day d USING (ord_date)
WHERE l.item_name = 'Маргарита' AND l.ord_date = DATE '2026-10-01';

-- ЛР 7. Массив и вложенное поле JSONB.
SELECT item_name, tags, cardinality(tags) AS "Число меток"
FROM pizza_menu_tags JOIN items USING (item_id) ORDER BY item_id;

SELECT ord_id, details ->> 'source' AS "Источник",
       details #>> '{delivery,contactless}' AS "Без контакта",
       details -> 'notes' ->> 0 AS "Примечание"
FROM pizza_order_details ORDER BY ord_id;

-- ЛР 8. Суммы для проверки последней строки сводной таблицы.
SELECT coalesce(item_name, 'Итого') AS "Изделие", sum(prd_qty) AS "Выпуск, шт."
FROM production JOIN items ON item_id = prd_item_id
GROUP BY ROLLUP(item_name) ORDER BY grouping(item_name), item_name;
