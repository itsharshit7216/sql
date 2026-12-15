# 06 — Advanced SQL Objects, Transactions & Locking

## 1. Views
A **View** is a saved virtual table backed by a `SELECT` query.
- **Pros**: Simplifies complex joins, enforces column/row-level security, provides backward compatibility when tables evolve.
- **Updatable Views**: Only possible when the view maps 1:1 to a single base table without `GROUP BY`, `DISTINCT`, aggregates, window functions, or `UNION`.

---

## 2. Indexes (How InnoDB Stores Them)

| Type | Description |
|---|---|
| **Clustered Index** | Data rows themselves are stored in the B+Tree leaf nodes ordered by the Primary Key (`InnoDB`). Only **one** per table. |
| **Secondary (Non-Clustered) Index** | Leaf nodes store `(indexed_col, primary_key)` — lookups require a double B+Tree traversal unless the index is **covering**. |
| **Composite Index** | Index on multiple columns `(a, b, c)` following the **Leftmost Prefix Rule** (`(a)`, `(a,b)`, `(a,b,c)`). |
| **Covering Index** | An index containing *all* columns needed by the query (`EXPLAIN` shows `Using index`) — avoids touching the table heap completely! |

---

## 3. Stored Procedure vs Function

| Feature | Stored Procedure | User-Defined Function (UDF) |
|---|---|---|
| Return value | 0, 1, or multiple via `OUT`/`INOUT` or result sets | Must return **exactly 1** scalar value |
| Callable inside `SELECT`? | **No** (`CALL proc_name(...)`) | **Yes** (`SELECT func_name(col)`) |
| DML (`INSERT`/`UPDATE`/`DELETE`) | Allowed | Not allowed in MySQL functions |
| Transactions (`COMMIT`/`ROLLBACK`) | Allowed | Not allowed |

---

## 4. ACID Properties & Isolation Levels

- **Atomicity**: All-or-nothing execution (`UNDO` log).
- **Consistency**: Every committed transaction preserves constraints, triggers, and invariants.
- **Isolation**: Concurrent transactions don't corrupt intermediate states (locks + MVCC).
- **Durability**: Committed data survives crashes (`REDO` log).

### Concurrency Anomalies & SQL Isolation Levels

| Isolation Level | Dirty Read | Non-Repeatable Read | Phantom Read | Notes |
|---|---|---|---|---|
| `READ UNCOMMITTED` | Possible | Possible | Possible | Reads uncommitted changes |
| `READ COMMITTED` | Prevented | Possible | Possible | Default in PostgreSQL / Oracle |
| `REPEATABLE READ` | Prevented | Prevented | Prevented in InnoDB (Gap Locks + MVCC) | **Default in MySQL InnoDB** |
| `SERIALIZABLE` | Prevented | Prevented | Prevented | Strictest, lowest concurrency |

- **Pessimistic Locking**: `SELECT ... FOR UPDATE` (locks matched rows until `COMMIT`/`ROLLBACK`).
- **Optimistic Locking**: `UPDATE accounts SET balance = balance - 100, version = version + 1 WHERE id = 1 AND version = @old_version;`

---

## 5. Practice Script
Run [`advanced_objects.sql`](./advanced_objects.sql) against `placement_sql`.
