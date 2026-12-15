# 05 — Window Functions (The #1 Placement Differentiator)

Window functions compute a value across a set of rows related to the current row **without collapsing rows** (unlike `GROUP BY`).

```sql
function_name(...) OVER (
    [PARTITION BY col1, ...]
    [ORDER BY col2 ...]
    [ROWS | RANGE BETWEEN frame_start AND frame_end]
)
```

---

## 1. Ranking Functions: `ROW_NUMBER` vs `RANK` vs `DENSE_RANK`

Given salaries `[180k, 135k, 135k, 95k]`:

| Salary | `ROW_NUMBER()` | `RANK()` | `DENSE_RANK()` |
|---|---|---|---|
| 180k | 1 | 1 | 1 |
| 135k | 2 | 2 | 2 |
| 135k | 3 | 2 | 2 |
| 95k | 4 | **4** (skips 3) | **3** (no gap) |

- Use **`DENSE_RANK()`** for "Nth highest salary" or "Top N distinct salaries per department".
- Use **`ROW_NUMBER()`** for deduplication and deterministic pagination.
- **`NTILE(k)`** splits ordered rows into `k` roughly equal buckets (quartiles, deciles).

---

## 2. Value Functions (`LAG`, `LEAD`, `FIRST_VALUE`, `LAST_VALUE`)

- `LAG(col, offset, default)` — accesses a previous row's value (MoM growth, salary hike).
- `LEAD(col, offset, default)` — accesses a following row's value (next order date, session duration).
- `FIRST_VALUE(col)` / `LAST_VALUE(col)` — **Watch the default frame trap!**
  - When `ORDER BY` is present without a frame clause, the default frame is `RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW`!
  - Because the frame stops at `CURRENT ROW`, `LAST_VALUE()` returns the *current row* unless you specify `ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING`!

---

## 3. Window Frames: `ROWS` vs `RANGE`

| Frame Mode | Meaning | Tie Handling |
|---|---|---|
| `ROWS BETWEEN ...` | Physical offset by **row count** | Processes tied rows one by one |
| `RANGE BETWEEN ...` | Logical offset by **ORDER BY value** | Groups all tied rows together (default when `ORDER BY` is set!) |

Common frames:
- Running total (row-by-row): `ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW`
- 3-period moving average: `ROWS BETWEEN 2 PRECEDING AND CURRENT ROW`
- Full partition comparison: `ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING`

---

## 4. Practice Script
Run [`window_functions.sql`](./window_functions.sql) against `placement_sql`.
