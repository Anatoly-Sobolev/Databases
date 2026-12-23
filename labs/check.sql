-- Сверка базы с отчётами варианта 22 после ЛР 3–8 или восстановления копии.
DO $$
BEGIN
    -- В итоговой базе есть также две таблицы ЛР 7. Здесь проверяем только ЛР 3.
    IF (SELECT ARRAY[count(*) FILTER (WHERE contype = 'p'),
                      count(*) FILTER (WHERE contype = 'f'),
                      count(*) FILTER (WHERE contype = 'u'),
                      count(*) FILTER (WHERE contype = 'c')]
        FROM pg_constraint
        WHERE conrelid IN ('items'::regclass, 'products'::regclass, 'bakers'::regclass,
                           'orders'::regclass, 'order_items'::regclass,
                           'recipes'::regclass, 'production'::regclass))
       IS DISTINCT FROM ARRAY[7, 6, 4, 8]::bigint[] THEN
        RAISE EXCEPTION 'Состав ограничений отличается от ЛР 3';
    END IF;

    IF (SELECT count(*) FROM items) <> 8 OR (SELECT count(*) FROM products) <> 16
       OR (SELECT count(*) FROM bakers) <> 4 OR (SELECT count(*) FROM recipes) <> 50
       OR (SELECT count(*) FROM orders) <> 14 OR (SELECT count(*) FROM order_items) <> 28
       OR (SELECT count(*) FROM production) <> 31 THEN
        RAISE EXCEPTION 'Состав учебных данных отличается от ЛР 4';
    END IF;

    IF NOT EXISTS (SELECT FROM orders WHERE ord_id=13 AND ord_address='Омск, ул. Гагарина, 7, кв. 16')
       OR NOT EXISTS (SELECT FROM orders WHERE ord_id=14 AND ord_delivery_time=TIME '13:15')
       OR NOT EXISTS (SELECT FROM items WHERE item_name='Пепперони' AND item_price=577.50)
       OR EXISTS (SELECT FROM orders o WHERE NOT EXISTS (
                     SELECT FROM order_items oi WHERE oi.oi_ord_id=o.ord_id))
       OR EXISTS (SELECT FROM items i WHERE NOT EXISTS (
                     SELECT FROM recipes r WHERE r.rec_item_id=i.item_id)) THEN
        RAISE EXCEPTION 'Проверьте исправления, позиции заказов и рецептуры ЛР 4';
    END IF;

    IF (SELECT sum(oi_qty) FROM order_items JOIN orders ON ord_id = oi_ord_id
        WHERE ord_date BETWEEN DATE '2026-10-15' AND DATE '2026-10-21') IS DISTINCT FROM 23
       OR (SELECT sum(prd_qty) FROM production JOIN items ON item_id = prd_item_id
           WHERE item_name = 'Французская пицца' AND prd_date >= DATE '2026-10-01'
             AND prd_date < DATE '2026-11-01') IS DISTINCT FROM 26
       OR (SELECT sum(prd_qty) FROM production WHERE prd_date = DATE '2026-10-21') IS DISTINCT FROM 9
       OR (SELECT array_agg(item_name ORDER BY item_name)
           FROM (SELECT item_name, sum(oi_qty) AS demand FROM order_items
                 JOIN items ON item_id = oi_item_id GROUP BY item_name
                 ORDER BY demand DESC FETCH FIRST ROW WITH TIES) AS leaders
           WHERE demand = 10) IS DISTINCT FROM ARRAY['Пепперони'] THEN
        RAISE EXCEPTION 'Расхождение с четырьмя выборками ЛР 5';
    END IF;

    IF NOT EXISTS (SELECT FROM v_pizza_menu WHERE item_name = 'Маргарита' AND item_price = 450)
       OR NOT EXISTS (SELECT FROM mv_delivered_sales_by_item WHERE item_name = 'Маргарита' AND amount = 2700)
       OR NOT EXISTS (SELECT FROM mv_delivered_sales_by_day WHERE ord_date = DATE '2026-10-01' AND amount = 1477.50) THEN
        RAISE EXCEPTION 'После ЛР 6 не восстановлены исходная цена или итоги';
    END IF;

    IF (SELECT sum(cardinality(tags)) FROM pizza_menu_tags) IS DISTINCT FROM 9
       OR (SELECT array_agg(ord_id ORDER BY ord_id) FROM pizza_order_details
           WHERE details @> '{"delivery":{"contactless":true}}'::jsonb) IS DISTINCT FROM ARRAY[1,2] THEN
        RAISE EXCEPTION 'Расхождение с результатами ЛР 7';
    END IF;

    IF (SELECT count(DISTINCT (prd_date, prd_baker_id)) FROM production) <> 28
       OR (SELECT sum(prd_qty) FROM production) IS DISTINCT FROM 118 THEN
        RAISE EXCEPTION 'Расхождение со сводной таблицей ЛР 8';
    END IF;
END $$;

SELECT count(*) AS "Партий", count(DISTINCT (prd_date, prd_baker_id)) AS "Строк сводки",
       sum(prd_qty) AS "Изготовлено, шт.", 'Данные соответствуют отчётам ЛР 3–8' AS "Проверка"
FROM production;
