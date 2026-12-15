# 08 — 45 Curated Placement SQL Coding Problems

Every problem below is runnable directly on the `placement_sql` database (`00_setup/schema.sql` + `00_setup/seed_data.sql`) and maps directly to frequently asked **campus placement, service-based, product-based, and Data Analyst** SQL interview questions.

## Easy (`easy_problems.sql`) — 15 Problems
| # | Problem | Core Concept |
|---|---|---|
| E01 | List all employees with their department name (including unassigned) | `LEFT JOIN` |
| E02 | Customers who have never placed an order | Anti-join (`LEFT JOIN` / `NOT EXISTS`) |
| E03 | Employees earning more than their manager | `SELF JOIN` |
| E04 | Find duplicate emails in `raw_leads` | `GROUP BY` + `HAVING COUNT(*) > 1` |
| E05 | Second highest distinct employee salary | `DISTINCT` + `ORDER BY` + `LIMIT OFFSET` |
| E06 | Total completed revenue and order count per customer | `LEFT JOIN` + `ON` filter + `COALESCE` |
| E07 | Departments with zero employees | Anti-join (`NOT EXISTS`) |
| E08 | Products never ordered by any customer | `NOT EXISTS` |
| E09 | Employees hired in 2022 or later earning >= 90,000 | `WHERE` filtering + date range |
| E10 | Average salary per department (excluding unassigned) | `GROUP BY` + `ROUND(AVG(...))` |
| E11 | Top 3 highest-budget active projects | `IS NULL` + `ORDER BY` + `LIMIT` |
| E12 | Count of orders by status | `GROUP BY` + percentage share |
| E13 | Customers from Bengaluru or Mumbai with Gmail addresses | `IN` + `LIKE` |
| E14 | Employees who receive a commission and their total pay | `IS NOT NULL` + arithmetic |
| E15 | Number of projects each employee is working on (include 0) | `LEFT JOIN` + `COUNT(project_id)` |

## Medium (`medium_problems.sql`) — 15 Problems
| # | Problem | Core Concept |
|---|---|---|
| M01 | Nth highest distinct salary (`N = 3`) using window functions | `DENSE_RANK()` |
| M02 | Highest-paid employee(s) in each department (including ties) | `PARTITION BY` + `DENSE_RANK()` |
| M03 | Managers with at least 2 direct reports | `SELF JOIN` / `GROUP BY` + `HAVING` |
| M04 | Employees earning strictly above their department's average | Correlated subquery / Window `AVG` |
| M05 | Find consecutive days with user logins (3+ day streaks) | Gaps & Islands (`DATE_SUB` + `ROW_NUMBER`) |
| M06 | Deduplicate `raw_leads` keeping the latest `lead_id` per email | `ROW_NUMBER()` / `DELETE` self-join |
| M07 | Month-over-Month (MoM) completed revenue and % growth | `DATE_FORMAT` + `LAG()` |
| M08 | Customer's first order date and first order amount | `ROW_NUMBER()` per customer |
| M09 | Running cumulative spend per customer over time | `SUM() OVER (... ROWS UNBOUNDED PRECEDING)` |
| M10 | Orders with strictly higher value than the customer's previous order | `LAG()` comparison |
| M11 | Products ordered together in the same order (Market Basket pairs) | Self-join `oi1.product_id < oi2.product_id` |
| M12 | Classify org nodes as `Root`, `Inner`, or `Leaf` | `LEFT JOIN` / `CASE` + `manager_id` |
| M13 | Average order value (AOV) & cancellation rate per month | Conditional aggregation |
| M14 | Employees who worked on more than 1 project & total hours | `GROUP BY` + `HAVING` |
| M15 | Salary hike history: percentage jump per raise per employee | `LAG()` on `salary_history` |

## Hard (`hard_problems.sql`) — 15 Problems
| # | Problem | Core Concept |
|---|---|---|
| H01 | Top 3 distinct salaries in every department (LeetCode #185 style) | `DENSE_RANK() OVER (PARTITION BY ...)` |
| H02 | Longest consecutive login streak length for each user | Gaps & Islands + `DATEDIFF` |
| H03 | Month-1 customer retention rate by signup month cohort | Cohort analysis + `TIMESTAMPDIFF` |
| H04 | Full 10-day login report with 0-filled missing dates | `WITH RECURSIVE` date spine + `LEFT JOIN` |
| H05 | Customers who bought EVERY product in the `Accessories` category | Relational division (`COUNT(DISTINCT)`) |
| H06 | Full reporting hierarchy & management chain depth per employee | `WITH RECURSIVE` tree traversal |
| H07 | Total direct + indirect reports (subtree headcount) for every manager | `WITH RECURSIVE` ancestor propagation |
| H08 | Median employee salary (without built-in `MEDIAN()`) | `ROW_NUMBER()` + `COUNT() OVER()` |
| H09 | Rolling 3-month / 3-order moving average of completed revenue | `ROWS BETWEEN 2 PRECEDING AND CURRENT ROW` |
| H10 | Department payroll vs budget utilization & over-budget flag | Multi-table CTE aggregation |
| H11 | Second most recent salary entry per employee (or latest if only 1) | `ROW_NUMBER()` + `COUNT() OVER()` |
| H12 | Swap adjacent `emp_id` pairs (`101<->102`, `103<->104`, Seat Swap) | `CASE` parity logic + `MAX(emp_id)` guard |
| H13 | Top-selling product in each product category (including ties) | Join + `GROUP BY` + `DENSE_RANK()` |
| H14 | Identify customers whose latest order was `CANCELLED` or `RETURNED` | `ROW_NUMBER() ORDER BY order_date DESC` |
| H15 | Order basket consistency check: `orders.total_amount` vs sum of items | Multi-table reconciliation audit |
