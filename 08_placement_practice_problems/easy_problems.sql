-- ============================================================================
-- Module 08A: 15 Easy Placement SQL Problems & Solutions
-- Dialect: MySQL 8.0+
-- ============================================================================

USE placement_sql;

-- E01. List all employees with their department name (include unassigned employees)
SELECT
    e.emp_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    COALESCE(d.dept_name, 'Unassigned')    AS dept_name
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id
ORDER BY e.emp_id;

-- E02. Customers who have never placed any order (LeetCode #183 pattern)
SELECT c.customer_id, c.customer_name, c.email
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- E03. Employees earning strictly more than their direct manager (LeetCode #181)
SELECT
    e.emp_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    e.salary AS employee_salary,
    CONCAT(m.first_name, ' ', m.last_name) AS manager_name,
    m.salary AS manager_salary
FROM employees e
INNER JOIN employees m ON e.manager_id = m.emp_id
WHERE e.salary > m.salary;

-- E04. Find duplicate emails in raw_leads (LeetCode #182 pattern)
SELECT email, COUNT(*) AS occurrence_count
FROM raw_leads
GROUP BY email
HAVING COUNT(*) > 1;

-- E05. Second highest distinct salary across the company (LeetCode #176)
SELECT (
    SELECT DISTINCT salary
    FROM employees
    ORDER BY salary DESC
    LIMIT 1 OFFSET 1
) AS second_highest_salary;

-- E06. Total completed order count and spend for EVERY customer
SELECT
    c.customer_id,
    c.customer_name,
    COUNT(o.order_id)                AS completed_orders,
    COALESCE(SUM(o.total_amount), 0) AS total_spent
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
   AND o.status = 'COMPLETED'
GROUP BY c.customer_id, c.customer_name
ORDER BY total_spent DESC, c.customer_id;

-- E07. Departments that currently have zero employees
SELECT d.dept_id, d.dept_name, d.location
FROM departments d
WHERE NOT EXISTS (
    SELECT 1 FROM employees e WHERE e.dept_id = d.dept_id
);

-- E08. Products that have never been ordered
SELECT p.product_id, p.product_name, p.category
FROM products p
WHERE NOT EXISTS (
    SELECT 1 FROM order_items oi WHERE oi.product_id = p.product_id
);

-- E09. Employees hired on or after 2022-01-01 earning at least 90,000
SELECT emp_id, first_name, last_name, hire_date, salary
FROM employees
WHERE hire_date >= '2022-01-01'
  AND salary >= 90000
ORDER BY hire_date;

-- E10. Average, Min, and Max salary per department (excluding unassigned)
SELECT
    d.dept_name,
    COUNT(e.emp_id)        AS headcount,
    MIN(e.salary)          AS min_salary,
    MAX(e.salary)          AS max_salary,
    ROUND(AVG(e.salary),2) AS avg_salary
FROM departments d
INNER JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.dept_name
ORDER BY avg_salary DESC;

-- E11. Top 3 highest-budget ongoing projects (end_date IS NULL)
SELECT project_id, project_name, budget, start_date
FROM projects
WHERE end_date IS NULL
ORDER BY budget DESC
LIMIT 3;

-- E12. Order count and percentage share per order status
SELECT
    status,
    COUNT(*) AS order_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders), 2) AS pct_share
FROM orders
GROUP BY status
ORDER BY order_count DESC;

-- E13. Customers from Bengaluru or Mumbai using Gmail
SELECT customer_id, customer_name, city, email
FROM customers
WHERE city IN ('Bengaluru', 'Mumbai')
  AND email LIKE '%@gmail.com';

-- E14. Commission-eligible employees and their total compensation
SELECT
    emp_id,
    CONCAT(first_name, ' ', last_name) AS employee_name,
    salary,
    commission_pct,
    ROUND(salary * (1 + commission_pct), 2) AS total_compensation
FROM employees
WHERE commission_pct IS NOT NULL
ORDER BY total_compensation DESC;

-- E15. Number of projects assigned to each employee (include employees with 0)
SELECT
    e.emp_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    COUNT(ep.project_id) AS project_count,
    COALESCE(SUM(ep.hours_worked), 0) AS total_hours
FROM employees e
LEFT JOIN employee_projects ep ON e.emp_id = ep.emp_id
GROUP BY e.emp_id, e.first_name, e.last_name
ORDER BY project_count DESC, total_hours DESC;
