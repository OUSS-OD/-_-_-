BEGIN;

-- Представление 1: каталог книг
CREATE VIEW v_book_catalog AS
SELECT
    b.book_id,
    b.title,
    STRING_AGG(a.full_name, ', ' ORDER BY a.full_name) AS authors,
    c.name AS category,
    p.name AS publisher,
    b.publication_year,
    b.price,
    b.stock_quantity
FROM books b
JOIN categories c
    ON b.category_id = c.category_id
JOIN publishers p
    ON b.publisher_id = p.publisher_id
LEFT JOIN book_authors ba
    ON b.book_id = ba.book_id
LEFT JOIN authors a
    ON ba.author_id = a.author_id
GROUP BY b.book_id, c.name, p.name;

-- Представление 2: сводная информация о заказах
CREATE VIEW v_order_summary AS
SELECT
    o.order_id,
    c.full_name AS customer,
    o.order_date,
    o.status,
    COALESCE(SUM(oi.quantity), 0) AS total_quantity,
    COALESCE(SUM(oi.quantity * oi.unit_price), 0)
        AS total_amount
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
LEFT JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY o.order_id, c.full_name;

-- Функция расчёта стоимости заказа
CREATE FUNCTION get_order_total(p_order_id INTEGER)
RETURNS NUMERIC
LANGUAGE SQL
STABLE
AS $$
    SELECT COALESCE(
        SUM(quantity * unit_price), 0
    )
    FROM order_items
    WHERE order_id = p_order_id;
$$;

-- Триггерная функция
CREATE FUNCTION set_order_item_price()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.unit_price IS NULL THEN
        SELECT price INTO NEW.unit_price
        FROM books
        WHERE book_id = NEW.book_id;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'Книга не найдена'
                USING ERRCODE = '23503';
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

-- Триггер автоматического заполнения цены
CREATE TRIGGER trg_set_order_item_price
BEFORE INSERT ON order_items
FOR EACH ROW
EXECUTE FUNCTION set_order_item_price();

COMMIT;