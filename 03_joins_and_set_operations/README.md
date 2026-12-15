# 03 — Joins & Set Operations

## 1. Join Types Quick Reference

| Join Type | Returns |
|---|---|
| `INNER JOIN` | Only rows with matching keys in **both** tables |
| `LEFT [OUTER] JOIN` | All rows from left table + matching rows from right (`NULL` if no match) |
| `RIGHT [OUTER] JOIN` | All rows from right table + matching rows from left (`NULL` if no match) |
| `FULL OUTER JOIN` | All rows from both tables (`NULL` on missing side). **Not natively supported in MySQL** — emulate with `UNION` |
| `CROSS JOIN` | Cartesian product ($M \times N$ rows) |
| `SELF JOIN` | Table joined with itself (e.g., employee–manager, pairwise comparison) |

---

## 2. Critical Interview Trap: `ON` vs `WHERE` in a `LEFT JOIN`

Suppose you want **all customers**, showing only their `COMPLETED` orders:

- **WRONG** (silently turns `LEFT JOIN` into `INNER JOIN` because `o.status = 'COMPLETED'` rejects `NULL`s!):
  ```sql
  SELECT c.customer_id, o.order_id
  FROM customers c
  LEFT JOIN orders o ON c.customer_id = o.customer_id
  WHERE o.status = 'COMPLETED';
  ```
- **RIGHT** (filter the right table inside `ON` so unmatched left rows are preserved):
  ```sql
  SELECT c.customer_id, o.order_id
  FROM customers c
  LEFT JOIN orders o
    ON c.customer_id = o.customer_id
   AND o.status = 'COMPLETED';
  ```

---

## 3. Set Operations (`UNION`, `UNION ALL`, `INTERSECT`, `EXCEPT`)

Rules: Every `SELECT` must have the **same number of columns** and **compatible data types**. Column names come from the first `SELECT`.

| Operator | Behavior | MySQL Support |
|---|---|---|
| `UNION` | Combines & removes duplicates (slower — sorts/hashes) | All versions |
| `UNION ALL` | Combines & keeps all rows (faster — prefer when disjoint) | All versions |
| `INTERSECT` | Rows present in both queries | MySQL 8.0.31+ (or `INNER JOIN` / `EXISTS`) |
| `EXCEPT` | Rows in first query but not second | MySQL 8.0.31+ (or `LEFT JOIN ... IS NULL` / `NOT EXISTS`) |

---

## 4. Practice Script
Run [`joins_and_sets.sql`](./joins_and_sets.sql) against `placement_sql`.
