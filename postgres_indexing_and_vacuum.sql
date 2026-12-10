DROP TABLE IF EXISTS customer_events;

CREATE TABLE customer_events (
    event_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id INT NOT NULL,
    event_type TEXT NOT NULL,
    payload JSONB NOT NULL,
    created_at TIMESTAMPTZ NOT NULL
);

INSERT INTO customer_events (customer_id, event_type, payload, created_at)
SELECT
    (g % 500) + 1 AS customer_id,
    CASE
        WHEN g % 20 = 0 THEN 'refund_requested'
        WHEN g % 5 = 0  THEN 'checkout_started'
        ELSE 'page_view'
    END AS event_type,
    jsonb_build_object(
        'plan', CASE WHEN g % 3 = 0 THEN 'pro' ELSE 'free' END,
        'amount', (g % 250) + 10
    ) AS payload,
    TIMESTAMPTZ '2026-01-01 00:00:00+00' + ((g % 180) || ' days')::INTERVAL
FROM generate_series(1, 20000) AS g;

ANALYZE customer_events;

EXPLAIN (ANALYZE, BUFFERS)
SELECT event_id, created_at
FROM customer_events
WHERE customer_id = 42
ORDER BY created_at DESC;

CREATE INDEX idx_events_customer_created ON customer_events (customer_id, created_at DESC);
ANALYZE customer_events;

EXPLAIN (ANALYZE, BUFFERS)
SELECT event_id, created_at
FROM customer_events
WHERE customer_id = 42
ORDER BY created_at DESC;

EXPLAIN ANALYZE
SELECT COUNT(*)
FROM customer_events
WHERE DATE(created_at) = DATE '2026-03-15';

EXPLAIN ANALYZE
SELECT COUNT(*)
FROM customer_events
WHERE created_at >= TIMESTAMPTZ '2026-03-15 00:00:00+00'
  AND created_at <  TIMESTAMPTZ '2026-03-16 00:00:00+00';

CREATE INDEX idx_events_payload_gin ON customer_events USING GIN (payload);

EXPLAIN ANALYZE
SELECT event_id, payload
FROM customer_events
WHERE payload @> '{"plan": "pro"}'::JSONB;

SELECT relname, n_live_tup, n_dead_tup
FROM pg_stat_user_tables
WHERE relname = 'customer_events';

UPDATE customer_events
SET event_type = 'page_view_checked'
WHERE event_type = 'page_view';

SELECT relname, n_live_tup, n_dead_tup
FROM pg_stat_user_tables
WHERE relname = 'customer_events';

VACUUM ANALYZE customer_events;

SELECT relname, n_live_tup, n_dead_tup
FROM pg_stat_user_tables
WHERE relname = 'customer_events';
