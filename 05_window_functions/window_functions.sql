-- ============================================================================
-- Module 05: Window Functions — Ranking, Value, Running Totals & Moving Avg
-- Dialect: MySQL 8.0+
-- ============================================================================

USE placement_sql;

-- 1. ROW_NUMBER vs RANK vs DENSE_RANK on tied salaries
SELECT
    emp_id,
    first_name,
    dept_id,
    salary,
    ROW_NUMBER() OVER (ORDER BY salary DESC, emp_id ASC) AS row_num,
    RANK()       OVER (ORDER BY salary DESC)             AS rnk,
    DENSE_RANK() OVER (ORDER BY salary DESC)             AS dense_rnk
FROM employees;

-- 2. Top 2 highest-paid employees per department (handles ties with DENSE_RANK)
WITH ranked_emp AS (
    SELECT
        e.emp_id,
        CONCAT(e.first_name, ' ', e.last_name) AS full_name,
        d.dept_name,
        e.salary,
        DENSE_RANK() OVER (PARTITION BY e.dept_id ORDER BY e.salary DESC) AS dept_rank
    FROM employees e
    INNER JOIN departments d ON e.dept_id = d.dept_id
)
SELECT dept_name, emp_id, full_name, salary, dept_rank
FROM ranked_emp
WHERE dept_rank <= 2
ORDER BY dept_name, dept_rank, emp_id;

-- 3. NTILE(4): Divide employees into 4 salary quartiles
SELECT
    emp_id,
    first_name,
    salary,
    NTILE(4) OVER (ORDER BY salary DESC) AS salary_quartile
FROM employees;

-- 4. LAG & LEAD: Employee salary progression & raise percentage
SELECT
    sh.emp_id,
    e.first_name,
    sh.effective_date,
    sh.salary AS current_salary,
    LAG(sh.salary) OVER (PARTITION BY sh.emp_id ORDER BY sh.effective_date) AS prev_salary,
    sh.salary - LAG(sh.salary) OVER (PARTITION BY sh.emp_id ORDER BY sh.effective_date) AS hike_amount,
    ROUND(
        (sh.salary - LAG(sh.salary) OVER (PARTITION BY sh.emp_id ORDER BY sh.effective_date))
        * 100.0
        / LAG(sh.salary) OVER (PARTITION BY sh.emp_id ORDER BY sh.effective_date),
        2
    ) AS hike_pct
FROM salary_history sh
INNER JOIN employees e ON sh.emp_id = e.emp_id
ORDER BY sh.emp_id, sh.effective_date;

-- 5. Running Total & Cumulative Share of Completed Revenue
SELECT
    order_id,
    order_date,
    total_amount,
    SUM(total_amount) OVER (
        ORDER BY order_date, order_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_revenue,
    ROUND(
        total_amount * 100.0 / SUM(total_amount) OVER (),
        2
    ) AS pct_of_total_revenue
FROM orders
WHERE status = 'COMPLETED'
ORDER BY order_date, order_id;

-- 6. 3-Order Moving Average per Customer (or Global Orders)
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
    ) AS moving_avg_3_orders
FROM orders
WHERE status = 'COMPLETED'
ORDER BY order_date, order_id;

-- 7. FIRST_VALUE & LAST_VALUE (Demonstrating the Frame Clause!)
--    Compare each employee's salary against the highest & lowest earner in their dept
SELECT
    emp_id,
    first_name,
    dept_id,
    salary,
    FIRST_VALUE(first_name) OVER (
        PARTITION BY dept_id
        ORDER BY salary DESC, emp_id ASC
    ) AS top_earner_in_dept,
    LAST_VALUE(first_name) OVER (
        PARTITION BY dept_id
        ORDER BY salary DESC, emp_id ASC
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS lowest_earner_in_dept
FROM employees
WHERE dept_id IS NOT NULL
ORDER BY dept_id, salary DESC;

-- 8. Named WINDOW Clause (reduces repetition when reusing the same window spec)
SELECT
    emp_id,
    first_name,
    dept_id,
    salary,
    ROUND(AVG(salary) OVER w_dept, 2) AS dept_avg,
    salary - ROUND(AVG(salary) OVER w_dept, 2) AS diff_from_dept_avg,
    DENSE_RANK() OVER (w_dept ORDER BY salary DESC) AS rank_in_dept
FROM employees
WHERE dept_id IS NOT NULL
WINDOW w_dept AS (PARTITION BY dept_id);
