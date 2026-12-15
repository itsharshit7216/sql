# SQL — Basic to Advanced for College Placements

![MySQL](https://img.shields.io/badge/Dialect-MySQL%208.0%2B-4479A1?style=for-the-badge&logo=mysql&logoColor=white)
![ANSI SQL](https://img.shields.io/badge/Standard-ANSI%20SQL-00758F?style=for-the-badge)
![Placement Prep](https://img.shields.io/badge/Focus-Campus%20Placements-2EA44F?style=for-the-badge)

A complete, structured, hands-on **Basic-to-Advanced SQL & DBMS repository** built specifically for **college placements** (SDE, Backend, Data Analyst, Data Engineer, and DBMS technical rounds).

Every concept comes with:
- Concise Markdown theory & comparison tables
- **Runnable `.sql` scripts** tested against a single unified schema (`placement_sql`)
- Intentional edge cases (`NULL`s, salary ties, empty departments, multi-level hierarchies, duplicate logins)
- **45 curated placement SQL problems** (Easy / Medium / Hard) + **Top 50 Interview Q&A** + **Last-Night Cheatsheet**

---

## Repository Roadmap

| # | Module | Key Topics Covered | Files |
|---|---|---|---|
| 00 | **Database Setup** | Unified HR + E-Commerce + Engagement schema, ER diagram, edge-case seed data | [Guide](./00_setup/README.md) · [`schema.sql`](./00_setup/schema.sql) · [`seed_data.sql`](./00_setup/seed_data.sql) |
| 01 | **SQL Basics** | DDL/DML/DQL/DCL/TCL, `DELETE` vs `TRUNCATE` vs `DROP`, execution order, `NULL` logic, filtering | [Notes](./01_basics/README.md) · [`basics_queries.sql`](./01_basics/basics_queries.sql) |
| 02 | **Aggregations & Grouping** | `COUNT(*)` vs `COUNT(col)`, `NULL` in `AVG`, `WHERE` vs `HAVING`, conditional aggregation, `ROLLUP` | [Notes](./02_aggregations_and_grouping/README.md) · [`aggregations.sql`](./02_aggregations_and_grouping/aggregations.sql) |
| 03 | **Joins & Set Operations** | `INNER`, `LEFT`, `RIGHT`, `FULL OUTER` emulation, `SELF`, `CROSS`, anti-joins, `ON` vs `WHERE` trap, `UNION` | [Notes](./03_joins_and_set_operations/README.md) · [`joins_and_sets.sql`](./03_joins_and_set_operations/joins_and_sets.sql) |
| 04 | **Subqueries & CTEs** | Correlated subqueries, `NOT IN` + `NULL` trap vs `NOT EXISTS`, chained `WITH`, `WITH RECURSIVE` trees & date spines | [Notes](./04_subqueries_and_ctes/README.md) · [`subqueries_ctes.sql`](./04_subqueries_and_ctes/subqueries_ctes.sql) |
| 05 | **Window Functions** | `ROW_NUMBER`, `RANK`, `DENSE_RANK`, `NTILE`, `LAG`, `LEAD`, `FIRST_VALUE`/`LAST_VALUE` frame trap, moving avg | [Notes](./05_window_functions/README.md) · [`window_functions.sql`](./05_window_functions/window_functions.sql) |
| 06 | **Advanced SQL Objects** | Views, Clustered vs Secondary Indexes, Stored Procedures, Functions, Triggers, ACID, Isolation Levels | [Notes](./06_advanced_sql/README.md) · [`advanced_objects.sql`](./06_advanced_sql/advanced_objects.sql) |
| 07 | **Query Optimization** | `EXPLAIN` & `EXPLAIN ANALYZE`, SARGable queries, Leftmost Prefix Rule, Covering Indexes, Keyset Pagination | [Notes](./07_performance_and_optimization/README.md) · [`optimization_examples.sql`](./07_performance_and_optimization/optimization_examples.sql) |
| 08 | **45 Placement Problems** | 15 Easy + 15 Medium + 15 Hard (LeetCode & interview patterns: Nth salary, streaks, retention, basket, median) | [Index](./08_placement_practice_problems/README.md) · [Easy](./08_placement_practice_problems/easy_problems.sql) · [Medium](./08_placement_practice_problems/medium_problems.sql) · [Hard](./08_placement_practice_problems/hard_problems.sql) |
| 09 | **DBMS & Interview Q&A** | Top 50 SQL/DBMS Questions (1NF–BCNF, MVCC, Deadlocks, Sharding) + Top 10 Tricky Edge Cases | [Top 50 Q&A](./09_dbms_and_interview_qa/top_50_interview_questions.md) · [Edge Cases](./09_dbms_and_interview_qa/tricky_edge_cases.md) |
| 10 | **Revision Cheatsheet** | One-page last-night revision templates & checklists | [Cheatsheet](./10_cheatsheet/sql_placement_cheatsheet.md) |

---

## Quick Start (MySQL 8.0+)

```bash
# 1. Clone this repository
git clone https://github.com/itsharshit7216/sql.git
cd sql

# 2. Create database & schema
mysql -u root -p < 00_setup/schema.sql

# 3. Load sample data
mysql -u root -p < 00_setup/seed_data.sql

# 4. Verify row counts
mysql -u root -p < 00_setup/verify_setup.sql
```

You can also run any `.sql` file directly inside **MySQL Workbench**, **DBeaver**, or **VS Code MySQL extension** after executing `00_setup/schema.sql` and `00_setup/seed_data.sql`.

---

## Recommended 14-Day Placement Study Plan

| Days | Focus | Modules |
|---|---|---|
| **Day 1–2** | Foundations, filtering, `NULL`s, execution order | `00_setup`, `01_basics` |
| **Day 3–4** | Grouping, conditional aggregation, all join types & anti-joins | `02_aggregations_and_grouping`, `03_joins_and_set_operations` |
| **Day 5–7** | Subqueries, `EXISTS`, CTEs, `WITH RECURSIVE`, Window Functions | `04_subqueries_and_ctes`, `05_window_functions` |
| **Day 8–10** | Solve Easy & Medium placement problems (without peeking first!) | `08_placement_practice_problems` (`easy`, `medium`) |
| **Day 11–12** | Solve Hard problems + study Indexes, `EXPLAIN`, Transactions, ACID | `06_advanced_sql`, `07_performance_and_optimization`, `hard_problems.sql` |
| **Day 13–14** | DBMS theory (Normalization, Locks, MVCC) + final revision | `09_dbms_and_interview_qa`, `10_cheatsheet` |

---

## Repository Structure

```text
sql/
├── 00_setup/
├── 01_basics/
├── 02_aggregations_and_grouping/
├── 03_joins_and_set_operations/
├── 04_subqueries_and_ctes/
├── 05_window_functions/
├── 06_advanced_sql/
├── 07_performance_and_optimization/
├── 08_placement_practice_problems/
├── 09_dbms_and_interview_qa/
├── 10_cheatsheet/
├── .gitignore
└── README.md
```
