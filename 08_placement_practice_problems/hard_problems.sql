-- ============================================================================
-- Module 08C: 15 Hard Placement SQL Problems & Solutions
-- Dialect: MySQL 8.0+
-- ============================================================================

USE placement_sql;

-- H01. Department Top 3 Salaries (LeetCode #185)
WITH ranked_dept_salaries AS (
    SELECT
        d.dept_name,
        e.emp_id,
        CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
        e.salary,
        DENSE_RANK() OVER (PARTITION BY e.dept_id ORDER BY e.salary DESC) AS rnk
    FROM employees e
    INNER JOIN departments d ON e.dept_id = d.dept_id
)
SELECT dept_name, emp_id, employee_name, salary, rnk
FROM ranked_dept_salaries
WHERE rnk <= 3
ORDER BY dept_name, rnk, emp_id;

-- H02. Longest consecutive login streak for EVERY user (including max streak = 1)
WITH distinct_logins AS (
    SELECT DISTINCT user_id, login_date
    FROM user_logins
),
numbered_logins AS (
    SELECT
        user_id,
        login_date,
        ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY login_date) AS rn
    FROM distinct_logins
),
islands AS (
    SELECT
        user_id,
        login_date,
        DATE_SUB(login_date, INTERVAL rn DAY) AS grp
    FROM numbered_logins
),
streak_lengths AS (
    SELECT
        user_id,
        MIN(login_date) AS streak_start,
        MAX(login_date) AS streak_end,
        COUNT(*)        AS streak_len
    FROM islands
    GROUP BY user_id, grp
)
SELECT
    user_id,
    MAX(streak_len) AS longest_streak_days
FROM streak_lengths
GROUP BY user_id
ORDER BY longest_streak_days DESC, user_id;

-- H03. Cohort Retention: % of customers who placed an order in the month AFTER signup
WITH customer_cohorts AS (
    SELECT
        customer_id,
        DATE_FORMAT(signup_date, '%Y-%m-01') AS cohort_month
    FROM customers
),
order_months AS (
    SELECT DISTINCT
        customer_id,
        DATE_FORMAT(order_date, '%Y-%m-01') AS order_month
    FROM orders
    WHERE status <> 'CANCELLED'
)
SELECT
    cc.cohort_month,
    COUNT(DISTINCT cc.customer_id) AS cohort_size,
    COUNT(DISTINCT CASE
        WHEN TIMESTAMPDIFF(MONTH, cc.cohort_month, om.order_month) = 1 THEN cc.customer_id
    END) AS retained_m1_users,
    ROUND(
        COUNT(DISTINCT CASE
            WHEN TIMESTAMPDIFF(MONTH, cc.cohort_month, om.order_month) = 1 THEN cc.customer_id
        END) * 100.0 / COUNT(DISTINCT cc.customer_id),
        2
    ) AS m1_retention_pct
FROM customer_cohorts cc
LEFT JOIN order_months om ON cc.customer_id = om.customer_id
GROUP BY cc.cohort_month
ORDER BY cc.cohort_month;

-- H04. Complete 10-day Daily Active Users (DAU) report with 0-filled gaps
WITH RECURSIVE date_spine AS (
    SELECT DATE('2024-06-01') AS dt
    UNION ALL
    SELECT DATE_ADD(dt, INTERVAL 1 DAY)
    FROM date_spine
    WHERE dt < '2024-06-10'
)
SELECT
    ds.dt AS login_date,
    COUNT(DISTINCT ul.user_id) AS dau
FROM date_spine ds
LEFT JOIN user_logins ul ON ds.dt = ul.login_date
GROUP BY ds.dt
ORDER BY ds.dt;

-- H05. Relational Division: Customers who bought EVERY product in 'Accessories'
SELECT
    c.customer_id,
    c.customer_name
FROM customers c
INNER JOIN orders o       ON c.customer_id = o.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p     ON oi.product_id = p.product_id
WHERE o.status = 'COMPLETED'
  AND p.category = 'Accessories'
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(DISTINCT p.product_id) = (
    SELECT COUNT(*) FROM products WHERE category = 'Accessories'
);

-- H06. Full Organization Tree: Depth & Management Chain for every employee
WITH RECURSIVE org_tree AS (
    SELECT
        emp_id,
        CONCAT(first_name, ' ', last_name) AS emp_name,
        manager_id,
        1 AS depth,
        CAST(CONCAT(first_name, ' ', last_name) AS CHAR(500)) AS chain
    FROM employees
    WHERE manager_id IS NULL

    UNION ALL

    SELECT
        e.emp_id,
        CONCAT(e.first_name, ' ', e.last_name),
        e.manager_id,
        ot.depth + 1,
        CONCAT(ot.chain, ' -> ', e.first_name, ' ', e.last_name)
    FROM employees e
    INNER JOIN org_tree ot ON e.manager_id = ot.emp_id
)
SELECT emp_id, emp_name, depth, chain
FROM org_tree
ORDER BY depth, emp_id;

-- H07. Total Subtree Size (Direct + Indirect Reports) for every employee
WITH RECURSIVE ancestor_map AS (
    SELECT emp_id AS manager_id, emp_id AS descendant_id
    FROM employees

    UNION ALL

    SELECT am.manager_id, e.emp_id
    FROM ancestor_map am
    INNER JOIN employees e ON e.manager_id = am.descendant_id
)
SELECT
    m.emp_id,
    CONCAT(m.first_name, ' ', m.last_name) AS manager_name,
    COUNT(am.descendant_id) - 1 AS total_subordinates
