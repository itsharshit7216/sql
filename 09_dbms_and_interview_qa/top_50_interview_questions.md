# 09 — Top 50 SQL & DBMS Placement Interview Questions

## Section A: SQL Fundamentals & Keys (Q1–Q12)

**1. What is the difference between DBMS and RDBMS?**
A DBMS stores data as files without enforcing tabular relationships or full relational rules (e.g., older hierarchical/network stores). An RDBMS stores data in structured tables (relations) with rows and columns, enforces integrity constraints (`PRIMARY KEY`, `FOREIGN KEY`), supports SQL, and guarantees ACID transactions (e.g., MySQL, PostgreSQL).

**2. Differentiate Super Key, Candidate Key, Primary Key, Alternate Key, and Foreign Key.**
- **Super Key**: Any set of columns that uniquely identifies a row.
- **Candidate Key**: A *minimal* super key (no redundant columns).
- **Primary Key**: The chosen candidate key (`NOT NULL` + `UNIQUE`; only one per table).
- **Alternate Key**: Candidate keys not chosen as the Primary Key.
- **Foreign Key**: Column(s) referencing a Primary/Unique key in another (or same) table to maintain referential integrity.

**3. What is the difference between `CHAR(n)` and `VARCHAR(n)`?**
`CHAR(n)` is fixed-length (padded with spaces, faster for uniform short codes like country codes `'IN'`, `'US'`). `VARCHAR(n)` is variable-length (stores actual length + 1–2 length bytes, saves storage for variable strings like names/emails).

**4. Difference between `DELETE`, `TRUNCATE`, and `DROP`?**
- `DELETE` (DML): Row-by-row deletion, supports `WHERE`, fires triggers, can be rolled back inside a transaction, does not reset `AUTO_INCREMENT`.
- `TRUNCATE` (DDL): Deallocates data pages to empty the table instantly, no `WHERE`, resets `AUTO_INCREMENT`, cannot be rolled back in MySQL.
- `DROP` (DDL): Deletes data, schema, indexes, and constraints permanently.

**5. What is the logical execution order of a SQL query?**
`FROM` / `JOIN` -> `WHERE` -> `GROUP BY` -> `HAVING` -> `SELECT` (including Window Functions) -> `DISTINCT` -> `ORDER BY` -> `LIMIT`/`OFFSET`.

**6. Why can't you use a `SELECT` alias inside `WHERE`, yet you CAN in `ORDER BY`?**
Because `WHERE` executes *before* `SELECT`, so aliases don't exist yet. `ORDER BY` executes *after* `SELECT`.

**7. What is `NULL` in SQL and how does `=` behave with `NULL`?**
`NULL` represents unknown/missing data, not zero or empty string. Comparing `NULL = NULL` returns `UNKNOWN` (falsy in `WHERE`). Always use `IS NULL` / `IS NOT NULL` (or `<=>` in MySQL).

**8. Difference between `COALESCE()` and `IFNULL()`?**
`COALESCE(a, b, c, ...)` is ANSI SQL standard and returns the first non-`NULL` argument among any number of expressions. `IFNULL(a, b)` is MySQL-specific and takes only two arguments.

**9. What is `COUNT(*)` vs `COUNT(col)` vs `COUNT(1)`?**
`COUNT(*)` and `COUNT(1)` count all rows including `NULL`s (in modern MySQL/InnoDB they have identical performance). `COUNT(col)` ignores rows where `col IS NULL`.

**10. What happens when you run `AVG(col)` on a column containing `NULL`s?**
`AVG` ignores `NULL`s in both numerator and denominator (`SUM(col) / COUNT(col)`). Wrap in `COALESCE(col, 0)` if `NULL`s should count as `0`.

**11. Difference between `WHERE` and `HAVING`?**
`WHERE` filters rows *before* grouping and cannot contain aggregate functions. `HAVING` filters groups *after* `GROUP BY` and can reference aggregates.

