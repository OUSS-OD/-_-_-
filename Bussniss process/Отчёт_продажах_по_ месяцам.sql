SELECT
    TO_CHAR(order_date, 'YYYY-MM') AS month,
    COUNT(*) AS order_count,
    SUM(total_amount) AS revenue
FROM v_order_summary
WHERE status IN ('paid', 'shipped', 'completed')
GROUP BY TO_CHAR(order_date, 'YYYY-MM')
ORDER BY month;