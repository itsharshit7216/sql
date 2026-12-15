-- ============================================================================
-- Setup Verification Script
-- ============================================================================
USE placement_sql;

SELECT 'departments'       AS table_name, COUNT(*) AS row_count FROM departments
UNION ALL SELECT 'employees',         COUNT(*) FROM employees
UNION ALL SELECT 'salary_history',    COUNT(*) FROM salary_history
UNION ALL SELECT 'projects',          COUNT(*) FROM projects
UNION ALL SELECT 'employee_projects', COUNT(*) FROM employee_projects
UNION ALL SELECT 'customers',         COUNT(*) FROM customers
UNION ALL SELECT 'products',          COUNT(*) FROM products
UNION ALL SELECT 'orders',            COUNT(*) FROM orders
UNION ALL SELECT 'order_items',       COUNT(*) FROM order_items
UNION ALL SELECT 'user_logins',       COUNT(*) FROM user_logins
UNION ALL SELECT 'raw_leads',         COUNT(*) FROM raw_leads;
