# 04 — Subqueries & Common Table Expressions (CTEs)

## 1. Types of Subqueries

| Type | Returns | Typical Placement |
|---|---|---|
| **Scalar** | Single value (1 row, 1 column) | `SELECT`, `WHERE`, `HAVING` |
| **Column** | Single column, multiple rows | `WHERE col IN (...)`, `ANY`, `ALL` |
| **Table / Derived** | Multi-row, multi-column result | `FROM (...) AS alias` |
| **Correlated** | References outer query columns; executes per outer row | `WHERE EXISTS (...)`, `SELECT` |

---

## 2. The Classic `NOT IN` + `NULL` Trap

If a subquery inside `NOT IN (...)` returns **even a single `NULL`**, the entire `NOT IN` condition evaluates to `UNKNOWN` and returns **zero rows**!

Why?
`x NOT IN (10, 20, NULL)` means:
`x != 10 AND x != 20 AND x != NULL` -> `TRUE AND TRUE AND UNKNOWN` -> **`UNKNOWN`**!

**Fix:** Always use `NOT EXISTS` (which handles `NULL`s safely and short-circuits on the first match) or explicitly filter `WHERE col IS NOT NULL` inside the subquery.

---

## 3. Subqueries vs CTEs (`WITH`)

- **Readability & Maintainability**: Multi-step CTEs read top-to-bottom instead of inside-out.
- **Reusability**: A CTE defined once can be referenced multiple times in the same query.
- **Recursion**: Only `WITH RECURSIVE` can traverse graphs, org charts, bills of materials, or generate date/number series cleanly in SQL.
- **CTEs vs Temporary Tables**: A CTE exists only for the duration of a single statement; a `TEMPORARY TABLE` persists for the session and can be indexed.

---

## 4. Recursive CTE Anatomy

```sql
WITH RECURSIVE cte_name AS (
    -- 1. Anchor Member (base case, non-recursive)
    SELECT ...
    UNION ALL
    -- 2. Recursive Member (references cte_name with a termination condition)
    SELECT ... FROM cte_name WHERE ...
)
SELECT * FROM cte_name;
```

---

## 5. Practice Script
Run [`subqueries_ctes.sql`](./subqueries_ctes.sql) against `placement_sql`.
