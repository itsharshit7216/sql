-- ============================================================================
-- Placement SQL Seed Dataset (MySQL 8.0+)
-- ============================================================================
-- Designed to demonstrate real interview edge cases:
--   * NULL values in foreign keys and numeric columns (commission_pct, dept_id)
--   * Department with 0 employees (dept_id = 60 Legal)
--   * Employee earning more than their manager (emp_id = 116 > 104)
--   * Tied salaries within & across departments (135000, 95000)
--   * Multi-level manager hierarchy (4 levels deep for recursive CTEs)
--   * Customer with 0 orders (customer_id = 1006)
--   * Duplicate same-day logins & consecutive day login streaks
--   * Duplicate emails in raw_leads for deduplication practice
-- ============================================================================

USE placement_sql;

-- 1. Departments
INSERT INTO departments (dept_id, dept_name, location, budget) VALUES
(10, 'Engineering',  'Bengaluru', 1500000.00),
(20, 'Data Science', 'Hyderabad',  900000.00),
(30, 'Product',      'Bengaluru',  750000.00),
(40, 'Sales',        'Mumbai',     600000.00),
(50, 'HR',           'Pune',       350000.00),
(60, 'Legal',        'Delhi',      250000.00);

-- 2. Employees (ordered top-down so manager_id FK constraints succeed)
INSERT INTO employees (emp_id, first_name, last_name, email, hire_date, job_title, salary, commission_pct, manager_id, dept_id) VALUES
(101, 'Aarav',     'Sharma',   'aarav.sharma@company.com',   '2019-01-15', 'Chief Executive Officer', 250000.00, NULL, NULL, 10),
(102, 'Priya',     'Nair',     'priya.nair@company.com',     '2019-06-01', 'VP Engineering',          180000.00, NULL, 101,  10),
(103, 'Rohan',     'Verma',    'rohan.verma@company.com',    '2020-02-10', 'Head of Data',            175000.00, NULL, 101,  20),
(104, 'Sneha',     'Iyer',     'sneha.iyer@company.com',     '2020-04-20', 'Product Director',        160000.00, NULL, 101,  30),
(105, 'Vikram',    'Patel',    'vikram.patel@company.com',   '2020-08-05', 'Sales Director',          150000.00, 0.15, 101,  40),
(106, 'Ananya',    'Gupta',    'ananya.gupta@company.com',   '2021-01-12', 'Senior Backend Engineer', 135000.00, NULL, 102,  10),
(107, 'Kabir',     'Mehta',    'kabir.mehta@company.com',    '2021-03-18', 'Senior Backend Engineer', 135000.00, NULL, 102,  10),
(108, 'Neha',      'Joshi',    'neha.joshi@company.com',     '2022-05-09', 'Backend Engineer',         95000.00, NULL, 106,  10),
(109, 'Arjun',     'Reddy',    'arjun.reddy@company.com',    '2023-07-01', 'Junior Backend Engineer',  72000.00, NULL, 106,  10),
(110, 'Meera',     'Krishnan', 'meera.krishnan@company.com', '2021-09-15', 'Senior Data Scientist',   140000.00, NULL, 103,  20),
(111, 'Siddharth', 'Rao',      'siddharth.rao@company.com',  '2022-02-01', 'ML Engineer',             115000.00, NULL, 103,  20),
(112, 'Divya',     'Menon',    'divya.menon@company.com',    '2023-01-20', 'Data Analyst',             85000.00, NULL, 110,  20),
(113, 'Karan',     'Malhotra', 'karan.malhotra@company.com', '2021-11-11', 'Senior Sales Exec',        90000.00, 0.12, 105,  40),
(114, 'Pooja',     'Desai',    'pooja.desai@company.com',    '2023-03-01', 'Sales Exec',               75000.00, 0.10, 105,  40),
(115, 'Rahul',     'Saxena',   'rahul.saxena@company.com',   '2021-05-25', 'HR Manager',               95000.00, NULL, 101,  50),
(116, 'Tanvi',     'Kapoor',   'tanvi.kapoor@company.com',   '2022-09-10', 'Principal Product Mgr',   165000.00, NULL, 104,  30),
(117, 'Aditya',    'Bose',     'aditya.bose@company.com',    '2024-01-08', 'External Consultant',      88000.00, NULL, 102,  NULL);

