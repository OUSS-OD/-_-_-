BEGIN;

WITH new_order AS (
    INSERT INTO orders (customer_id)
    VALUES (1)
    RETURNING order_id
)
INSERT INTO order_items (order_id, book_id, quantity)
SELECT order_id, 1, 2
FROM new_order
RETURNING order_id, book_id, quantity, unit_price;