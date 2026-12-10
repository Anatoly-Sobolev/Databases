-- Лабораторная работа № 7. Работа с массивами и типами JSON.
-- Вариант 22 «Пицца на заказ». База данных sales (ЛР № 3–4).

BEGIN;

CREATE TABLE IF NOT EXISTS pizza_menu_tags (
    item_id integer PRIMARY KEY REFERENCES items (item_id) ON DELETE CASCADE,
    tags text[] NOT NULL CHECK (cardinality(tags) > 0)
);

INSERT INTO pizza_menu_tags (item_id, tags)
SELECT i.item_id, s.tags
FROM items AS i
JOIN (VALUES
    ('Маргарита', ARRAY['классика', 'без мяса']),
    ('Пепперони', ARRAY['пикантная', 'на томатном соусе', 'с колбасой']),
    ('Французская пицца', ARRAY['на сливочном соусе', 'с грибами']),
    ('Вегетарианская', ARRAY['без мяса'])
) AS s(item_name, tags) USING (item_name)
ON CONFLICT (item_id) DO UPDATE SET tags = EXCLUDED.tags;

-- Индексация с 1 и массивы переменной длины.
SELECT i.item_name, t.tags[1] AS first_tag, cardinality(t.tags) AS tag_count
FROM pizza_menu_tags AS t JOIN items AS i USING (item_id)
ORDER BY i.item_id;

SELECT i.item_name, t.tags
FROM pizza_menu_tags AS t JOIN items AS i USING (item_id)
WHERE t.tags @> ARRAY['без мяса']::text[]
ORDER BY i.item_id;

SELECT i.item_name, t.tags
FROM pizza_menu_tags AS t JOIN items AS i USING (item_id)
WHERE t.tags && ARRAY['классика', 'с грибами']::text[]
ORDER BY i.item_id;

UPDATE pizza_menu_tags AS t
SET tags = array_append(t.tags, 'овощная')
FROM items AS i
WHERE t.item_id = i.item_id AND i.item_name = 'Вегетарианская';

SELECT i.item_name, x.position, x.tag
FROM pizza_menu_tags AS t JOIN items AS i USING (item_id)
CROSS JOIN LATERAL unnest(t.tags) WITH ORDINALITY AS x(tag, position)
ORDER BY i.item_id, x.position;

CREATE TABLE IF NOT EXISTS pizza_order_details (
    ord_id integer PRIMARY KEY REFERENCES orders (ord_id) ON DELETE CASCADE,
    details jsonb NOT NULL CHECK (jsonb_typeof(details) = 'object')
);

INSERT INTO pizza_order_details (ord_id, details)
SELECT o.ord_id, s.details
FROM orders AS o
JOIN (VALUES
    (1, '{"source":"сайт","delivery":{"entrance":1,"contactless":true},"notes":["позвонить"]}'::jsonb),
    (2, '{"source":"телефон","delivery":{"entrance":2,"contactless":false},"notes":[]}'::jsonb),
    (3, '{"source":"сайт","delivery":{"entrance":3,"contactless":false},"notes":["оплата картой"]}'::jsonb)
) AS s(ord_id, details) USING (ord_id)
ON CONFLICT (ord_id) DO UPDATE SET details = EXCLUDED.details;

CREATE INDEX IF NOT EXISTS idx_pizza_order_details_gin
    ON pizza_order_details USING GIN (details);

-- -> возвращает JSONB, ->> и #>> возвращают текст.
-- Индекс первого элемента JSON-массива равен 0.
SELECT ord_id, details ->> 'source' AS source,
       details -> 'delivery' AS delivery,
       details #>> '{delivery,entrance}' AS entrance,
       details -> 'notes' ->> 0 AS first_note
FROM pizza_order_details
ORDER BY ord_id;

SELECT ord_id FROM pizza_order_details
WHERE details @> '{"delivery":{"contactless":true}}'::jsonb
ORDER BY ord_id;
SELECT ord_id FROM pizza_order_details
WHERE details ? 'notes' AND details ->> 'source' = 'сайт'
ORDER BY ord_id;

UPDATE pizza_order_details
SET details = jsonb_set(details, '{delivery,contactless}', 'true'::jsonb)
WHERE ord_id = 2;

UPDATE pizza_order_details
SET details = jsonb_set(details, '{notes,0}', to_jsonb('не звонить в домофон'::text))
WHERE ord_id = 2;

SELECT ord_id, details #>> '{delivery,contactless}' AS contactless,
       details -> 'notes' ->> 0 AS first_note
FROM pizza_order_details WHERE ord_id = 2;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pizza_menu_tags AS t JOIN items AS i USING (item_id)
        WHERE i.item_name = 'Вегетарианская' AND t.tags[2] = 'овощная'
    ) OR NOT EXISTS (
        SELECT 1 FROM pizza_order_details
        WHERE ord_id = 2
          AND details @> '{"delivery":{"contactless":true}}'::jsonb
          AND details -> 'notes' ->> 0 = 'не звонить в домофон'
    ) THEN
        RAISE EXCEPTION 'Изменения массива или JSON-объекта не подтверждены';
    END IF;
END $$;

COMMIT;
