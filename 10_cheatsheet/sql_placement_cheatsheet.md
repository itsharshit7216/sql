# 10 — SQL Placement Last-Night Revision Cheatsheet

## 1. Execution Order vs Syntax Order
```text
Syntax Order   : SELECT -> FROM -> JOIN -> WHERE -> GROUP BY -> HAVING -> ORDER BY -> LIMIT
Execution Order: FROM/JOIN -> WHERE -> GROUP BY -> HAVING -> SELECT (Windows) -> DISTINCT -> ORDER BY -> LIMIT
```

## 2. Join Venn Quick Map
- **Inner**: `A INNER JOIN B ON A.k = B.k` -> Match only
- **Left**: `A LEFT JOIN B ON A.k = B.k` -> All A + matching B
- **Left Anti-Join (A minus B)**: `A LEFT JOIN B ON A.k = B.k WHERE B.k IS NULL`
- **Full Outer (MySQL)**: `LEFT JOIN ... UNION RIGHT JOIN ...`
- **Symmetric Difference (XOR)**: `(LEFT JOIN WHERE B.k IS NULL) UNION ALL (RIGHT JOIN WHERE A.k IS NULL)`

## 3. Top Interview Query Templates

### Template A: Top N per Group (with ties)
```sql
WITH ranked AS (
    SELECT *, DENSE_RANK() OVER (PARTITION BY grp_col ORDER BY metric DESC) AS rnk
    FROM table_name
)
SELECT * FROM ranked WHERE rnk <= N;
```

### Template B: Deduplicate Keeping Latest Row
```sql
WITH ranked AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY key_col ORDER BY updated_at DESC, id DESC) AS rn
    FROM table_name
)
SELECT * FROM ranked WHERE rn = 1;
```

### Template C: Consecutive Days / Streaks (Gaps & Islands)
```sql
WITH uniq AS (
    SELECT DISTINCT user_id, activity_date FROM logs
),
numbered AS (
    SELECT user_id, activity_date,
           ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY activity_date) AS rn
    FROM uniq
),
grp AS (
    SELECT user_id, activity_date,
           DATE_SUB(activity_date, INTERVAL rn DAY) AS island
    FROM numbered
)
SELECT user_id, MIN(activity_date) AS start_dt, MAX(activity_date) AS end_dt, COUNT(*) AS streak
FROM grp
GROUP BY user_id, island
HAVING COUNT(*) >= 3;
```

### Template D: Month-over-Month (MoM) Growth
```sql
WITH m AS (
    SELECT DATE_FORMAT(order_date, '%Y-%m') AS ym, SUM(amount) AS rev
    FROM orders GROUP BY 1
)
SELECT ym, rev,
       LAG(rev) OVER (ORDER BY ym) AS prev_rev,
       ROUND((rev - LAG(rev) OVER (ORDER BY ym)) * 100.0 / NULLIF(LAG(rev) OVER (ORDER BY ym), 0), 2) AS growth_pct
FROM m;
```

### Template E: Running Total & Moving Average
```sql
SUM(amount) OVER (PARTITION BY cust_id ORDER BY dt, id ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
AVG(amount) OVER (ORDER BY dt, id ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)
```

### Template F: Recursive Org Hierarchy
```sql
WITH RECURSIVE tree AS (
    SELECT emp_id, manager_id, 1 AS lvl FROM employees WHERE manager_id IS NULL
    UNION ALL
    SELECT e.emp_id, e.manager_id, t.lvl + 1
    FROM employees e JOIN tree t ON e.manager_id = t.emp_id
)
SELECT * FROM tree;
```

### Template G: Relational Division ("Bought ALL items in X")
```sql
SELECT o.customer_id
FROM orders o JOIN products p ON o.product_id = p.product_id
WHERE p.category = 'X'
GROUP BY o.customer_id
HAVING COUNT(DISTINCT p.product_id) = (SELECT COUNT(*) FROM products WHERE category = 'X');
```

## 4. Normalization One-Liners
- **1NF**: Atomic cells, no repeating groups.
- **2NF**: 1NF + no partial dependency on part of a composite PK.
- **3NF**: 2NF + no transitive dependency (`non_key -> non_key`).
- **BCNF**: Every determinant $X$ in $X \to Y$ is a super key.

## 5. Isolation Levels Matrix
| Level | Dirty Read | Non-Repeatable Read | Phantom Read |
|---|---|---|---|
| `READ UNCOMMITTED` | Yes | Yes | Yes |
| `READ COMMITTED` | No | Yes | Yes |
| `REPEATABLE READ` (MySQL default) | No | No | No (InnoDB Gap Locks) |
| `SERIALIZABLE` | No | No | No |

## 6. SARGability Checklist
- Never wrap indexed columns in functions in `WHERE` (`YEAR(dt) = 2024` -> `dt >= '2024-01-01' AND dt < '2025-01-01'`).
- Avoid leading wildcards (`LIKE '%foo'`) on B-Tree indexes.
- Respect Composite Index Leftmost Prefix (`(a, b, c)` -> equality columns first, range columns last).
- Prefer `EXISTS` / `NOT EXISTS` over `IN` / `NOT IN` for subqueries.
- Use keyset pagination (`WHERE id > last_id LIMIT 20`) instead of huge `OFFSET`.
