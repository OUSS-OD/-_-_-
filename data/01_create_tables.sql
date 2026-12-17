BEGIN;

CREATE TABLE categories (
    category_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE publishers (
    publisher_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(150) NOT NULL UNIQUE
);

CREATE TABLE authors (
    author_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL
);

CREATE TABLE books (
    book_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    isbn VARCHAR(13) NOT NULL UNIQUE
        CHECK (isbn ~ '^[0-9]{13}$'),
    category_id INTEGER NOT NULL
        REFERENCES categories(category_id),
    publisher_id INTEGER NOT NULL
        REFERENCES publishers(publisher_id),
    publication_year INTEGER NOT NULL
        CHECK (publication_year BETWEEN 1450 AND 2100),
    price NUMERIC(10,2) NOT NULL CHECK (price > 0),
    stock_quantity INTEGER NOT NULL DEFAULT 0
        CHECK (stock_quantity >= 0)
);

CREATE TABLE customers (
    customer_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    phone VARCHAR(30)
);

CREATE TABLE orders (
    order_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id INTEGER NOT NULL
        REFERENCES customers(customer_id),
    order_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) NOT NULL DEFAULT 'pending'
        CHECK (status IN (
            'pending', 'paid', 'shipped',
            'completed', 'cancelled'
        ))
);

CREATE TABLE order_items (
    order_id INTEGER
        REFERENCES orders(order_id) ON DELETE CASCADE,
    book_id INTEGER
        REFERENCES books(book_id),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10,2) NOT NULL CHECK (unit_price > 0),
    PRIMARY KEY (order_id, book_id)
);

CREATE TABLE book_authors (
    book_id INTEGER
        REFERENCES books(book_id) ON DELETE CASCADE,
    author_id INTEGER
        REFERENCES authors(author_id),
    PRIMARY KEY (book_id, author_id)
);

COMMIT;