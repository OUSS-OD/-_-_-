BEGIN;

INSERT INTO categories (name) VALUES
('Художественная литература'),
('Фантастика'),
('Детективы'),
('Наука'),
('История'),
('Психология');

INSERT INTO publishers (name) VALUES
('Эксмо'),
('АСТ'),
('Питер'),
('Альпина'),
('Азбука');

INSERT INTO authors (full_name) VALUES
('Александр Иванов'),
('Елена Смирнова'),
('Дмитрий Петров'),
('Анна Кузнецова'),
('Максим Волков'),
('Ольга Соколова'),
('Сергей Морозов'),
('Мария Попова'),
('Андрей Лебедев'),
('Наталья Орлова');

INSERT INTO books (
    title, isbn, category_id, publisher_id,
    publication_year, price, stock_quantity
)
SELECT
    (ARRAY[
        'Тайны города',
        'Далёкие миры',
        'Последняя загадка',
        'Мир науки',
        'История цивилизаций',
        'Психология общения',
        'Новые горизонты',
        'Секреты прошлого',
        'Путь к знаниям',
        'Искусство жизни'
    ])[1 + (i - 1) % 10]
    || '. Издание ' || (1 + (i - 1) / 10),
    (9780000000000::BIGINT + i)::VARCHAR,
    1 + (i - 1) % 6,
    1 + (i - 1) % 5,
    2010 + i % 16,
    300 + i * 12.50,
    10 + (i * 7) % 41
FROM generate_series(1, 60) AS g(i);

INSERT INTO customers (full_name, email, phone)
SELECT
    (ARRAY[
        'Александр', 'Дмитрий', 'Иван',
        'Максим', 'Сергей', 'Андрей',
        'Алексей', 'Николай', 'Владимир',
        'Михаил'
    ])[1 + (i - 1) % 10]
    || ' ' ||
    (ARRAY[
        'Иванов', 'Петров', 'Смирнов',
        'Волков', 'Соколов', 'Морозов'
    ])[1 + (i - 1) / 10],
    'customer' || i || '@example.com',
    NULL
FROM generate_series(1, 60) AS g(i);

INSERT INTO orders (customer_id, order_date, status)
SELECT
    1 + (i - 1) % 50,
    TIMESTAMP '2026-10-01 10:00:00'
        + (i - 1) * INTERVAL '1 day',
    (ARRAY[
        'pending', 'paid', 'shipped',
        'completed', 'cancelled'
    ])[1 + (i - 1) % 5]
FROM generate_series(1, 60) AS g(i);

INSERT INTO order_items (
    order_id, book_id, quantity, unit_price
)
SELECT
    o.order_id,
    b.book_id,
    1 + o.order_id % 3,
    b.price
FROM orders o
JOIN books b ON b.book_id = o.order_id;

INSERT INTO order_items (
    order_id, book_id, quantity, unit_price
)
SELECT
    o.order_id,
    b.book_id,
    1 + o.order_id % 2,
    b.price
FROM orders o
JOIN books b
    ON b.book_id = 1 + (o.order_id + 9) % 60;

INSERT INTO book_authors (book_id, author_id)
SELECT
    book_id,
    1 + (book_id - 1) % 10
FROM books;

INSERT INTO book_authors (book_id, author_id)
SELECT
    book_id,
    1 + book_id % 10
FROM books
WHERE book_id % 5 = 0;

COMMIT;