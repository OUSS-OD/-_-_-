SELECT title, authors, category, price, stock_quantity
FROM v_book_catalog
WHERE category = 'Фантастика'
  AND stock_quantity > 0
ORDER BY price
LIMIT 5;