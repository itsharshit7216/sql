# 01 — SQL Basics (DDL, DML, DQL, DCL, TCL & Filtering)

## 1. SQL Command Categories (Frequently Asked in Interviews)

| Category | Full Form | Commands | Auto-Commit? |
|---|---|---|---|
| **DDL** | Data Definition Language | `CREATE`, `ALTER`, `DROP`, `TRUNCATE`, `RENAME` | Yes |
| **DML** | Data Manipulation Language | `INSERT`, `UPDATE`, `DELETE`, `MERGE` | No (in transaction) |
| **DQL** | Data Query Language | `SELECT` | N/A |
| **DCL** | Data Control Language | `GRANT`, `REVOKE` | Yes |
| **TCL** | Transaction Control Language | `COMMIT`, `ROLLBACK`, `SAVEPOINT`, `SET TRANSACTION` | N/A |

### `DELETE` vs `TRUNCATE` vs `DROP`
| Feature | `DELETE` | `TRUNCATE` | `DROP` |
|---|---|---|---|
| Type | DML | DDL | DDL |
| Row-level `WHERE`? | Yes | No (removes all rows) | Removes entire table + schema |
| Rollback possible? | Yes (inside transaction) | No (in MySQL DDL auto-commits) | No |
| `AUTO_INCREMENT` reset? | No | Yes (resets to 1) | Table ceases to exist |
| Fires `DELETE` triggers? | Yes | No | No |
| Speed | Slower (logs each row) | Fast (deallocates data pages) | Instant |

---

## 2. Logical Order of SQL Query Execution (Must-Know!)

When you write a query in **syntax order**:
```sql
SELECT DISTINCT col
FROM table_a
JOIN table_b ON ...
WHERE condition
GROUP BY col
HAVING group_condition
ORDER BY col
LIMIT n OFFSET m;
```

The database engine executes it logically in **this exact order**:
1. `FROM` / `JOIN` (builds the working dataset / Cartesian product + join filter)
2. `WHERE` (filters individual rows — **cannot use SELECT aliases or aggregates here**)
3. `GROUP BY` (groups rows into summary buckets)
4. `HAVING` (filters groups — **aggregates allowed**)
5. `SELECT` (computes expressions, window functions, and aliases)
6. `DISTINCT` (removes duplicate output rows)
7. `ORDER BY` (sorts output — **can use SELECT aliases!**)
8. `LIMIT` / `OFFSET` (slices final result rows)

---

## 3. SQL Constraints & Keys

- **`PRIMARY KEY`**: Uniquely identifies each row (`NOT NULL` + `UNIQUE`). Only one per table (can be composite).
- **`UNIQUE`**: Prevents duplicates; allows `NULL`s (MySQL allows multiple `NULL`s in a `UNIQUE` column because `NULL != NULL`).
- **`FOREIGN KEY`**: Enforces referential integrity against a parent `PRIMARY KEY` / `UNIQUE` key (`ON DELETE CASCADE`, `ON DELETE SET NULL`, `ON DELETE RESTRICT`).
- **`CHECK`**: Validates column predicates (enforced in MySQL 8.0.16+).
- **`DEFAULT`**: Supplies fallback value when omitted during `INSERT`.
- **`NOT NULL`**: Rejects `NULL` values.

---

## 4. `NULL` Three-Valued Logic

In SQL, `NULL` means *unknown/missing*, not `0` or `''`:
- `NULL = NULL` evaluates to `UNKNOWN` (falsy in `WHERE`), **NOT `TRUE`**.
- Always test with `IS NULL` / `IS NOT NULL` (or MySQL's null-safe `<=>`).
- Any arithmetic with `NULL` (`100 + NULL`) returns `NULL`. Use `COALESCE(col, 0)` (ANSI) or `IFNULL(col, 0)` (MySQL).

---

## 5. Practice Script
Run [`basics_queries.sql`](./basics_queries.sql) against `placement_sql`.
