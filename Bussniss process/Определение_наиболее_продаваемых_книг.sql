SELECT
    b.title,
    SUM(oi.quantity) AS copies_sold,
    SUM(oi.quantity * oi.unit_price) AS revenue
FROM order_items oi
JOIN books b ON oi.book_id = b.book_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.status IN ('paid', 'shipped', 'completed')
GROUP BY b.book_id, b.title
ORDER BY copies_sold DESC, b.book_id
LIMIT 5;