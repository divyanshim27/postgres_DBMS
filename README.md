# SQL & PostgreSQL Engineering Portfolio: Query Patterns, Internals & Schema Design

A structured, hands-on repository of self-contained SQL scripts covering high-frequency relational querying, edge-case traps, and PostgreSQL performance tuning. Every script includes its own schema setup (`CREATE TABLE`) and synthetic seed data (`INSERT INTO`) so each module can be executed independently from scratch.

---

## Curriculum & Repository Structure

### Tier 1: High-Frequency SQL & Interview Staples

| Module / File | Key Concepts & Edge Cases Covered |
| :--- | :--- |
| **`join.sql`**<br>*(Joins)* | `INNER JOIN` vs. `LEFT JOIN` vs. `FULL OUTER JOIN`, preserving `NULL` join keys, employee-to-manager self-joins, and diagnosing one-to-many row multiplication |
| **`aggregations.sql`**<br>*(Aggregations & Grouping)* | `GROUP BY` with `COUNT`, `SUM`, `AVG`, `COUNT(*)` vs. `COUNT(col)`, `AVG(COALESCE(...))`, `WHERE` vs. `HAVING`, conditional `FILTER` clauses, and integer division traps |
| **`sorting_and_sets.sql`**<br>*(Sorting, Distinct & Set Ops)* | `ORDER BY` with `NULLS FIRST` / `NULLS LAST`, deduplicating latest records (`DISTINCT ON` / `ROW_NUMBER()`), `LIMIT`/`OFFSET` pagination, `UNION ALL` vs. `UNION`, and `EXCEPT` |
| **`subqueries_and_ctes.sql`**<br>*(Subqueries & CTEs)* | Scalar & correlated subqueries, avoiding the `NOT IN` + `NULL` trap with `NOT EXISTS`, multi-step `WITH` CTEs, and `WITH RECURSIVE` org-chart hierarchies |

---

### Tier 2: PostgreSQL Internals, Performance & Transactions

| Module / File | Key Concepts & Edge Cases Covered |
| :--- | :--- |
| **`postgres_indexing_and_vacuum.sql`**<br>*(Indexes & Query Tuning)* | MVCC tuple lifecycle & dead tuple cleanup (`VACUUM ANALYZE`), B-Tree vs. `GIN` indexes on `JSONB` (`@>`), SARGable range predicates vs. `DATE()` wrappers, and `EXPLAIN (ANALYZE, BUFFERS)` (`Seq Scan` vs. `Index Scan`) |
| **`views_and_materialized_views.sql`**<br>*(Views & Materialized Views)* | Standard `CREATE VIEW` vs. `CREATE MATERIALIZED VIEW`, `REFRESH MATERIALIZED VIEW`, and trade-offs between data freshness and query latency |
| **`transactions_and_concurrency.sql`**<br>*(Transactions & Concurrency)* | `BEGIN`, `COMMIT`, `ROLLBACK`, `SAVEPOINT` atomicity, isolation levels (`READ COMMITTED`, `REPEATABLE READ`, `SERIALIZABLE`), phantom/non-repeatable reads, and row locking |

---

### Tier 3: Schema Design, Constraints & Problem Solving

| Module / File | Key Concepts & Edge Cases Covered |
| :--- | :--- |
| **`schema_design_and_constraints.sql`**<br>*(Types, Constraints & Upserts)* | PostgreSQL data types (`GENERATED ALWAYS AS IDENTITY`, `UUID`, `JSONB`, arrays, `TIMESTAMPTZ`/`INTERVAL`), `PRIMARY KEY`, `FOREIGN KEY` (`ON DELETE` rules), `CHECK`, `UNIQUE`, junction tables, and `ON CONFLICT` upserts |
| **`complex_business_queries.sql`**<br>*(End-to-End Problem Solving)* | Translating multi-part business questions into modular step-by-step SQL combining CTEs, joins, conditional aggregations, and window functions |

---

## How to Run Locally

1. **Client & Engine Setup:** Open the scripts in [DBeaver](https://dbeaver.io) (or `psql`).
   * **Tier 1 Scripts (`join.sql`, `aggregations.sql`, `sorting_and_sets.sql`, `subqueries_and_ctes.sql`):** Compatible with standard SQL / SQLite and PostgreSQL. Execute all statements together via `Alt+X` (or `Ctrl+Alt+Shift+X` in DBeaver for separate result tabs).
   * **Tier 2+ PostgreSQL Scripts (`postgres_indexing_and_vacuum.sql`):** Requires **PostgreSQL 15+**. Execute sequentially (`Alt+X` with Auto-Commit enabled, or `Ctrl+Enter` statement-by-statement) so `VACUUM ANALYZE` runs outside a multi-statement transaction block.
