-- ============================================================================
-- Module 07: Query Optimization, EXPLAIN, SARGability & Pagination
-- Dialect: MySQL 8.0+
-- ============================================================================

USE placement_sql;

-- Ensure helpful indexes exist for EXPLAIN demonstrations
-- (If already created in Module 06, skip or inspect with SHOW INDEX)
-- CREATE INDEX idx_orders_date_status ON orders (order_date, status);

-- ----------------------------------------------------------------------------
-- 1. SARGable Date Filtering
-- ----------------------------------------------------------------------------
-- BAD: Function on indexed column prevents B-Tree range scan
EXPLAIN
SELECT order_id, customer_id, order_date, total_amount
FROM orders
WHERE YEAR(order_date) = 2024 AND MONTH(order_date) = 3;

-- GOOD: Half-open date interval allows index range scan
EXPLAIN
SELECT order_id, customer_id, order_date, total_amount
FROM orders
WHERE order_date >= '2024-03-01'
  AND order_date <  '2024-04-01';

-- ----------------------------------------------------------------------------
-- 2. SARGable Arithmetic Filtering
-- ----------------------------------------------------------------------------
-- BAD: Arithmetic on column
SELECT emp_id, first_name, salary
FROM employees
WHERE salary * 1.15 > 160000;

-- GOOD: Isolate column on the left side
SELECT emp_id, first_name, salary
FROM employees
WHERE salary > 160000 / 1.15;

-- ----------------------------------------------------------------------------
-- 3. Avoiding SELECT * (Covering Index Friendly)
-- ----------------------------------------------------------------------------
-- BAD: Forces reading unnecessary wide columns + prevents covering index scan
-- SELECT * FROM orders WHERE customer_id = 1001 AND status = 'COMPLETED';

-- GOOD: Project only needed columns (matches idx_orders_cust_status_date!)
EXPLAIN
SELECT customer_id, status, order_date
FROM orders
WHERE customer_id = 1001
  AND status = 'COMPLETED';

-- ----------------------------------------------------------------------------
-- 4. EXISTS vs IN / JOIN for Semi-Join Existence Checks
-- ----------------------------------------------------------------------------
-- Goal: Customers who have placed at least one COMPLETED order
-- Avoid DISTINCT + JOIN when you don't need columns from `orders`:
SELECT c.customer_id, c.customer_name
FROM customers c
WHERE EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.customer_id = c.customer_id
      AND o.status = 'COMPLETED'
);

-- ----------------------------------------------------------------------------
-- 5. Keyset (Seek) Pagination vs Deep OFFSET
-- ----------------------------------------------------------------------------
-- BAD on large tables (scans & discards offset rows):
SELECT order_id, customer_id, order_date, total_amount
FROM orders
ORDER BY order_id
LIMIT 5 OFFSET 5;

-- GOOD (Seek directly from the last seen primary key):
SELECT order_id, customer_id, order_date, total_amount
FROM orders
WHERE order_id > 5005
ORDER BY order_id
LIMIT 5;

-- ----------------------------------------------------------------------------
-- 6. Inspecting Actual Execution Plan & Timing (MySQL 8.0.18+)
-- ----------------------------------------------------------------------------
EXPLAIN ANALYZE
SELECT e.dept_id, COUNT(*) AS cnt, AVG(e.salary) AS avg_sal
FROM employees e
WHERE e.salary >= 90000
GROUP BY e.dept_id;
