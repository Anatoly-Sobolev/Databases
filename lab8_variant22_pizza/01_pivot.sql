-- Лабораторная работа № 8. Перекрёстные запросы.
-- Вариант 22 «Пицца на заказ». Количество изготовленных изделий по дням и пекарям.

BEGIN;
CREATE EXTENSION IF NOT EXISTS tablefunc;

-- Способ 1. Условное агрегирование по паре (дата изготовления, пекарь).
CREATE TEMP TABLE lab8_case ON COMMIT DROP AS
SELECT p.prd_date AS production_date, p.prd_baker_id AS baker_id,
       sum(CASE WHEN i.item_name = 'Маргарита'         THEN p.prd_qty ELSE 0 END) AS "Маргарита",
       sum(CASE WHEN i.item_name = 'Пепперони'         THEN p.prd_qty ELSE 0 END) AS "Пепперони",
       sum(CASE WHEN i.item_name = 'Французская пицца' THEN p.prd_qty ELSE 0 END) AS "Французская пицца",
       sum(CASE WHEN i.item_name = 'Четыре сыра'       THEN p.prd_qty ELSE 0 END) AS "Четыре сыра",
       sum(CASE WHEN i.item_name = 'Гавайская'          THEN p.prd_qty ELSE 0 END) AS "Гавайская",
       sum(CASE WHEN i.item_name = 'Мясная'             THEN p.prd_qty ELSE 0 END) AS "Мясная",
       sum(CASE WHEN i.item_name = 'Вегетарианская'    THEN p.prd_qty ELSE 0 END) AS "Вегетарианская",
       sum(CASE WHEN i.item_name = 'Кальцоне'           THEN p.prd_qty ELSE 0 END) AS "Кальцоне"
FROM production AS p JOIN items AS i ON i.item_id = p.prd_item_id
GROUP BY p.prd_date, p.prd_baker_id;

SELECT c.production_date AS "Дата", b.baker_full_name AS "Пекарь",
       c."Маргарита", c."Пепперони", c."Французская пицца", c."Четыре сыра",
       c."Гавайская", c."Мясная", c."Вегетарианская", c."Кальцоне"
FROM lab8_case AS c JOIN bakers AS b USING (baker_id)
ORDER BY c.production_date, b.baker_full_name, c.baker_id;

-- Способ 2. crosstab: источник сначала суммирует партии одного изделия.
-- dense_rank даёт один ключ для пары (дата, пекарь); дата и код пекаря
-- передаются как дополнительные столбцы. Список категорий задаёт порядок.
CREATE TEMP TABLE lab8_crosstab ON COMMIT DROP AS
SELECT production_date, baker_id,
       coalesce("Маргарита", 0) AS "Маргарита",
       coalesce("Пепперони", 0) AS "Пепперони",
       coalesce("Французская пицца", 0) AS "Французская пицца",
       coalesce("Четыре сыра", 0) AS "Четыре сыра",
       coalesce("Гавайская", 0) AS "Гавайская",
       coalesce("Мясная", 0) AS "Мясная",
       coalesce("Вегетарианская", 0) AS "Вегетарианская",
       coalesce("Кальцоне", 0) AS "Кальцоне"
FROM crosstab(
    $source$
        SELECT dense_rank() OVER (ORDER BY p.prd_date, p.prd_baker_id) AS row_id,
               p.prd_date, p.prd_baker_id, i.item_name, sum(p.prd_qty)
        FROM production AS p JOIN items AS i ON i.item_id = p.prd_item_id
        GROUP BY p.prd_date, p.prd_baker_id, i.item_name
        ORDER BY row_id, i.item_name
    $source$,
    $categories$
        SELECT name FROM (VALUES
            (1, 'Маргарита'), (2, 'Пепперони'), (3, 'Французская пицца'),
            (4, 'Четыре сыра'), (5, 'Гавайская'), (6, 'Мясная'),
            (7, 'Вегетарианская'), (8, 'Кальцоне')
        ) AS categories(position, name)
        ORDER BY position
    $categories$
) AS pivot (
    row_id bigint, production_date date, baker_id integer,
    "Маргарита" bigint, "Пепперони" bigint, "Французская пицца" bigint,
    "Четыре сыра" bigint, "Гавайская" bigint, "Мясная" bigint,
    "Вегетарианская" bigint, "Кальцоне" bigint
);

SELECT c.production_date AS "Дата", b.baker_full_name AS "Пекарь",
       c."Маргарита", c."Пепперони", c."Французская пицца", c."Четыре сыра",
       c."Гавайская", c."Мясная", c."Вегетарианская", c."Кальцоне"
FROM lab8_crosstab AS c JOIN bakers AS b USING (baker_id)
ORDER BY c.production_date, b.baker_full_name, c.baker_id;

-- Проверяем все строки в обе стороны и общую сумму исходной таблицы.
DO $$
BEGIN
    IF EXISTS (
        (TABLE lab8_case EXCEPT ALL TABLE lab8_crosstab)
        UNION ALL
        (TABLE lab8_crosstab EXCEPT ALL TABLE lab8_case)
    ) THEN
        RAISE EXCEPTION 'Итоги условного агрегирования и crosstab различаются';
    END IF;
    IF (SELECT sum("Маргарита" + "Пепперони" + "Французская пицца" +
                  "Четыре сыра" + "Гавайская" + "Мясная" +
                  "Вегетарианская" + "Кальцоне") FROM lab8_case)
       IS DISTINCT FROM (SELECT sum(prd_qty) FROM production) THEN
        RAISE EXCEPTION 'Сумма сводного отчёта отличается от исходных данных';
    END IF;
END $$;

SELECT count(*) AS "Строк сводного отчёта",
       sum("Маргарита" + "Пепперони" + "Французская пицца" + "Четыре сыра" +
           "Гавайская" + "Мясная" + "Вегетарианская" + "Кальцоне") AS "Всего изделий",
       'Результаты обоих способов совпадают' AS "Проверка"
FROM lab8_case;

COMMIT;
