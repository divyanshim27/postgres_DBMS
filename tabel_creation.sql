DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS employees;

CREATE TABLE employees (
    emp_id INT PRIMARY KEY,
    emp_name TEXT NOT NULL,
    manager_id INT REFERENCES employees(emp_id),
    salary NUMERIC(10, 2) NOT NULL
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    emp_id INT REFERENCES employees(emp_id),
    order_total NUMERIC(10, 2) NOT NULL
);

CREATE TABLE order_items (
    item_id INT PRIMARY KEY,
    order_id INT REFERENCES orders(order_id),
    line_amount NUMERIC(10, 2) NOT NULL
);

INSERT INTO employees (emp_id, emp_name, manager_id, salary) VALUES
    (1, 'Aarav', NULL, 120000),
    (2, 'Meera', 1, 95000),
    (3, 'Rohan', 1, 88000),
    (4, 'Priya', 2, 72000),
    (5, 'Kabir', NULL, 65000); -- no manager

INSERT INTO orders (order_id, emp_id, order_total) VALUES
    (101, 2, 500.00),
    (102, 2, 300.00),
    (103, 4, 200.00),
    (104, NULL, 150.00); -- unassigned order

INSERT INTO order_items (item_id, order_id, line_amount) VALUES
    (1, 101, 200.00),
    (2, 101, 300.00),
    (3, 102, 300.00);
SELECT * FROM employees;
