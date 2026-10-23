-- Лабораторная работа № 3. Ограничения целостности и связи между таблицами.
-- Вариант 22 «Пицца на заказ». База данных: sales.
-- Выполняется после 01_create_tables.sql.

-------------------------------------------------------------------
-- Ограничения UNIQUE
-------------------------------------------------------------------
ALTER TABLE items
ADD CONSTRAINT uq_item_name UNIQUE (item_name);

ALTER TABLE products
ADD CONSTRAINT uq_prod_name UNIQUE (prod_name);

-- изделие не может дважды входить в один заказ отдельными позициями
ALTER TABLE order_items
ADD CONSTRAINT uq_oi_ord_item UNIQUE (oi_ord_ID, oi_item_ID);

-- продукт указывается в рецептуре изделия один раз
ALTER TABLE recipes
ADD CONSTRAINT uq_rec_item_prod UNIQUE (rec_item_ID, rec_prod_ID);

-------------------------------------------------------------------
-- Ограничения CHECK
-------------------------------------------------------------------
ALTER TABLE items
ADD CONSTRAINT ch_item_price CHECK (item_price > 0);

ALTER TABLE products
ADD CONSTRAINT ch_prod_unit CHECK (prod_unit IN ('кг', 'г', 'л', 'мл', 'шт'));

ALTER TABLE products
ADD CONSTRAINT ch_prod_unit_price CHECK (prod_unit_price > 0);

ALTER TABLE orders
ADD CONSTRAINT ch_ord_date CHECK (ord_date > DATE '2000-01-01' AND ord_date <= CURRENT_DATE);

ALTER TABLE order_items
ADD CONSTRAINT ch_oi_qty CHECK (oi_qty > 0 AND oi_qty <= 100);

ALTER TABLE recipes
ADD CONSTRAINT ch_rec_prod_qty CHECK (rec_prod_qty > 0);

ALTER TABLE production
ADD CONSTRAINT ch_prd_date CHECK (prd_date > DATE '2000-01-01' AND prd_date <= CURRENT_DATE);

ALTER TABLE production
ADD CONSTRAINT ch_prd_qty CHECK (prd_qty > 0);

-------------------------------------------------------------------
-- Определение внешних ключей
-------------------------------------------------------------------
-- ЗАКАЗ 1 : N ПОЗИЦИЯ ЗАКАЗА: позиции удаляются вместе с заказом
ALTER TABLE order_items
ADD CONSTRAINT fk_oi_order
        FOREIGN KEY (oi_ord_ID) REFERENCES orders(ord_ID)
        ON DELETE CASCADE ON UPDATE CASCADE;

-- ИЗДЕЛИЕ 1 : N ПОЗИЦИЯ ЗАКАЗА: нельзя удалить изделие, которое заказывали
ALTER TABLE order_items
ADD CONSTRAINT fk_oi_item
        FOREIGN KEY (oi_item_ID) REFERENCES items(item_ID)
        ON DELETE RESTRICT ON UPDATE CASCADE;

-- ИЗДЕЛИЕ 1 : N РЕЦЕПТУРА: рецептура удаляется вместе с изделием
ALTER TABLE recipes
ADD CONSTRAINT fk_rec_item
        FOREIGN KEY (rec_item_ID) REFERENCES items(item_ID)
        ON DELETE CASCADE ON UPDATE CASCADE;

-- ПРОДУКТ 1 : N РЕЦЕПТУРА: нельзя удалить продукт, входящий в рецептуру
ALTER TABLE recipes
ADD CONSTRAINT fk_rec_prod
        FOREIGN KEY (rec_prod_ID) REFERENCES products(prod_ID)
        ON DELETE RESTRICT ON UPDATE CASCADE;

-- ИЗДЕЛИЕ 1 : N ИЗГОТОВЛЕНИЕ: история изготовления сохраняется
ALTER TABLE production
ADD CONSTRAINT fk_prd_item
        FOREIGN KEY (prd_item_ID) REFERENCES items(item_ID)
        ON DELETE RESTRICT ON UPDATE CASCADE;

-- ПЕКАРЬ 1 : N ИЗГОТОВЛЕНИЕ: история изготовления сохраняется
ALTER TABLE production
ADD CONSTRAINT fk_prd_baker
        FOREIGN KEY (prd_baker_ID) REFERENCES bakers(baker_ID)
        ON DELETE RESTRICT ON UPDATE CASCADE;

-------------------------------------------------------------------
-- Комментарии к таблицам (отображаются в pgAdmin)
-------------------------------------------------------------------
COMMENT ON TABLE items       IS 'Изделие (ИЗДЕЛИЕ)';
COMMENT ON TABLE products    IS 'Продукт (ПРОДУКТ)';
COMMENT ON TABLE bakers      IS 'Пекарь (ПЕКАРЬ)';
COMMENT ON TABLE orders      IS 'Заказ (ЗАКАЗ)';
COMMENT ON TABLE order_items IS 'Позиция заказа (ПОЗИЦИЯ ЗАКАЗА)';
COMMENT ON TABLE recipes     IS 'Рецептура изделия (РЕЦЕПТУРА)';
COMMENT ON TABLE production  IS 'Изготовление изделий (ИЗГОТОВЛЕНИЕ)';