**12. What does `ONLY_FULL_GROUP_BY` enforce?**
Every column in `SELECT` or `ORDER BY` must either be wrapped in an aggregate function or appear in `GROUP BY` (or be functionally dependent on a `GROUP BY` key), preventing nondeterministic results.

---

## Section B: Normalization & Schema Design (Q13–Q20)

**13. What is Normalization and why do we normalize?**
Normalization organizes tables to eliminate data redundancy and prevent **Insertion, Update, and Deletion anomalies**.

**14. Explain 1NF, 2NF, 3NF, and BCNF concisely.**
- **1NF (First Normal Form)**: Atomic values only; no repeating groups or comma-separated lists in a cell.
- **2NF**: In 1NF + **no partial dependency** (every non-key attribute depends on the *entire* composite primary key, not part of it).
- **3NF**: In 2NF + **no transitive dependency** (non-key attributes must depend *only* on the primary key, not on another non-key attribute like `zip_code -> city`).
- **BCNF (Boyce-Codd Normal Form)**: Stricter 3NF — for every non-trivial functional dependency $X \to Y$, $X$ must be a **super key**.

**15. Give a real example where a table is in 3NF but NOT BCNF.**
Suppose `(student_id, subject) -> professor`, and `professor -> subject` (each professor teaches only one subject, while multiple professors teach the same subject). Here `(student_id, subject)` is the candidate key, `professor` is prime/part of another candidate key `(student_id, professor)`, so 3NF is satisfied—but `professor -> subject` violates BCNF because `professor` is not a super key.

**16. What is Denormalization and when is it justified?**
Intentionally introducing controlled redundancy (e.g., storing `orders.total_amount` or pre-aggregated counters) to reduce expensive multi-table `JOIN`s in read-heavy analytics/OLAP or high-throughput feeds.

**17. Difference between OLTP and OLAP?**
- **OLTP** (Online Transaction Processing): High-volume short reads/writes, normalized (3NF), low latency (e.g., e-commerce checkout).
- **OLAP** (Online Analytical Processing): Complex multi-year aggregations, denormalized (Star/Snowflake schema), columnar/warehouse storage (e.g., BI dashboards).

**18. Star Schema vs Snowflake Schema?**
- **Star Schema**: Central Fact table linked directly to denormalized Dimension tables (fewer joins, faster queries).
- **Snowflake Schema**: Dimension tables are normalized into sub-dimensions (less storage redundancy, more joins).

**19. What is a Surrogate Key vs a Natural Key?**
- **Natural Key**: Real-world unique attribute (e.g., email, SSN, PAN). Can change or expose PII.
- **Surrogate Key**: System-generated meaningless identifier (`AUTO_INCREMENT` ID, UUID) that never changes.

**20. Explain Referential Integrity Actions (`ON DELETE CASCADE` vs `SET NULL` vs `RESTRICT`).**
- `CASCADE`: Deleting parent automatically deletes child rows.
- `SET NULL`: Deleting parent sets child FK to `NULL`.
- `RESTRICT` / `NO ACTION`: Blocks parent deletion while matching children exist (safest default).

---

## Section C: Joins, Subqueries, CTEs & Window Functions (Q21–Q32)

**21. How do you emulate `FULL OUTER JOIN` in MySQL?**
Combine `LEFT JOIN` and `RIGHT JOIN` using `UNION` (or `LEFT JOIN UNION ALL RIGHT JOIN WHERE left.pk IS NULL` to keep duplicates accurately and avoid expensive sorting).

**22. What happens if you put a filter on the right table in `WHERE` instead of `ON` during a `LEFT JOIN`?**
Filtering the right table in `WHERE` (e.g., `WHERE o.status = 'COMPLETED'`) drops unmatched rows where `o.status IS NULL`, silently converting the `LEFT JOIN` into an `INNER JOIN`. Put right-table predicates inside `ON`.

**23. Difference between `UNION` and `UNION ALL`?**
`UNION` removes duplicates (requires sorting/hashing — slower). `UNION ALL` appends all rows as-is (faster; always prefer when duplicates are impossible or desired).

