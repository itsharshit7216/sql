-- ============================================================================
-- Module 02: Aggregations, GROUP BY, HAVING, Conditional Aggregation & ROLLUP
-- Dialect: MySQL 8.0+
-- ============================================================================

USE placement_sql;

-- 1. COUNT(*) vs COUNT(col) vs COUNT(DISTINCT col)
SELECT
    COUNT(*)                     AS total_employees,
    COUNT(dept_id)               AS assigned_employees,
    COUNT(commission_pct)        AS commission_eligible_count,
    COUNT(DISTINCT dept_id)      AS active_departments
FROM employees;

-- 2. NULL trap in AVG() vs COALESCE()
SELECT
    ROUND(AVG(commission_pct), 4)              AS avg_among_commission_staff,
    ROUND(AVG(COALESCE(commission_pct, 0)), 4) AS avg_across_all_staff
FROM employees;

-- 3. Basic GROUP BY with aggregates
SELECT
    dept_id,
    COUNT(*)             AS headcount,
    MIN(salary)          AS min_salary,
    MAX(salary)          AS max_salary,
    ROUND(AVG(salary),2) AS avg_salary,
    SUM(salary)          AS total_payroll
FROM employees
WHERE dept_id IS NOT NULL
GROUP BY dept_id
ORDER BY total_payroll DESC;

-- 4. WHERE + GROUP BY + HAVING together
--    Departments where average salary of non-CEO employees exceeds 100,000
--    and at least 2 employees work there
SELECT
    dept_id,
    COUNT(*)              AS emp_count,
    ROUND(AVG(salary), 2) AS avg_salary
FROM employees
WHERE job_title <> 'Chief Executive Officer'
  AND dept_id IS NOT NULL
GROUP BY dept_id
HAVING COUNT(*) >= 2
   AND AVG(salary) > 100000;

-- 5. Conditional Aggregation (Pivoting rows into columns in one scan)
SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS order_month,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN status = 'COMPLETED' THEN 1 ELSE 0 END) AS completed_cnt,
    SUM(CASE WHEN status = 'CANCELLED' THEN 1 ELSE 0 END) AS cancelled_cnt,
    SUM(CASE WHEN status = 'RETURNED'  THEN 1 ELSE 0 END) AS returned_cnt,
    SUM(CASE WHEN status = 'COMPLETED' THEN total_amount ELSE 0 END) AS completed_revenue
FROM orders
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY order_month;

-- 6. String aggregation per group
--    MySQL: GROUP_CONCAT(...) | PostgreSQL / SQL Server 2017+: STRING_AGG(...)
SELECT
    dept_id,
    COUNT(*) AS emp_count,
    GROUP_CONCAT(first_name ORDER BY salary DESC SEPARATOR ', ') AS employees_by_salary
FROM employees
WHERE dept_id IS NOT NULL
GROUP BY dept_id;

-- 7. Subtotals & Grand Total with WITH ROLLUP (MySQL syntax)
--    Note: ANSI / PostgreSQL uses GROUP BY ROLLUP(dept_id, job_title)
SELECT
    COALESCE(CAST(dept_id AS CHAR), 'ALL_DEPTS') AS dept_group,
    COUNT(*) AS headcount,
    SUM(salary) AS payroll
FROM employees
WHERE dept_id IS NOT NULL
GROUP BY dept_id WITH ROLLUP;
