-- ============================================================================
-- Module 06: Views, Indexes, Procedures, Functions, Triggers & Transactions
-- Dialect: MySQL 8.0+
-- ============================================================================

USE placement_sql;

-- ----------------------------------------------------------------------------
-- 1. VIEW: Encapsulate employee directory with department & manager details
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_employee_directory AS
SELECT
    e.emp_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    e.job_title,
    e.salary,
    COALESCE(d.dept_name, 'Unassigned')    AS dept_name,
    CONCAT(m.first_name, ' ', m.last_name) AS manager_name
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id
LEFT JOIN employees m   ON e.manager_id = m.emp_id;

SELECT * FROM vw_employee_directory ORDER BY emp_id;

-- ----------------------------------------------------------------------------
-- 2. INDEXES: Composite & Covering Index Examples
-- ----------------------------------------------------------------------------
CREATE INDEX idx_orders_cust_status_date
    ON orders (customer_id, status, order_date);

CREATE INDEX idx_emp_dept_salary
    ON employees (dept_id, salary);

-- Show indexes on orders
SHOW INDEX FROM orders;

-- ----------------------------------------------------------------------------
-- 3. USER-DEFINED FUNCTION (UDF): Calculate annual total compensation
-- ----------------------------------------------------------------------------
DROP FUNCTION IF EXISTS fn_total_compensation;

DELIMITER //
CREATE FUNCTION fn_total_compensation(
    p_salary DECIMAL(10, 2),
    p_comm   DECIMAL(4, 2)
)
RETURNS DECIMAL(12, 2)
DETERMINISTIC
BEGIN
    RETURN p_salary + (p_salary * COALESCE(p_comm, 0));
END //
DELIMITER ;

SELECT
    emp_id,
    first_name,
    salary,
    commission_pct,
    fn_total_compensation(salary, commission_pct) AS total_comp
FROM employees
ORDER BY total_comp DESC;

-- ----------------------------------------------------------------------------
-- 4. STORED PROCEDURE: Department Payroll Summary with IN & OUT parameters
-- ----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_dept_payroll_summary;

DELIMITER //
CREATE PROCEDURE sp_dept_payroll_summary(
    IN  p_dept_id       INT,
    OUT p_headcount     INT,
    OUT p_total_payroll DECIMAL(12, 2)
)
BEGIN
    SELECT
        COUNT(*),
        COALESCE(SUM(salary), 0)
    INTO p_headcount, p_total_payroll
    FROM employees
    WHERE dept_id = p_dept_id;
END //
DELIMITER ;

CALL sp_dept_payroll_summary(10, @cnt, @payroll);
SELECT @cnt AS engineering_headcount, @payroll AS engineering_payroll;

-- ----------------------------------------------------------------------------
-- 5. TRIGGER: Audit Log whenever an employee's salary changes
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS salary_audit_log (
    audit_id   INT AUTO_INCREMENT PRIMARY KEY,
    emp_id     INT NOT NULL,
    old_salary DECIMAL(10, 2) NOT NULL,
    new_salary DECIMAL(10, 2) NOT NULL,
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DROP TRIGGER IF EXISTS trg_audit_salary_update;

DELIMITER //
CREATE TRIGGER trg_audit_salary_update
AFTER UPDATE ON employees
FOR EACH ROW
BEGIN
    IF OLD.salary <> NEW.salary THEN
        INSERT INTO salary_audit_log (emp_id, old_salary, new_salary)
        VALUES (NEW.emp_id, OLD.salary, NEW.salary);
    END IF;
END //
DELIMITER ;

-- ----------------------------------------------------------------------------
-- 6. TRANSACTION WITH SAVEPOINT & ROLLBACK DEMO
-- ----------------------------------------------------------------------------
START TRANSACTION;

INSERT INTO departments (dept_id, dept_name, location, budget)
VALUES (80, 'DevOps', 'Bengaluru', 500000.00);

SAVEPOINT sp_after_dept_insert;

UPDATE departments
SET budget = 999999.00
WHERE dept_id = 80;

-- Roll back only the budget update, keeping the savepoint state
ROLLBACK TO SAVEPOINT sp_after_dept_insert;

-- Roll back entire transaction so seed data remains unchanged
ROLLBACK;