**24. `EXISTS` vs `IN` — which is better and why?**
`EXISTS` short-circuits on the first match and handles `NULL`s safely (`NOT EXISTS` works even when the subquery has `NULL`s). `NOT IN` silently returns **0 rows** if the subquery returns even one `NULL`!

**25. What is a Correlated Subquery?**
An inner query that references columns from the outer query and conceptually executes once per candidate outer row (often convertible to a `JOIN` or window function for better performance).

**26. CTE (`WITH`) vs Subquery vs Temporary Table?**
CTEs improve readability and allow recursion (`WITH RECURSIVE`), scoped to a single statement. Temporary tables persist for the session, hold materialized data, and can have custom indexes added.

**27. Difference between `ROW_NUMBER()`, `RANK()`, and `DENSE_RANK()`?**
For ties `[100, 100, 90]`:
- `ROW_NUMBER()`: `1, 2, 3`
- `RANK()`: `1, 1, 3` (leaves gap)
- `DENSE_RANK()`: `1, 1, 2` (no gap)

**28. How do you find the Nth highest salary without `LIMIT`?**
Use `DENSE_RANK() OVER (ORDER BY salary DESC) AS rnk` inside a CTE and filter `WHERE rnk = N`.

**29. Difference between `GROUP BY` and `PARTITION BY`?**
`GROUP BY` collapses rows into one output row per group. `PARTITION BY` inside `OVER(...)` computes aggregate/ranking values *per partition* while keeping every original row intact.

**30. Explain `ROWS BETWEEN` vs `RANGE BETWEEN` in Window Frames.**
`ROWS` counts physical rows relative to the current row. `RANGE` groups rows with equal `ORDER BY` values logically together. Default with `ORDER BY` is `RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW` (which causes `LAST_VALUE` to return current row unless overridden!).

**31. What are `LAG()` and `LEAD()` used for?**
`LAG(col, n, default)` reads `n` rows before the current row; `LEAD(col, n, default)` reads `n` rows ahead—essential for MoM growth, sessionization, and status transitions without self-joins.

**32. How do you solve "Consecutive Days / Gaps & Islands" in SQL?**
Deduplicate dates per user, then subtract `ROW_NUMBER()` days from `login_date`: consecutive dates map to the exact same `grp_date`, which you then `GROUP BY user_id, grp_date`.

---

## Section D: Indexing & Performance Tuning (Q33–Q41)

**33. What data structure do standard SQL indexes use and why?**
**B+Tree** (balanced multi-way search tree): supports $O(\log N)$ point lookups, fast range scans (`BETWEEN`, `>`, `<`) via linked leaf nodes, and sorted `ORDER BY` scans. Hash indexes only support exact `=` lookups.

**34. Clustered Index vs Non-Clustered (Secondary) Index in InnoDB?**
- **Clustered Index**: Leaf nodes store the actual full data rows sorted by the Primary Key (only 1 per table).
- **Non-Clustered Index**: Leaf nodes store `(indexed_columns, primary_key)`. Reading non-indexed columns requires a second lookup into the clustered index (unless covered).

**35. What is a Covering Index?**
An index that includes all columns referenced in `SELECT`, `WHERE`, and `ORDER BY` so the query executes entirely from the index (`Extra: Using index` in `EXPLAIN`) without reading table data pages.

**36. Explain the Leftmost Prefix Rule for Composite Indexes.**
An index on `(a, b, c)` accelerates queries filtering on `(a)`, `(a, b)`, or `(a, b, c)`, but cannot efficiently seek starting from `b` or `c` alone. Put equality columns before range columns.

**37. What makes a query SARGable?**
**S**earch **ARG**ument-able: keeping the indexed column bare on one side of the comparison (`order_date >= '2024-01-01'`) rather than wrapping it in functions (`YEAR(order_date) = 2024`) or leading wildcards (`LIKE '%abc'`).

