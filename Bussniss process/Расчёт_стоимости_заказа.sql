SELECT
    order_id,
    customer,
    total_quantity,
    get_order_total(order_id) AS total_amount
FROM v_order_summary
WHERE order_id = 1;