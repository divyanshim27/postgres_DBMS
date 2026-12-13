# PostgreSQL & SQL Interview Revision Guide (Sections 1–28 + Views)

> Prepared for a developer with strong Oracle SQL experience preparing for PostgreSQL interviews, including DBeaver-ready examples, core definitions, and quick-reference notes.

---

## 1. Your Quick Notes & Clarifications (Cardinality, Chen Notation, Functions & Section 28)

### Cardinality & Chen Notation
* **Cardinality:** Describes the relationship count/multiplicity between two entities—such as **one-to-one (1:1)**, **one-to-many (1:N)**, or **many-to-many (M:N)**—and how many instances of one entity can associate with another.
* **Chen Notation:** A classic Entity-Relationship (ER) diagramming notation where:
  * **Rectangles** represent **Entity Sets** (e.g., `products`, `departments`, `users`).
  * **Diamonds** represent **Relationships** connecting entities.
  * **Ovals/Ellipses** represent **Attributes** (with underlined attributes indicating primary/identifying attributes).
  * Cardinality constraints (`1`, `N`, `M`) and participation constraints (total vs. partial) sit on the connecting lines/relationships.

### `DISTINCT`, `COUNT(DISTINCT ...)`, and `GROUP BY`
* **`DISTINCT` Syntax Note:** Use `SELECT DISTINCT department FROM products;` (not `SELECT DISTINCT FROM department FROM products;`).
* **`COUNT(DISTINCT ...)` Note:** In standard SQL/PostgreSQL, `COUNT(DISTINCT col)` counts distinct non-null values for that expression/column (or tuple expression like `COUNT(DISTINCT (a, b))` in PostgreSQL).
* **`GROUP BY` vs. `DISTINCT`:** `GROUP BY` can replace `DISTINCT` when deduplicating rows, **but `DISTINCT` cannot replace `GROUP BY`** when you need per-group aggregations (`SUM`, `COUNT`, `AVG`, `MIN`, `MAX`) or `HAVING` filters.

### `GREATEST`, `LEAST`, and `CASE`
* **`GREATEST` & `LEAST`:** Return the largest or smallest value from a list of expressions on each row (handy for caps/floors and price/discount calculations):
  ```sql
  SELECT
      name,
      price,
      LEAST(price * 0.5, 400) AS capped_half_price,
      GREATEST(price * 4, 500) AS floored_quad_price
  FROM products;
  ```
  *(Note: In PostgreSQL, if any argument passed to `GREATEST` or `LEAST` is `NULL`, the result is `NULL` unless handled with `COALESCE`.)*
* **`CASE` Expressions:** Use `CASE WHEN ... THEN ... ELSE ... END` to evaluate conditions, compare values, and customize/bucketize output columns on the fly.

### Section 28: Merging Tables & Referential Integrity
* **Merging Rows into a New/Target Table (`INSERT INTO ... SELECT ...`):** You can create a destination table and populate it from existing source tables using `INSERT INTO target_table (cols...) SELECT cols... FROM source_table;`.
* **Referential Integrity & Why Views Fit In:** When splitting or merging tables across normalized structures, **foreign keys** and **referential integrity** ensure child records don't point to missing parent records. A **standard `VIEW`** can then present a unified or backward-compatible combined projection across related/merged tables without duplicating data or breaking referential integrity.

---

## 2. PostgreSQL vs. Oracle Quick-Switch Table