-- 3. Salary History
INSERT INTO salary_history (history_id, emp_id, effective_date, salary) VALUES
(1,  106, '2021-01-12', 110000.00),
(2,  106, '2022-01-12', 122000.00),
(3,  106, '2023-01-12', 135000.00),
(4,  108, '2022-05-09',  80000.00),
(5,  108, '2023-05-09',  88000.00),
(6,  108, '2024-05-09',  95000.00),
(7,  110, '2021-09-15', 120000.00),
(8,  110, '2023-09-15', 140000.00),
(9,  113, '2021-11-11',  75000.00),
(10, 113, '2023-11-11',  90000.00),
(11, 116, '2022-09-10', 145000.00),
(12, 116, '2024-04-01', 165000.00);

-- 4. Projects
INSERT INTO projects (project_id, project_name, dept_id, start_date, end_date, budget) VALUES
(201, 'Core Payment Gateway',   10, '2024-01-10', '2024-09-30', 450000.00),
(202, 'Recommendation Engine',  20, '2024-02-01', NULL,         380000.00),
(203, 'Mobile Checkout Revamp', 30, '2024-03-15', '2024-08-15', 220000.00),
(204, 'Enterprise CRM Rollout', 40, '2024-04-01', NULL,         190000.00),
(205, 'Campus Hiring Portal',   50, '2024-05-01', '2024-11-30', 120000.00),
(206, 'Compliance Audit 2025',  60, '2025-01-01', NULL,          90000.00);

-- 5. Employee-Project Assignments
INSERT INTO employee_projects (emp_id, project_id, role, hours_worked) VALUES
(102, 201, 'Sponsor',       60),
(106, 201, 'Tech Lead',    320),
(107, 201, 'Senior Dev',   290),
(108, 201, 'Developer',    340),
(109, 201, 'Developer',    280),
(106, 202, 'Advisor',       45),
(110, 202, 'Lead Scientist', 310),
(111, 202, 'ML Engineer',  350),
(112, 202, 'Analyst',      220),
(104, 203, 'Sponsor',       40),
(116, 203, 'Product Lead', 260),
(108, 203, 'API Integration', 120),
(105, 204, 'Sponsor',       50),
(113, 204, 'Account Lead', 210),
(114, 204, 'Coordinator',  180),
(115, 205, 'HR Lead',      190);

-- 6. Customers
INSERT INTO customers (customer_id, customer_name, email, city, country, signup_date) VALUES
(1001, 'Riya Sen',       'riya.sen@gmail.com',      'Kolkata',   'India', '2024-01-05'),
(1002, 'Amitabh Roy',    'amitabh.roy@gmail.com',   'Mumbai',    'India', '2024-01-20'),
(1003, 'Ishita Jain',    'ishita.jain@yahoo.com',   'Bengaluru', 'India', '2024-02-11'),
(1004, 'Devansh Kulkarni','devansh.k@outlook.com',  'Pune',      'India', '2024-02-28'),
(1005, 'Nandini Rao',    'nandini.rao@gmail.com',   'Hyderabad', 'India', '2024-03-14'),
(1006, 'Varun Chopra',   'varun.chopra@gmail.com',  'Delhi',     'India', '2024-04-02'),
(1007, 'Sanya Mirza',    'sanya.m@gmail.com',       'Chennai',   'India', '2024-05-19'),
(1008, 'Harshvardhan S', 'harsh.s@gmail.com',       'Jaipur',    'India', '2024-06-08');

-- 7. Products
INSERT INTO products (product_id, product_name, category, unit_price) VALUES
(301, 'Mechanical Keyboard',  'Electronics', 4500.00),
(302, 'Wireless Mouse',       'Electronics', 1800.00),
(303, '27-inch 4K Monitor',   'Electronics', 28000.00),
(304, 'USB-C Hub',            'Accessories', 2200.00),
(305, 'Laptop Stand',         'Accessories', 1500.00),
(306, 'Ergonomic Chair',      'Furniture',   16500.00),
(307, 'Standing Desk',        'Furniture',   24000.00),
(308, 'Noise Cancelling ANC', 'Audio',       12000.00),
(309, 'Webcam 1080p',         'Electronics',  3500.00);

