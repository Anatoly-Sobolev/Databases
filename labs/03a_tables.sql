-- Лабораторная работа № 3. Создание и связывание таблиц базы данных.
-- Вариант 22 «Пицца на заказ». База данных: sales.
--
-- Таблицы соответствуют сущностям ER-модели из лабораторной работы № 1:
--   ЗАКАЗ -> orders, ПОЗИЦИЯ ЗАКАЗА -> order_items, ИЗДЕЛИЕ -> items,
--   ПРОДУКТ -> products, РЕЦЕПТУРА -> recipes, ИЗГОТОВЛЕНИЕ -> production,
--   ПЕКАРЬ -> bakers.
-- По примеру пособия в CREATE TABLE заданы только типы, NOT NULL, DEFAULT
-- и PRIMARY KEY; ограничения CHECK, UNIQUE и FOREIGN KEY добавляются
-- отдельными инструкциями ALTER TABLE в файле 03b_constraints.sql.
-- Таблицы создаются в порядке «сначала родительские, затем дочерние».

-------------------------------------------------------------------
-- Создание таблицы items (ИЗДЕЛИЕ)
-------------------------------------------------------------------
CREATE TABLE items (
    item_ID    serial PRIMARY KEY,
    item_name  text NOT NULL,              -- наименование изделия
    item_price numeric(10,2) NOT NULL      -- цена изделия, руб.
);

CREATE INDEX idx_item_name ON items(item_name);

-------------------------------------------------------------------
-- Создание таблицы products (ПРОДУКТ)
-------------------------------------------------------------------
CREATE TABLE products (
    prod_ID         serial PRIMARY KEY,
    prod_name       text NOT NULL,         -- наименование продукта
    prod_unit       text NOT NULL,         -- единица измерения
    prod_unit_price numeric(10,2) NOT NULL -- цена за единицу, руб.
);

CREATE INDEX idx_prod_name ON products(prod_name);

-------------------------------------------------------------------
-- Создание таблицы bakers (ПЕКАРЬ)
-------------------------------------------------------------------
CREATE TABLE bakers (
    baker_ID        serial PRIMARY KEY,
    baker_full_name text NOT NULL          -- ФИО пекаря
);

CREATE INDEX idx_baker_full_name ON bakers(baker_full_name);

-------------------------------------------------------------------
-- Создание таблицы orders (ЗАКАЗ)
-------------------------------------------------------------------
CREATE TABLE orders (
    ord_ID            serial PRIMARY KEY,
    ord_date          date NOT NULL DEFAULT CURRENT_DATE,  -- дата заказа
    ord_time          time NOT NULL,                       -- время заказа
    ord_address       text NOT NULL,                       -- адрес клиента
    ord_delivery_time time                                 -- время доставки (пусто, пока не доставлен)
);

CREATE INDEX idx_ord_date ON orders(ord_date);

-------------------------------------------------------------------
-- Создание таблицы order_items (ПОЗИЦИЯ ЗАКАЗА)
-------------------------------------------------------------------
CREATE TABLE order_items (
    oi_ID      serial PRIMARY KEY,
    oi_ord_ID  integer NOT NULL,           -- заказ
    oi_item_ID integer NOT NULL,           -- изделие
    oi_qty     integer NOT NULL DEFAULT 1  -- количество заказанных изделий
);

CREATE INDEX idx_oi_ord_ID  ON order_items(oi_ord_ID);
CREATE INDEX idx_oi_item_ID ON order_items(oi_item_ID);

-------------------------------------------------------------------
-- Создание таблицы recipes (РЕЦЕПТУРА)
-------------------------------------------------------------------
CREATE TABLE recipes (
    rec_ID       serial PRIMARY KEY,
    rec_item_ID  integer NOT NULL,         -- изделие
    rec_prod_ID  integer NOT NULL,         -- продукт
    rec_prod_qty numeric(10,3) NOT NULL    -- количество продукта на одно изделие
);

CREATE INDEX idx_rec_item_ID ON recipes(rec_item_ID);
CREATE INDEX idx_rec_prod_ID ON recipes(rec_prod_ID);

-------------------------------------------------------------------
-- Создание таблицы production (ИЗГОТОВЛЕНИЕ)
-------------------------------------------------------------------
CREATE TABLE production (
    prd_ID       serial PRIMARY KEY,
    prd_item_ID  integer NOT NULL,         -- изделие
    prd_baker_ID integer NOT NULL,         -- пекарь
    prd_date     date NOT NULL DEFAULT CURRENT_DATE, -- дата изготовления
    prd_qty      integer NOT NULL          -- количество изготовленных изделий
);

CREATE INDEX idx_prd_item_ID  ON production(prd_item_ID);
CREATE INDEX idx_prd_baker_ID ON production(prd_baker_ID);
CREATE INDEX idx_prd_date     ON production(prd_date);
