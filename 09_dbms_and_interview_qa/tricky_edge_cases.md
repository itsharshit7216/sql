# 09B — Top 10 Tricky SQL Edge Cases (Interviewer Traps)

Interviewers love testing subtle semantic edge cases rather than syntax. Master these 10 traps:

---

### Trap 1: `NOT IN` when the subquery contains `NULL`
```sql
-- TRAP: Returns 0 rows if employees.dept_id has even ONE NULL!
SELECT dept_name FROM departments
WHERE dept_id NOT IN (SELECT dept_id FROM employees);

-- FIX: Always prefer NOT EXISTS
SELECT d.dept_name FROM departments d
WHERE NOT EXISTS (SELECT 1 FROM employees e WHERE e.dept_id = d.dept_id);
```

### Trap 2: Filtering the Right Table in `WHERE` after a `LEFT JOIN`
```sql
-- TRAP: Silently becomes an INNER JOIN (customers with 0 completed orders disappear!)
SELECT c.customer_name, COUNT(o.order_id)
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.status = 'COMPLETED'
GROUP BY c.customer_id, c.customer_name;

-- FIX: Put the filter in ON
SELECT c.customer_name, COUNT(o.order_id)
FROM customers c
LEFT JOIN orders o
  ON c.customer_id = o.customer_id AND o.status = 'COMPLETED'
GROUP BY c.customer_id, c.customer_name;
```

### Trap 3: `COUNT(*)` instead of `COUNT(right.pk)` in a `LEFT JOIN`
```sql
-- TRAP: Returns 1 for customers who have 0 orders (because the padded NULL row is counted)!
SELECT c.customer_name, COUNT(*) AS order_count
FROM customers c LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name;

-- FIX: Count the right table's non-null primary key
SELECT c.customer_name, COUNT(o.order_id) AS order_count ...
```

### Trap 4: `AVG(col)` ignores `NULL`s
If 4 employees have bonuses `[1000, 2000, NULL, NULL]`, `AVG(bonus)` = `1500` (divides by 2, not 4). Use `AVG(COALESCE(bonus, 0))` when `NULL` means zero.

### Trap 5: `LAST_VALUE()` Default Window Frame
`LAST_VALUE(col) OVER (PARTITION BY dept_id ORDER BY salary DESC)` stops at `CURRENT ROW` by default (`RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW`), returning the current row itself!
**Fix:** Add `ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING`.

### Trap 6: `BETWEEN` with `DATETIME` / `TIMESTAMP`
```sql
-- TRAP: Misses orders on 2024-03-31 at 14:30:00 (since '2024-03-31' = '2024-03-31 00:00:00')!
WHERE created_at BETWEEN '2024-03-01' AND '2024-03-31';

-- FIX: Always use half-open intervals [start, next_day)
WHERE created_at >= '2024-03-01' AND created_at < '2024-04-01';
```

### Trap 7: `LIMIT 1 OFFSET 1` for 2nd Highest Salary without `DISTINCT`
If two top earners both make `250000`, `SELECT salary FROM employees ORDER BY salary DESC LIMIT 1 OFFSET 1` returns `250000` (still the 1st highest!). Always use `DISTINCT` or `DENSE_RANK()`.

### Trap 8: Empty Result vs `NULL` for 2nd Highest Salary (LeetCode #176)
When asked to return `NULL` if no 2nd highest salary exists, a plain `LIMIT 1 OFFSET 1` returns **0 rows** (empty set). Wrap it in an outer `SELECT ( ... ) AS SecondHighestSalary;` or `MAX(...)` so it returns `NULL`!

### Trap 9: Consecutive Streaks Without Deduplicating Same-Day Events
If a user logs in twice on `2024-06-01`, `ROW_NUMBER()` increments twice for the same day and breaks the `DATE_SUB(login_date, INTERVAL rn DAY)` trick! Always `SELECT DISTINCT user_id, login_date` first.

### Trap 10: Integer Division Truncation (PostgreSQL/SQL Server vs MySQL)
In MySQL `5 / 2` yields `2.5000`, whereas in PostgreSQL/SQLite/SQL Server `5 / 2` yields integer `2`! Multiply by `1.0` (`num * 1.0 / den`) or `CAST` to `DECIMAL` for portable percentage math, and guard division by zero with `NULLIF(den, 0)`.
