# 07 — Query Performance & SQL Optimization

## 1. Reading `EXPLAIN` Output (Key Columns)

| Column | Good Values | Warning Signs |
|---|---|---|
| `type` (access path) | `const`, `eq_ref`, `ref`, `range` | `index` (full index scan), **`ALL` (full table scan!)** |
| `key` | Name of chosen index | `NULL` (no index used) |
| `rows` | Small estimate | Large fraction of total table rows |
| `Extra` | `Using index` (covering), `Using where` | `Using filesort`, `Using temporary` |

> In MySQL 8.0.18+, run `EXPLAIN ANALYZE <query>` to see **actual** execution time and row counts, not just optimizer estimates!

---

## 2. SARGable Queries (Search ARGument-able)

Wrapping an indexed column in a function or arithmetic prevents the B+Tree index from being used!

| Anti-Pattern (Non-SARGable — Full Scan) | Optimized (SARGable — Index Range Scan) |
|---|---|
| `WHERE YEAR(order_date) = 2024` | `WHERE order_date >= '2024-01-01' AND order_date < '2025-01-01'` |
| `WHERE salary * 1.1 > 150000` | `WHERE salary > 150000 / 1.1` |
| `WHERE LOWER(email) = 'a@b.com'` | Store normalized lowercase / use functional index `(LOWER(email))` |
| `WHERE customer_name LIKE '%Sen'` | Leading `%` cannot use B-Tree; use `LIKE 'Riya%'` or `FULLTEXT` index |
| `WHERE phone = 9876543210` (when `phone` is `VARCHAR`) | `WHERE phone = '9876543210'` (avoid implicit type conversion!) |

---

## 3. Composite Index: Leftmost Prefix Rule

Given `CREATE INDEX idx_ord ON orders (customer_id, status, order_date)`:
- Uses index: `(customer_id)`, `(customer_id, status)`, `(customer_id, status, order_date)`
- Partial/Range stop: `customer_id = 1001 AND order_date > '2024-03-01'` uses `customer_id` only (skips `order_date` because `status` is missing!).
- Does **NOT** use index efficiently: `WHERE status = 'COMPLETED'` alone or `WHERE order_date = '2024-03-01'` alone.

**Column Ordering Rule:** Put **Equality (`=`)** columns first, **Range (`>`, `<`, `BETWEEN`)** columns last!

---

## 4. Deep Pagination: `OFFSET` vs Keyset (Seek) Pagination

- **Slow (`O(offset + limit)`)**: `SELECT * FROM orders ORDER BY order_id LIMIT 20 OFFSET 100000;` (MySQL scans and discards 100,000 rows!).
- **Fast (`O(limit)`)**: `SELECT * FROM orders WHERE order_id > 100000 ORDER BY order_id LIMIT 20;` (Jumps directly in the B+Tree!).

---

## 5. Practice Script
Run [`optimization_examples.sql`](./optimization_examples.sql) against `placement_sql`.
