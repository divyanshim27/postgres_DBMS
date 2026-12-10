DROP TABLE IF EXISTS sales;

CREATE TABLE sales (
    sale_id INT PRIMARY KEY,
    rep_name TEXT NOT NULL,
    region TEXT NOT NULL,
    deal_amount NUMERIC(10, 2),
    commission NUMERIC(10, 2),
    status TEXT NOT NULL
);

INSERT INTO sales (sale_id, rep_name, region, deal_amount, commission, status) VALUES
    (1, 'Aarav', 'South', 1000.00, 100.00, 'won'),
    (2, 'Aarav', 'South', 2000.00, NULL,   'won'),
    (3, 'Aarav', 'South', NULL,    NULL,   'lost'),
    (4, 'Meera', 'North', 1500.00, 150.00, 'won'),
    (5, 'Meera', 'North', 500.00,  50.00,  'pending'),
    (6, 'Rohan', 'South', 800.00,  80.00,  'lost'),
    (7, 'Priya', 'West',  NULL,    NULL,   'pending');

SELECT
    rep_name,
    COUNT(*) AS total_rows,
    COUNT(deal_amount) AS non_null_deals,
    AVG(commission) AS avg_non_null_comm,
    ROUND(AVG(COALESCE(commission, 0)), 2) AS avg_all_deals_comm
FROM sales
GROUP BY rep_name
ORDER BY rep_name;

SELECT
    rep_name,
    COUNT(*) AS won_count,
    SUM(deal_amount) AS total_won_revenue
FROM sales
WHERE status = 'won'
GROUP BY rep_name
HAVING COUNT(*) > 1;

SELECT
    region,
    COUNT(*) AS total_deals,
    COUNT(*) FILTER (WHERE status = 'won') AS won_deals,
    COUNT(*) FILTER (WHERE status = 'won') / COUNT(*) AS wrong_win_rate,
    ROUND(COUNT(*) FILTER (WHERE status = 'won') * 1.0 / COUNT(*), 2) AS true_win_rate
FROM sales
GROUP BY region
ORDER BY region;