FROM employees m
INNER JOIN ancestor_map am ON m.emp_id = am.manager_id
GROUP BY m.emp_id, m.first_name, m.last_name
ORDER BY total_subordinates DESC, m.emp_id;

-- H08. Calculate Median Employee Salary (works for both odd & even row counts)
WITH ordered_sal AS (
    SELECT
        salary,
        ROW_NUMBER() OVER (ORDER BY salary ASC) AS rn,
        COUNT(*) OVER () AS total_cnt
    FROM employees
)
SELECT ROUND(AVG(salary), 2) AS median_salary
FROM ordered_sal
WHERE rn IN (FLOOR((total_cnt + 1) / 2), CEIL((total_cnt + 1) / 2));

-- H09. 3-Order Moving Average of Completed Order Revenue
SELECT
    order_id,
    order_date,
    total_amount,
    ROUND(
        AVG(total_amount) OVER (
            ORDER BY order_date, order_id
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ),
        2
    ) AS moving_avg_3
FROM orders
WHERE status = 'COMPLETED'
ORDER BY order_date, order_id;

-- H10. Department Budget Utilization (Payroll + Project Budgets vs Dept Budget)
WITH emp_payroll AS (
    SELECT dept_id, COUNT(*) AS headcount, SUM(salary) AS annual_payroll
    FROM employees
    WHERE dept_id IS NOT NULL
    GROUP BY dept_id
),
proj_spend AS (
    SELECT dept_id, SUM(budget) AS project_budget_total
    FROM projects
    GROUP BY dept_id
)
SELECT
    d.dept_id,
    d.dept_name,
    d.budget AS dept_budget,
    COALESCE(ep.headcount, 0)            AS headcount,
    COALESCE(ep.annual_payroll, 0)       AS annual_payroll,
    COALESCE(ps.project_budget_total, 0) AS project_budget_total,
    (COALESCE(ep.annual_payroll, 0) + COALESCE(ps.project_budget_total, 0)) AS total_allocated,
    CASE
        WHEN (COALESCE(ep.annual_payroll, 0) + COALESCE(ps.project_budget_total, 0)) > d.budget
            THEN 'OVER_BUDGET'
        ELSE 'WITHIN_BUDGET'
    END AS budget_status
FROM departments d
LEFT JOIN emp_payroll ep ON d.dept_id = ep.dept_id
LEFT JOIN proj_spend ps  ON d.dept_id = ps.dept_id
ORDER BY d.dept_id;

-- H11. Second Most Recent Salary Entry per employee (return latest if only 1 entry)
--      (LeetCode #1369 "Get the Second Most Recent Activity" pattern)
WITH ranked_hist AS (
    SELECT
        emp_id,
        effective_date,
        salary,
        ROW_NUMBER() OVER (PARTITION BY emp_id ORDER BY effective_date DESC) AS rn,
        COUNT(*) OVER (PARTITION BY emp_id) AS total_entries
    FROM salary_history
)
SELECT emp_id, effective_date, salary
FROM ranked_hist
WHERE rn = 2 OR total_entries = 1
ORDER BY emp_id;

-- H12. Swap adjacent employee IDs (101<->102, 103<->104... LeetCode #626 Seat Swap)
SELECT
    CASE
        WHEN emp_id % 2 = 1 AND emp_id < (SELECT MAX(emp_id) FROM employees) THEN emp_id + 1
        WHEN emp_id % 2 = 0 THEN emp_id - 1
        ELSE emp_id
    END AS swapped_emp_id,
    first_name,
    last_name
FROM employees
ORDER BY swapped_emp_id;

-- H13. Top-selling product(s) by total revenue in each category
WITH product_rev AS (
    SELECT
        p.category,
        p.product_id,
        p.product_name,
        SUM(oi.quantity * oi.unit_price) AS revenue
    FROM products p
    INNER JOIN order_items oi ON p.product_id = oi.product_id
    INNER JOIN orders o       ON oi.order_id = o.order_id
    WHERE o.status = 'COMPLETED'
    GROUP BY p.category, p.product_id, p.product_name
),
ranked_products AS (
    SELECT
        *,
        DENSE_RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS rnk
    FROM product_rev
)
SELECT category, product_id, product_name, revenue
FROM ranked_products
WHERE rnk = 1
ORDER BY revenue DESC;

-- H14. Customers whose MOST RECENT order was CANCELLED or RETURNED
WITH latest_orders AS (
    SELECT
        o.customer_id,
        c.customer_name,
        o.order_id,
        o.order_date,
        o.status,
        ROW_NUMBER() OVER (PARTITION BY o.customer_id ORDER BY o.order_date DESC, o.order_id DESC) AS rn
    FROM orders o
    INNER JOIN customers c ON o.customer_id = c.customer_id
)
SELECT customer_id, customer_name, order_id, order_date, status
FROM latest_orders
WHERE rn = 1
  AND status IN ('CANCELLED', 'RETURNED');

-- H15. Financial Reconciliation: Verify orders.total_amount matches SUM(order_items)
SELECT
    o.order_id,
    o.total_amount AS header_total,
    COALESCE(SUM(oi.quantity * oi.unit_price), 0) AS computed_items_total,
    o.total_amount - COALESCE(SUM(oi.quantity * oi.unit_price), 0) AS discrepancy
FROM orders o
LEFT JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id, o.total_amount
HAVING o.total_amount <> COALESCE(SUM(oi.quantity * oi.unit_price), 0);