| Concept | Oracle | PostgreSQL | Interview Gotcha |
| :--- | :--- | :--- | :--- |
| **Auto-increment PK** | `GENERATED ALWAYS AS IDENTITY` / `SEQUENCE` | `INT GENERATED ALWAYS AS IDENTITY` (prefer over `SERIAL`) | `SERIAL` creates an implicit sequence with looser permissions; `IDENTITY` is SQL-standard. |
| **Upsert** | `MERGE INTO ... USING ...` | `INSERT ... ON CONFLICT (col) DO UPDATE SET col = EXCLUDED.col` | `ON CONFLICT` requires a `UNIQUE` index/constraint on the conflict target. |
| **Set Difference** | `MINUS` | `EXCEPT` (and `EXCEPT ALL`) | `MINUS` throws a syntax error in Postgres. |
| **Row Limiting** | `FETCH FIRST n ROWS ONLY` / `ROWNUM` | `LIMIT n OFFSET m` (also supports `FETCH FIRST`) | Always pair `LIMIT`/`OFFSET` with a deterministic `ORDER BY`. |
| **Null Sorting (`ORDER BY`)** | `NULL`s sort **last** on `ASC`, **first** on `DESC` | Same (`NULL`s behave as largest value) | Always write `NULLS FIRST` or `NULLS LAST` explicitly. |
| **Integer Division** | `5 / 2 = 2.5` | `5 / 2 = 2` (truncates!) | Cast at least one side: `COUNT(a)::NUMERIC / COUNT(*)`. |
| **Recursive CTE** | `WITH cte (cols) AS (...)` | `WITH RECURSIVE cte AS (...)` | Postgres requires the `RECURSIVE` keyword. |
| **String Concatenation** | `'a' \|\| NULL` -> `'a'` | `'a' \|\| NULL` -> `NULL`! | Use `CONCAT('a', NULL)` or `COALESCE` in Postgres so `NULL` doesn't wipe out the string. |
| **Empty String vs. NULL** | `''` is treated as `NULL` | `''` (empty string) $\neq$ `NULL` | `WHERE col IS NULL` will **not** catch `''` in Postgres. |
| **Case Sensitivity** | Unquoted identifiers fold to `UPPERCASE` | Unquoted identifiers fold to `lowercase` | Avoid double-quoted mixed-case column/table names. |

---

## 3. Core Topic Definitions (Sections 1–28)

### Tier 1: Core Querying & Logic
* **Joins (`INNER`, `LEFT`, `FULL OUTER`, Self-Join):** Ways to combine rows from two or more tables based on matching column conditions; `INNER` keeps only matches, `LEFT` keeps all left rows plus matches, `FULL OUTER` keeps all rows from both sides, and a self-join joins a table to itself.
* **Aggregations (`GROUP BY` & `HAVING`):** `GROUP BY` groups rows sharing column values so aggregate functions (`COUNT`, `SUM`, `AVG`, `MIN`, `MAX`) calculate per group; `HAVING` filters those grouped results after aggregation (unlike `WHERE`, which filters rows before grouping).
* **Sorting, `DISTINCT` & `DISTINCT ON`:** `ORDER BY` sorts query output; `DISTINCT` removes duplicate rows across selected columns; `DISTINCT ON (col)` (PostgreSQL) keeps one row per unique key based on `ORDER BY`.
* **Set Operators (`UNION`, `UNION ALL`, `INTERSECT`, `EXCEPT`):** Combine result sets of two compatible queries—`UNION ALL` stacks all rows (fastest), `UNION` stacks and deduplicates, `INTERSECT` returns common rows, and `EXCEPT` returns rows from the first query not in the second.
* **Subqueries & CTEs (`WITH` / `WITH RECURSIVE`):** A subquery is a query nested inside another query; a CTE (`WITH`) names a temporary result block to make multi-step queries readable; a recursive CTE (`WITH RECURSIVE`) repeatedly references itself to walk hierarchies or sequences until no new rows are produced.

