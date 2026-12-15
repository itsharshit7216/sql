-- ============================================================================
-- Module 08B: 15 Medium Placement SQL Problems & Solutions
-- Dialect: MySQL 8.0+
-- ============================================================================

USE placement_sql;

-- M01. Find the Nth (e.g. 3rd) highest distinct salary using DENSE_RANK (LeetCode #177)
WITH salary_ranks AS (
    SELECT
        salary,
        DENSE_RANK() OVER (ORDER BY salary DESC) AS rnk
    FROM employees
)
SELECT DISTINCT salary AS third_highest_salary
FROM salary_ranks
WHERE rnk = 3;

-- M02. Highest-paid employee(s) in every department, preserving ties (LeetCode #184)
WITH dept_ranked AS (
    SELECT
        d.dept_name,
        e.emp_id,
        CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
        e.salary,
        DENSE_RANK() OVER (PARTITION BY e.dept_id ORDER BY e.salary DESC) AS rnk
    FROM employees e
    INNER JOIN departments d ON e.dept_id = d.dept_id
)
SELECT dept_name, emp_id, employee_name, salary
FROM dept_ranked
WHERE rnk = 1
ORDER BY salary DESC;

-- M03. Managers with at least 2 direct reports (LeetCode #570 pattern)
SELECT
    m.emp_id AS manager_id,
    CONCAT(m.first_name, ' ', m.last_name) AS manager_name,
    COUNT(e.emp_id) AS direct_reports
FROM employees m
INNER JOIN employees e ON m.emp_id = e.manager_id
GROUP BY m.emp_id, m.first_name, m.last_name
HAVING COUNT(e.emp_id) >= 2
ORDER BY direct_reports DESC;

-- M04. Employees earning strictly above their own department's average salary
WITH dept_avg AS (
    SELECT
        emp_id,
        first_name,
        dept_id,
        salary,
        ROUND(AVG(salary) OVER (PARTITION BY dept_id), 2) AS avg_dept_salary
    FROM employees
    WHERE dept_id IS NOT NULL
)
SELECT emp_id, first_name, dept_id, salary, avg_dept_salary
FROM dept_avg
WHERE salary > avg_dept_salary
ORDER BY dept_id, salary DESC;

-- M05. Users with 3 or more consecutive days of logins (Gaps & Islands)
--      Important: deduplicate same-day logins first!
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
grouped_streaks AS (
    SELECT
        user_id,
        login_date,
        DATE_SUB(login_date, INTERVAL rn DAY) AS grp_key
    FROM numbered_logins
)
SELECT
    user_id,
    MIN(login_date) AS streak_start,
    MAX(login_date) AS streak_end,
    COUNT(*)        AS streak_days
FROM grouped_streaks
GROUP BY user_id, grp_key
HAVING COUNT(*) >= 3
ORDER BY streak_days DESC, user_id;

-- M06. Identify duplicate rows in raw_leads to delete (keep latest created_at per email)
--      Note: Shown as a non-destructive SELECT + commented DELETE so seed stays intact
WITH ranked_leads AS (
    SELECT
        lead_id,
        email,
        created_at,
        ROW_NUMBER() OVER (PARTITION BY email ORDER BY created_at DESC, lead_id DESC) AS rn
    FROM raw_leads
)
SELECT lead_id, email, created_at, 'WOULD_DELETE' AS action
FROM ranked_leads
WHERE rn > 1;

/*
-- Actual destructive deduplication query in MySQL:
DELETE rl
FROM raw_leads rl
INNER JOIN (
    SELECT
        lead_id,
        ROW_NUMBER() OVER (PARTITION BY email ORDER BY created_at DESC, lead_id DESC) AS rn
    FROM raw_leads
) d ON rl.lead_id = d.lead_id
WHERE d.rn > 1;
*/

-- M07. Month-over-Month (MoM) completed revenue and % growth
WITH monthly_rev AS (
    SELECT
        DATE_FORMAT(order_date, '%Y-%m') AS ym,
        SUM(total_amount) AS revenue
    FROM orders
    WHERE status = 'COMPLETED'
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
)
SELECT
    ym,
    revenue,
    LAG(revenue) OVER (ORDER BY ym) AS prev_month_revenue,
    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY ym)) * 100.0
        / NULLIF(LAG(revenue) OVER (ORDER BY ym), 0),
        2
    ) AS mom_growth_pct
