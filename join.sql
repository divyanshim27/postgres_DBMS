SELECT o.order_id, o.order_total, e.emp_name
FROM orders o
LEFT JOIN employees e
    ON o.emp_id = e.emp_id
ORDER BY o.order_id;

SELECT e.emp_id, e.emp_name, o.order_id, o.order_total
FROM employees e
FULL OUTER JOIN orders o
    ON e.emp_id = o.emp_id
ORDER BY e.emp_id NULLS LAST, o.order_id NULLS LAST;

SELECT e.emp_name AS employee,
       m.emp_name AS manager
FROM employees e
LEFT JOIN employees m
    ON e.manager_id = m.emp_id
ORDER BY e.emp_id;

SELECT o.order_id, o.order_total, oi.item_id, oi.line_amount
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
ORDER BY o.order_id, oi.item_id;