### Tier 2: Internals, Indexing, Tuning & Transactions
* **MVCC (Multi-Version Concurrency Control):** A concurrency model where PostgreSQL keeps multiple versions of a row ("tuples") so readers don't block writers and writers don't block readers.
  * **Key MVCC Terms:** `Tuple` (row version in the `Heap`), `XID` (transaction ID), `xmin` (inserting XID), `xmax` (deleting/updating XID), `Snapshot` (visible transaction state), `Dead Tuple` (obsolete tuple no longer needed by any active transaction), `VACUUM` (reclaims dead-tuple space and updates the `Visibility Map`), `ANALYZE` (refreshes planner statistics), and `HOT` updates (page-local updates avoiding index churn when indexed columns don't change).
* **Indexes (`B-Tree`, `GIN`, `GiST`, `Hash`):** Auxiliary lookup structures that speed up data retrieval—`B-Tree` is the default for sorted comparisons (`=`, `<`, `>`, `BETWEEN`, `ORDER BY`), `GIN` handles multi-valued items like `JSONB` and arrays, `GiST` handles ranges and spatial data, and `Hash` handles equality only.
* **Basic Query Tuning & `EXPLAIN ANALYZE`:** Improving query speed and resource efficiency by inspecting real execution plans (`EXPLAIN ANALYZE`), using selective SARGable filters and helpful indexes, avoiding unnecessary row multiplication or extra work, and keeping statistics fresh.
* **Transactions & Savepoints:** A transaction (`BEGIN` ... `COMMIT` / `ROLLBACK`) groups statements into an all-or-nothing unit of work; a `SAVEPOINT` creates a checkpoint inside a transaction so you can roll back a failed part without discarding earlier work.
* **Isolation Levels & Locking:** Isolation levels (`READ COMMITTED`, `REPEATABLE READ`, `SERIALIZABLE`) control how visible concurrent changes are to a transaction; row/table locks (such as `SELECT ... FOR UPDATE`) coordinate concurrent modifications safely.

### Tier 3: Data Types, Keys, Constraints & Normalization
* **PostgreSQL Data Types & Constraints:** Data types define what kind of value a column stores (such as `IDENTITY`, `UUID`, `JSONB`, arrays, `TIMESTAMPTZ`, and `NUMERIC`); constraints (`PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `CHECK`, `NOT NULL`) enforce data validity rules inside the database.
* **Keys:** `Candidate Key` (minimal unique identifier), `Primary Key` (chosen main unique + non-null identifier), `Alternate Key` (unselected candidate key), `Foreign Key` (references another/same table's key for referential integrity), `Composite Key` (multi-column key), `Surrogate Key` (system-generated key), `Natural Key` (domain attribute key), and `Superkey` (any superset of a candidate key).
* **Upsert (`INSERT ... ON CONFLICT`):** Inserts a row if no conflict occurs on a unique/primary key, or updates/ignores it (`DO UPDATE` / `DO NOTHING`) when a conflict happens.
* **1NF:** Columns hold atomic values with no repeating groups or comma-separated lists, and rows can be uniquely identified.
* **2NF:** Meets 1NF and every non-key column depends on the entire composite primary key rather than only part of it (no partial dependencies).
* **3NF:** Meets 2NF and non-key columns depend directly on the primary key rather than on another non-key column (no transitive dependencies).
* **BCNF:** Meets 3NF and every determinant (`X` in `X -> Y`) is a superkey, eliminating remaining redundancy when candidate keys overlap.

---

## 4. Views & Materialized Views (Placed Right After Sections 1–28)

### Standard View (`CREATE VIEW`)
* **What it is:** A saved `SELECT` query stored as a virtual table object; it does **not** store a separate copy of the data on disk.
* **How it behaves:** Every time you query a standard view, PostgreSQL rewrites/executes the underlying query against the current base tables.
* **Best for:** Live/real-time data, simplifying complex joins or table merges while preserving referential integrity on base tables, and restricting column exposure.

### Materialized View (`CREATE MATERIALIZED VIEW`)
* **What it is:** A query whose result set is **persisted on disk** as a cached snapshot.
* **How it behaves:** Reads are fast because data is already materialized, but results can go stale until refreshed:
  ```sql
  REFRESH MATERIALIZED VIEW my_mat_view;
  REFRESH MATERIALIZED VIEW CONCURRENTLY my_mat_view; -- Requires a UNIQUE index; avoids blocking reads
  Where to inspect them: You check the built-in system view pg_stat_activity along with pg_blocking_pids(pid) to see who is running, who is waiting, and which session (pid) is blocking them
  ```
* **Best for:** Expensive aggregations, analytical queries, or dashboards where fast reads matter more than instant real-time updates.

---

HAVING COUNT(*) FILTER (WHERE o.status = 'completed') = 0;
fopr getting out of dead or forever working query - **SELECT pg_terminate_backend(12345);**

1. Always needed (Schema): Give USAGE on the schema so the user can actually open the door and reach the table.
2. Always needed (Table): Give SELECT, INSERT, UPDATE, DELETE on the table for the specific actions you want them to perform.
3. Only when needed (Sequence): Give USAGE, SELECT on sequences only if the user is doing INSERT on a table that auto-generates IDs (like SERIAL or IDENTITY).
	• Bonus detail: If a user is read-only (only has SELECT on the table), you don't even need to give them sequence permissions—just schema USAGE + table SELECT.
