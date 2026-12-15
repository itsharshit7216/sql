# 02 — Aggregations & Grouping

## 1. Aggregate Functions & `NULL` Behavior

| Function | Ignores `NULL`? | Notes |
|---|---|---|
| `COUNT(*)` | **No** | Counts every row in the group, even if all columns are `NULL` |
| `COUNT(col)` | **Yes** | Counts only non-`NULL` values in `col` |
| `COUNT(DISTINCT col)` | **Yes** | Counts unique non-`NULL` values |
| `SUM(col)` | **Yes** | Returns `NULL` if all values in the group are `NULL` |
| `AVG(col)` | **Yes** | `SUM(col) / COUNT(col)` — **does NOT treat `NULL` as `0`**! |
| `MIN(col)` / `MAX(col)` | **Yes** | Works on numbers, strings, and dates |

> **Interview Trap:** If 3 employees have commissions `[0.10, 0.15, NULL]`:
> - `AVG(commission_pct)` = `(0.10 + 0.15) / 2 = 0.125`
> - `AVG(COALESCE(commission_pct, 0))` = `(0.10 + 0.15 + 0) / 3 = 0.0833`

---

## 2. `WHERE` vs `HAVING`

| Feature | `WHERE` | `HAVING` |
|---|---|---|
| Filters | Individual rows **before** grouping | Summary groups **after** `GROUP BY` |
| Aggregate functions allowed? | **No** | **Yes** |
| Performance impact | Reduces rows early (faster, can use indexes) | Evaluates after aggregation |
| Can use both together? | Yes (`WHERE` filters rows first, then `GROUP BY`, then `HAVING`) | |

> **Best Practice:** Always put non-aggregate filters (e.g., `status = 'COMPLETED'`) in `WHERE`, not `HAVING`, so fewer rows enter grouping.

---

## 3. `ONLY_FULL_GROUP_BY` Rule
Every non-aggregated column in the `SELECT` list (or `ORDER BY`) **must** appear in the `GROUP BY` clause (unless functionally dependent on a `GROUP BY` primary key).

---

## 4. Conditional Aggregation (Pivot Pattern)
Count or sum subsets within a single scan without self-joins:
```sql
SELECT
    COUNT(*) AS total_orders,
    SUM(CASE WHEN status = 'COMPLETED' THEN 1 ELSE 0 END) AS completed_orders,
    SUM(CASE WHEN status = 'CANCELLED' THEN 1 ELSE 0 END) AS cancelled_orders
FROM orders;
```

---

## 5. Practice Script
Run [`aggregations.sql`](./aggregations.sql) against `placement_sql`.
