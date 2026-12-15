-- ============================================================================
-- Module 04: Subqueries, Correlated Subqueries, EXISTS & Recursive CTEs
-- Dialect: MySQL 8.0+
-- ============================================================================

USE placement_sql;

-- 1. Scalar Subquery: Employees earning strictly above company average
SELECT
    emp_id,
    first_name,
    salary,
    ROUND((SELECT AVG(salary) FROM employees), 2) AS company_avg
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees)
ORDER BY salary DESC;

-- 2. Correlated Subquery: Employees earning above THEIR OWN department's average
SELECT
    e.emp_id,
    e.first_name,
    e.dept_id,
    e.salary
FROM employees e
WHERE e.dept_id IS NOT NULL
  AND e.salary > (
      SELECT AVG(e2.salary)
      FROM employees e2
      WHERE e2.dept_id = e.dept_id
  )
ORDER BY e.dept_id, e.salary DESC;

-- 3. NULL Trap Demo: NOT IN vs NOT EXISTS
--    Employee 117 has dept_id = NULL!
--    TRAP (returns 0 rows even though dept 60 'Legal' has no employees!):
SELECT dept_id, dept_name
FROM departments
WHERE dept_id NOT IN (SELECT dept_id FROM employees);

--    SAFE FIX 1: NOT EXISTS (recommended)
SELECT d.dept_id, d.dept_name
FROM departments d
WHERE NOT EXISTS (
    SELECT 1
    FROM employees e
    WHERE e.dept_id = d.dept_id
);

--    SAFE FIX 2: Filter NULLs explicitly inside subquery
SELECT dept_id, dept_name
FROM departments
WHERE dept_id NOT IN (
    SELECT dept_id FROM employees WHERE dept_id IS NOT NULL
);

-- 4. ALL / ANY operators
--    Employees earning more than ALL employees in Sales (dept_id = 40)
SELECT emp_id, first_name, dept_id, salary
FROM employees
WHERE salary > ALL (
    SELECT salary FROM employees WHERE dept_id = 40
)
ORDER BY salary DESC;

-- 5. Chained CTEs: Customer Spend Tier & Summary
WITH customer_spend AS (
    SELECT
        c.customer_id,
        c.customer_name,
        COALESCE(SUM(CASE WHEN o.status = 'COMPLETED' THEN o.total_amount ELSE 0 END), 0) AS total_spent,
        COUNT(CASE WHEN o.status = 'COMPLETED' THEN 1 END) AS completed_orders
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id
    GROUP BY c.customer_id, c.customer_name
),
tiered_customers AS (
    SELECT
        customer_id,
        customer_name,
        completed_orders,
        total_spent,
        CASE
            WHEN total_spent >= 25000 THEN 'Platinum'
            WHEN total_spent >= 10000 THEN 'Gold'
            WHEN total_spent > 0      THEN 'Silver'
            ELSE 'Inactive'
        END AS tier
    FROM customer_spend
)
SELECT *
FROM tiered_customers
ORDER BY total_spent DESC;

-- 6. Recursive CTE (Series Generation): Generate numbers 1 to 10
WITH RECURSIVE nums AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM nums WHERE n < 10
)
SELECT n FROM nums;

-- 7. Recursive CTE (Date Spine): Daily calendar for June 1..10, 2024 + login counts
WITH RECURSIVE calendar AS (
    SELECT DATE('2024-06-01') AS cal_date
    UNION ALL
    SELECT DATE_ADD(cal_date, INTERVAL 1 DAY)
    FROM calendar
    WHERE cal_date < '2024-06-10'
)
SELECT
    c.cal_date,
    COUNT(DISTINCT ul.user_id) AS active_users
FROM calendar c
LEFT JOIN user_logins ul ON c.cal_date = ul.login_date
GROUP BY c.cal_date
ORDER BY c.cal_date;

-- 8. Recursive CTE (Org Chart Hierarchy): Full management path & depth level
WITH RECURSIVE org_hierarchy AS (
    -- Anchor: CEO (no manager)
    SELECT
        emp_id,
        CONCAT(first_name, ' ', last_name) AS emp_name,
        job_title,
        manager_id,
        1 AS level,
        CAST(CONCAT(first_name, ' ', last_name) AS CHAR(500)) AS reporting_path
    FROM employees
    WHERE manager_id IS NULL

    UNION ALL

    -- Recursive step: direct reports
    SELECT
        e.emp_id,
        CONCAT(e.first_name, ' ', e.last_name),
        e.job_title,
        e.manager_id,
        oh.level + 1,
        CONCAT(oh.reporting_path, ' -> ', e.first_name, ' ', e.last_name)
    FROM employees e
    INNER JOIN org_hierarchy oh ON e.manager_id = oh.emp_id
)
SELECT emp_id, emp_name, job_title, level, reporting_path
FROM org_hierarchy
ORDER BY level, emp_id;