**38. Why can having TOO MANY indexes hurt performance?**
Every `INSERT`, `UPDATE`, and `DELETE` must also update every index on that table, increasing write amplification, lock contention, and disk/buffer-pool memory usage.

**39. Why is `LIMIT 20 OFFSET 100000` slow, and how do you fix it?**
MySQL still reads and discards the first 100,000 rows (`O(offset + limit)`). Replace it with **Keyset (Seek) Pagination**: `WHERE id > last_seen_id ORDER BY id LIMIT 20`.

**40. Difference between a View and a Materialized View?**
A regular View is a saved query computed dynamically at read time (no extra storage). A Materialized View physically caches query results on disk for fast reads and requires periodic refresh (`REFRESH MATERIALIZED VIEW` in PostgreSQL; emulated via summary tables/triggers in MySQL).

**41. What is `EXPLAIN` vs `EXPLAIN ANALYZE`?**
`EXPLAIN` displays the optimizer's *estimated* plan (access `type`, chosen `key`, estimated `rows`). `EXPLAIN ANALYZE` actually *runs* the query and reports real execution timings and row counts per operator.

---

## Section E: Transactions, Concurrency, Scaling & Objects (Q42–Q50)

**42. What are the ACID properties?**
- **Atomicity**: All operations succeed or all roll back (`UNDO` log).
- **Consistency**: Database moves from one valid constraint-preserving state to another.
- **Isolation**: Concurrent transactions do not observe inconsistent intermediate states.
- **Durability**: Committed writes survive power loss/crash (`REDO` log).

**43. Explain Dirty Read, Non-Repeatable Read, and Phantom Read.**
- **Dirty Read**: Reading uncommitted data from another transaction that later rolls back.
- **Non-Repeatable Read**: Reading the same row twice in one transaction and seeing modified values committed by another transaction in between.
- **Phantom Read**: Re-running a range `WHERE` query and seeing newly inserted/deleted rows committed by another transaction.

**44. What is the default isolation level in MySQL InnoDB vs PostgreSQL?**
MySQL InnoDB defaults to **`REPEATABLE READ`** (using MVCC + Next-Key/Gap Locks to prevent even phantom reads for locking reads). PostgreSQL defaults to **`READ COMMITTED`**.

**45. What is MVCC (Multi-Version Concurrency Control)?**
Allows readers to read a consistent snapshot of rows without blocking writers, and writers to modify rows without blocking readers, by maintaining historical row versions via undo logs/transaction IDs.

**46. What is a Deadlock and how do databases handle it?**
Two transactions hold locks each other needs (Txn A locks Row 1 waiting for Row 2; Txn B locks Row 2 waiting for Row 1). InnoDB detects the wait-graph cycle automatically and rolls back the smaller transaction. Prevent deadlocks by locking rows in a consistent order.

**47. Pessimistic Locking vs Optimistic Locking?**
- **Pessimistic**: `SELECT ... FOR UPDATE` locks rows upfront—good when contention is high.
- **Optimistic**: Checks a `version` or `updated_at` column during `UPDATE ... WHERE version = @v`—good when conflicts are rare.

**48. Difference between Stored Procedure and Function?**
Functions must return 1 scalar value, can run inside `SELECT`, and cannot perform DML or transactions in MySQL. Procedures can return multiple result sets/`OUT` params, run `INSERT`/`UPDATE`/`COMMIT`, and are invoked via `CALL`.

**49. What is a Trigger and when should you avoid it?**
A Trigger automatically fires `BEFORE`/`AFTER` an `INSERT`, `UPDATE`, or `DELETE` (useful for audit logging). Avoid heavy business logic in triggers because hidden side effects complicate debugging and add latency to writes.

**50. Horizontal Partitioning vs Sharding?**
- **Partitioning**: Splitting one large table into smaller physical segments (e.g., by year/month) **within the same database server**.
- **Sharding**: Splitting data horizontally **across multiple independent database servers** (shared-nothing architecture) to scale writes and storage beyond one machine.
