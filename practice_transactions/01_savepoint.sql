-- Практическая работа по пособию, с. 139–140. Вариант 22, база sales.
-- Рабочая копия двух строк существует только в текущем сеансе.
BEGIN;
CREATE TEMP TABLE price_test (LIKE public.items INCLUDING CONSTRAINTS)
    ON COMMIT PRESERVE ROWS;
INSERT INTO price_test
SELECT * FROM public.items WHERE item_name IN ('Маргарита', 'Пепперони');
SELECT 'До изменения' AS stage, item_name, item_price
FROM price_test ORDER BY item_name;

UPDATE price_test SET item_price = item_price + 10 WHERE item_name = 'Маргарита';
SAVEPOINT correct_price;
UPDATE price_test SET item_price = item_price + 100 WHERE item_name = 'Пепперони';
SELECT 'После двух изменений' AS stage, item_name, item_price
FROM price_test ORDER BY item_name;

ROLLBACK TO SAVEPOINT correct_price;
RELEASE SAVEPOINT correct_price;
SELECT 'После частичного отката' AS stage, item_name, item_price
FROM price_test ORDER BY item_name;
COMMIT;

-- Новая команда после COMMIT видит результат завершённой транзакции.
SELECT p.item_name AS "Изделие", i.item_price AS "Исходная цена",
       p.item_price AS "После COMMIT", p.item_price - i.item_price AS "Разница"
FROM price_test p JOIN public.items i USING (item_id)
ORDER BY p.item_name;

DO $$
BEGIN
    IF (SELECT count(*) FROM price_test) <> 2
       OR NOT EXISTS (SELECT FROM price_test p JOIN public.items i USING (item_id)
                      WHERE p.item_name = 'Маргарита' AND p.item_price = i.item_price + 10)
       OR NOT EXISTS (SELECT FROM price_test p JOIN public.items i USING (item_id)
                      WHERE p.item_name = 'Пепперони' AND p.item_price = i.item_price) THEN
        RAISE EXCEPTION 'Частичный откат не подтверждён';
    END IF;
END $$;
DROP TABLE pg_temp.price_test;
