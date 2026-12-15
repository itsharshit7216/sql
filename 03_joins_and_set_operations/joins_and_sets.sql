-- ============================================================================
-- Module 03: Joins, Anti-Joins, Self-Joins, M:N Joins & Set Operations
-- Dialect: MySQL 8.0+
-- ============================================================================

USE placement_sql;

-- 1. INNER JOIN: Employees with an assigned department
--    Notice Employee 117 (dept_id IS NULL) and Dept 60 (Legal) are excluded!
SELECT
    e.emp_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    d.dept_name,
    e.salary
FROM employees e
INNER JOIN departments d
    ON e.dept_id = d.dept_id
ORDER BY e.emp_id;

-- 2. LEFT JOIN: Keep ALL employees, even unassigned contractor (117)
SELECT
    e.emp_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    COALESCE(d.dept_name, 'Unassigned')    AS dept_name
FROM employees e
LEFT JOIN departments d
    ON e.dept_id = d.dept_id
ORDER BY e.emp_id;

-- 3. Anti-Join Pattern: Find departments with ZERO employees (returns Legal)
SELECT
    d.dept_id,
    d.dept_name,
    d.location
FROM departments d
LEFT JOIN employees e
    ON d.dept_id = e.dept_id
WHERE e.emp_id IS NULL;

-- 4. Emulating FULL OUTER JOIN in MySQL
--    Shows BOTH unassigned employees (117) AND empty departments (60 Legal)
SELECT e.emp_id, e.first_name, d.dept_id, d.dept_name
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id
UNION
SELECT e.emp_id, e.first_name, d.dept_id, d.dept_name
FROM employees e
RIGHT JOIN departments d ON e.dept_id = d.dept_id;

-- 5. ON vs WHERE Trap in LEFT JOIN
--    Goal: List ALL customers and their COMPLETED order count (0 for Varun Chopra / cancelled-only)
SELECT
    c.customer_id,
    c.customer_name,
    COUNT(o.order_id) AS completed_orders,
    COALESCE(SUM(o.total_amount), 0) AS completed_spend
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
   AND o.status = 'COMPLETED'
GROUP BY c.customer_id, c.customer_name
ORDER BY completed_spend DESC;

-- 6. SELF JOIN: Employee with their Manager's name & salary
SELECT
    e.emp_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    e.salary AS emp_salary,
    CONCAT(m.first_name, ' ', m.last_name) AS manager_name,
    m.salary AS manager_salary
FROM employees e
LEFT JOIN employees m
    ON e.manager_id = m.emp_id
ORDER BY e.emp_id;

-- 7. Classic Placement Query via SELF JOIN: Employees earning MORE than their manager
SELECT
    e.emp_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    e.salary AS emp_salary,
    CONCAT(m.first_name, ' ', m.last_name) AS manager_name,
    m.salary AS manager_salary
FROM employees e
INNER JOIN employees m
    ON e.manager_id = m.emp_id
WHERE e.salary > m.salary;

-- 8. Many-to-Many Join: Employees, their Projects, and Department
SELECT
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    p.project_name,
    ep.role,
    ep.hours_worked
FROM employees e
INNER JOIN employee_projects ep ON e.emp_id = ep.emp_id
INNER JOIN projects p           ON ep.project_id = p.project_id
ORDER BY p.project_id, ep.hours_worked DESC;

-- 9. Self-Join for Pairwise Market Basket Analysis (Products bought together in the same order)
SELECT
    p1.product_name AS product_a,
    p2.product_name AS product_b,
    COUNT(*)        AS times_bought_together
FROM order_items oi1
INNER JOIN order_items oi2
    ON oi1.order_id = oi2.order_id
   AND oi1.product_id < oi2.product_id   -- prevents (A,A) and duplicate (B,A)
INNER JOIN products p1 ON oi1.product_id = p1.product_id
INNER JOIN products p2 ON oi2.product_id = p2.product_id
GROUP BY p1.product_id, p1.product_name, p2.product_id, p2.product_name
ORDER BY times_bought_together DESC, product_a;

-- 10. CROSS JOIN: Generate all (Department x Product Category) combinations
SELECT d.dept_name, c.category
FROM departments d
CROSS JOIN (SELECT DISTINCT category FROM products) c
ORDER BY d.dept_name, c.category;

-- 11. Set Operations: Customers who are ALSO in Bengaluru OR have placed an order > 20,000
SELECT customer_id, customer_name, 'Bengaluru Resident' AS reason
FROM customers
WHERE city = 'Bengaluru'
UNION ALL
SELECT DISTINCT c.customer_id, c.customer_name, 'High-Value Order' AS reason
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
WHERE o.total_amount > 20000;