-- 8. Orders (customer 1006 has NO orders)
INSERT INTO orders (order_id, customer_id, order_date, status, total_amount) VALUES
(5001, 1001, '2024-02-10', 'COMPLETED',  6300.00),
(5002, 1001, '2024-03-15', 'COMPLETED', 28000.00),
(5003, 1001, '2024-04-22', 'COMPLETED',  3700.00),
(5004, 1002, '2024-02-18', 'COMPLETED', 16500.00),
(5005, 1002, '2024-04-05', 'CANCELLED', 24000.00),
(5006, 1003, '2024-03-01', 'COMPLETED', 12000.00),
(5007, 1003, '2024-03-28', 'COMPLETED',  6700.00),
(5008, 1004, '2024-03-19', 'COMPLETED', 28000.00),
(5009, 1004, '2024-05-11', 'PENDING',    4500.00),
(5010, 1005, '2024-04-12', 'RETURNED',   1800.00),
(5011, 1005, '2024-05-20', 'COMPLETED', 25500.00),
(5012, 1007, '2024-06-02', 'COMPLETED',  8500.00),
(5013, 1008, '2024-06-15', 'COMPLETED', 18300.00);

-- 9. Order Items
INSERT INTO order_items (order_item_id, order_id, product_id, quantity, unit_price) VALUES
(1,  5001, 301, 1,  4500.00),
(2,  5001, 302, 1,  1800.00),
(3,  5002, 303, 1, 28000.00),
(4,  5003, 304, 1,  2200.00),
(5,  5003, 305, 1,  1500.00),
(6,  5004, 306, 1, 16500.00),
(7,  5005, 307, 1, 24000.00),
(8,  5006, 308, 1, 12000.00),
(9,  5007, 301, 1,  4500.00),
(10, 5007, 304, 1,  2200.00),
(11, 5008, 303, 1, 28000.00),
(12, 5009, 301, 1,  4500.00),
(13, 5010, 302, 1,  1800.00),
(14, 5011, 307, 1, 24000.00),
(15, 5011, 305, 1,  1500.00),
(16, 5012, 301, 1,  4500.00),
(17, 5012, 304, 1,  2200.00),
(18, 5012, 302, 1,  1800.00),
(19, 5013, 306, 1, 16500.00),
(20, 5013, 302, 1,  1800.00);

-- 10. User Logins (includes duplicate same-day logins and multi-day streaks)
INSERT INTO user_logins (login_id, user_id, login_date) VALUES
(1,  1001, '2024-06-01'),
(2,  1001, '2024-06-01'), -- duplicate same-day login
(3,  1001, '2024-06-02'),
(4,  1001, '2024-06-03'),
(5,  1001, '2024-06-04'), -- 4-day streak (Jun 1..4)
(6,  1001, '2024-06-07'),
(7,  1001, '2024-06-08'),
(8,  1002, '2024-06-01'),
(9,  1002, '2024-06-02'),
(10, 1002, '2024-06-05'),
(11, 1003, '2024-06-02'),
(12, 1003, '2024-06-03'),
(13, 1003, '2024-06-04'),
(14, 1003, '2024-06-05'),
(15, 1003, '2024-06-06'), -- 5-day streak (Jun 2..6)
(16, 1004, '2024-06-03'),
(17, 1005, '2024-06-04'),
(18, 1005, '2024-06-05'),
(19, 1005, '2024-06-06'); -- 3-day streak (Jun 4..6)

-- 11. Raw Leads (intentional duplicate emails for deduplication practice)
INSERT INTO raw_leads (lead_id, email, full_name, source, created_at) VALUES
(1, 'anita@example.com',  'Anita Verma',  'LinkedIn', '2024-06-01 09:00:00'),
(2, 'rohit@example.com',  'Rohit Sharma', 'Website',  '2024-06-01 10:30:00'),
(3, 'anita@example.com',  'Anita Verma',  'Webinar',  '2024-06-02 14:15:00'),
(4, 'sneha@example.com',  'Sneha Roy',    'Referral', '2024-06-03 11:00:00'),
(5, 'rohit@example.com',  'Rohit Sharma', 'LinkedIn', '2024-06-04 16:45:00'),
(6, 'anita@example.com',  'Anita Verma',  'Website',  '2024-06-05 08:20:00');
