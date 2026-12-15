-- ============================================================================
-- Module 01: SQL Basics — Filtering, Sorting, NULLs, String & Date Functions
-- Dialect: MySQL 8.0+ (ANSI SQL notes included)
-- ============================================================================

USE placement_sql;

-- 1. Basic projection & column aliases
SELECT
    emp_id,
    CONCAT(first_name, ' ', last_name) AS full_name,
    job_title,
    salary
FROM employees;

-- 2. DISTINCT unique values (ANSI SQL)
SELECT DISTINCT dept_id
FROM employees;

-- 3. Filtering with comparison and logical operators
--    Employees in Engineering (10) or Data Science (20) earning > 120,000
SELECT emp_id, first_name, last_name, dept_id, salary
FROM employees
WHERE dept_id IN (10, 20)
  AND salary > 120000;

-- 4. BETWEEN is inclusive on both ends [low, high]
SELECT emp_id, first_name, hire_date, salary
FROM employees
WHERE salary BETWEEN 90000 AND 140000
ORDER BY salary DESC, first_name ASC;

-- 5. Pattern matching with LIKE (% = 0+ chars, _ = exactly 1 char)
--    Find employees whose first name starts with 'A' or has 'a' as the 2nd letter
SELECT emp_id, first_name, last_name, email
FROM employees
WHERE first_name LIKE 'A%'
   OR first_name LIKE '_a%';

-- 6. Proper NULL handling (IS NULL / IS NOT NULL / COALESCE)
--    WRONG: WHERE commission_pct = NULL
--    RIGHT:
SELECT
    emp_id,
    first_name,
    salary,
    commission_pct,
    COALESCE(commission_pct, 0) AS safe_commission,
    salary + (salary * COALESCE(commission_pct, 0)) AS total_compensation
FROM employees;

-- 7. Employees not assigned to any department
SELECT emp_id, first_name, last_name, job_title
FROM employees
WHERE dept_id IS NULL;

-- 8. Sorting & Pagination (LIMIT / OFFSET)
--    Top 3 highest-paid employees (note: LIMIT skips ties; see Module 05 for DENSE_RANK)
SELECT emp_id, first_name, last_name, salary
FROM employees
ORDER BY salary DESC, emp_id ASC
LIMIT 3;

--    Get the 2nd highest salary using LIMIT OFFSET (breaks on ties — use DISTINCT!)
SELECT DISTINCT salary AS second_highest_salary
FROM employees
ORDER BY salary DESC
LIMIT 1 OFFSET 1;

-- 9. Conditional logic with CASE WHEN
SELECT
    emp_id,
    first_name,
    salary,
    CASE
        WHEN salary >= 170000 THEN 'Executive'
        WHEN salary >= 120000 THEN 'Senior'
        WHEN salary >= 90000  THEN 'Mid-Level'
        ELSE 'Junior'
    END AS salary_band
FROM employees
ORDER BY salary DESC;

-- 10. Common String & Date Functions (MySQL)
SELECT
    order_id,
    order_date,
    YEAR(order_date)                      AS order_year,
    MONTH(order_date)                     AS order_month,
    DATE_FORMAT(order_date, '%Y-%m')      AS year_month,
    DATEDIFF('2024-07-01', order_date)    AS days_since_order,
    UPPER(status)                         AS status_upper
FROM orders
WHERE order_date >= '2024-03-01'
  AND order_date <  '2024-06-01'
ORDER BY order_date;

-- 11. DML Safe Practice inside a Transaction (non-destructive demo)
START TRANSACTION;

INSERT INTO departments (dept_id, dept_name, location, budget)
VALUES (70, 'Security', 'Bengaluru', 400000.00);

UPDATE departments
SET budget = budget * 1.10
WHERE dept_id = 70;

SELECT * FROM departments WHERE dept_id = 70;

-- Undo demo changes so seed state stays clean
ROLLBACK;
