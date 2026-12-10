DROP TABLE IF EXISTS online_orders;
DROP TABLE IF EXISTS store_orders;

CREATE TABLE online_orders (
    order_id INT PRIMARY KEY,
    customer_email TEXT NOT NULL,
    category TEXT NOT NULL,
    order_date DATE NOT NULL,
    amount NUMERIC(10, 2)
);

CREATE TABLE store_orders (
    order_id INT PRIMARY KEY,
    customer_email TEXT NOT NULL,
    category TEXT NOT NULL,
    order_date DATE NOT NULL,
    amount NUMERIC(10, 2)
);

INSERT INTO online_orders (order_id, customer_email, category, order_date, amount) VALUES
    (1, 'alice@example.com', 'Books',    '2026-03-01', 45.00),
    (2, 'alice@example.com', 'Books',    '2026-03-10', 60.00),
    (3, 'bob@example.com',   'Gear',     '2026-03-05', NULL),
    (4, 'carol@example.com', 'Gear',     '2026-03-08', 120.00),
    (5, 'carol@example.com', 'Gear',     '2026-03-02', 90.00);

INSERT INTO store_orders (order_id, customer_email, category, order_date, amount) VALUES
    (101, 'alice@example.com', 'Books',   '2026-03-10', 60.00),
    (102, 'dave@example.com',  'Audio',   '2026-03-07', 200.00),
    (103, 'eve@example.com',   'Books',   '2026-03-09', 35.00);

SELECT order_id, customer_email, amount
FROM online_orders
ORDER BY amount DESC NULLS LAST, order_id ASC;

WITH ranked_orders AS (
    SELECT
        customer_email,
        order_id,
        category,
        order_date,
        amount,
        ROW_NUMBER() OVER (
            PARTITION BY customer_email
            ORDER BY order_date DESC, order_id DESC
        ) AS rn
    FROM online_orders
)
SELECT
    customer_email,
    order_id,
    category,
    order_date,
    amount
FROM ranked_orders
WHERE rn = 1
ORDER BY customer_email;

SELECT order_id, customer_email, order_date
FROM online_orders
ORDER BY order_date DESC, order_id DESC
LIMIT 2 OFFSET 2;

SELECT customer_email, category FROM online_orders
UNION ALL
SELECT customer_email, category FROM store_orders
ORDER BY customer_email, category;

SELECT customer_email, category FROM online_orders
EXCEPT
SELECT customer_email, category FROM store_orders;