FROM monthly_rev
ORDER BY ym;

-- M08. Each customer's very first order date and amount
WITH ordered_cust AS (
    SELECT
        c.customer_id,
        c.customer_name,
        o.order_id,
        o.order_date,
        o.total_amount,
        ROW_NUMBER() OVER (PARTITION BY c.customer_id ORDER BY o.order_date ASC, o.order_id ASC) AS rn
    FROM customers c
    INNER JOIN orders o ON c.customer_id = o.customer_id
)
SELECT customer_id, customer_name, order_id, order_date, total_amount
FROM ordered_cust
WHERE rn = 1
ORDER BY order_date;

-- M09. Running cumulative completed spend per customer
SELECT
    o.customer_id,
    c.customer_name,
    o.order_id,
    o.order_date,
    o.total_amount,
    SUM(o.total_amount) OVER (
        PARTITION BY o.customer_id
        ORDER BY o.order_date, o.order_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_spend
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
WHERE o.status = 'COMPLETED'
ORDER BY o.customer_id, o.order_date;

-- M10. Orders whose amount is strictly greater than the customer's previous order
WITH prev_orders AS (
    SELECT
        order_id,
        customer_id,
        order_date,
        total_amount,
        LAG(total_amount) OVER (PARTITION BY customer_id ORDER BY order_date, order_id) AS prev_amount
    FROM orders
)
SELECT order_id, customer_id, order_date, prev_amount, total_amount
FROM prev_orders
WHERE prev_amount IS NOT NULL
  AND total_amount > prev_amount;

-- M11. Market Basket Analysis: Product pairs bought together in the same order
SELECT
    p1.product_name AS product_1,
    p2.product_name AS product_2,
    COUNT(*)        AS co_occurrence_count
FROM order_items oi1
INNER JOIN order_items oi2
    ON oi1.order_id = oi2.order_id
   AND oi1.product_id < oi2.product_id
INNER JOIN products p1 ON oi1.product_id = p1.product_id
INNER JOIN products p2 ON oi2.product_id = p2.product_id
GROUP BY p1.product_id, p1.product_name, p2.product_id, p2.product_name
ORDER BY co_occurrence_count DESC, product_1;

-- M12. Classify every employee in the org chart as Root, Inner, or Leaf (LeetCode #608)
SELECT
    e.emp_id,
    CONCAT(e.first_name, ' ', e.last_name) AS emp_name,
    CASE
        WHEN e.manager_id IS NULL THEN 'Root'
        WHEN EXISTS (SELECT 1 FROM employees sub WHERE sub.manager_id = e.emp_id) THEN 'Inner'
        ELSE 'Leaf'
    END AS node_type
FROM employees e
ORDER BY e.emp_id;

-- M13. Monthly Average Order Value (AOV) & Cancellation/Return Rate
SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS ym,
    COUNT(*) AS total_orders,
    ROUND(AVG(CASE WHEN status = 'COMPLETED' THEN total_amount END), 2) AS completed_aov,
    ROUND(
        SUM(CASE WHEN status IN ('CANCELLED', 'RETURNED') THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS cancel_or_return_rate_pct
FROM orders
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY ym;

-- M14. Employees assigned to more than 1 project, showing total hours worked
SELECT
    e.emp_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    COUNT(ep.project_id) AS project_count,
    SUM(ep.hours_worked) AS total_hours
FROM employees e
INNER JOIN employee_projects ep ON e.emp_id = ep.emp_id
GROUP BY e.emp_id, e.first_name, e.last_name
HAVING COUNT(ep.project_id) > 1
ORDER BY total_hours DESC;

-- M15. Salary hike tracking: previous salary, new salary, and % increment
WITH hikes AS (
    SELECT
        sh.emp_id,
        e.first_name,
        sh.effective_date,
        LAG(sh.salary) OVER (PARTITION BY sh.emp_id ORDER BY sh.effective_date) AS old_salary,
        sh.salary AS new_salary
    FROM salary_history sh
    INNER JOIN employees e ON sh.emp_id = e.emp_id
)
SELECT
    emp_id,
    first_name,
    effective_date,
    old_salary,
    new_salary,
    ROUND((new_salary - old_salary) * 100.0 / old_salary, 2) AS hike_pct
FROM hikes
WHERE old_salary IS NOT NULL
ORDER BY hike_pct DESC;
