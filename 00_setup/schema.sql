-- ============================================================================
-- Placement SQL Complete Database Schema (MySQL 8.0+)
-- ============================================================================
-- Run this script first to create the `placement_sql` database and all tables
-- used across Modules 01 through 08.
-- ============================================================================

DROP DATABASE IF EXISTS placement_sql;
CREATE DATABASE placement_sql
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE placement_sql;

-- ----------------------------------------------------------------------------
-- 1. HR & Organization Tables
-- ----------------------------------------------------------------------------
CREATE TABLE departments (
    dept_id   INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL UNIQUE,
    location  VARCHAR(50) NOT NULL,
    budget    DECIMAL(12, 2) NOT NULL CHECK (budget >= 0)
) ENGINE=InnoDB;

CREATE TABLE employees (
    emp_id         INT PRIMARY KEY,
    first_name     VARCHAR(40) NOT NULL,
    last_name      VARCHAR(40) NOT NULL,
    email          VARCHAR(100) NOT NULL UNIQUE,
    hire_date      DATE NOT NULL,
    job_title      VARCHAR(60) NOT NULL,
    salary         DECIMAL(10, 2) NOT NULL CHECK (salary > 0),
    commission_pct DECIMAL(4, 2) NULL,
    manager_id     INT NULL,
    dept_id        INT NULL,
    CONSTRAINT fk_emp_manager FOREIGN KEY (manager_id) REFERENCES employees(emp_id),
    CONSTRAINT fk_emp_dept    FOREIGN KEY (dept_id)    REFERENCES departments(dept_id)
) ENGINE=InnoDB;

CREATE TABLE salary_history (
    history_id     INT PRIMARY KEY,
    emp_id         INT NOT NULL,
    effective_date DATE NOT NULL,
    salary         DECIMAL(10, 2) NOT NULL CHECK (salary > 0),
    CONSTRAINT fk_sal_emp FOREIGN KEY (emp_id) REFERENCES employees(emp_id)
) ENGINE=InnoDB;

CREATE TABLE projects (
    project_id   INT PRIMARY KEY,
    project_name VARCHAR(80) NOT NULL,
    dept_id      INT NOT NULL,
    start_date   DATE NOT NULL,
    end_date     DATE NULL,
    budget       DECIMAL(12, 2) NOT NULL CHECK (budget >= 0),
    CONSTRAINT fk_proj_dept FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
) ENGINE=InnoDB;

CREATE TABLE employee_projects (
    emp_id       INT NOT NULL,
    project_id   INT NOT NULL,
    role         VARCHAR(50) NOT NULL,
    hours_worked INT NOT NULL DEFAULT 0 CHECK (hours_worked >= 0),
    PRIMARY KEY (emp_id, project_id),
    CONSTRAINT fk_ep_emp  FOREIGN KEY (emp_id)     REFERENCES employees(emp_id),
    CONSTRAINT fk_ep_proj FOREIGN KEY (project_id) REFERENCES projects(project_id)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 2. E-Commerce & Analytics Tables
-- ----------------------------------------------------------------------------
CREATE TABLE customers (
    customer_id   INT PRIMARY KEY,
    customer_name VARCHAR(80) NOT NULL,
    email         VARCHAR(100) NOT NULL UNIQUE,
    city          VARCHAR(50) NOT NULL,
    country       VARCHAR(50) NOT NULL,
    signup_date   DATE NOT NULL
) ENGINE=InnoDB;

CREATE TABLE products (
    product_id   INT PRIMARY KEY,
    product_name VARCHAR(80) NOT NULL,
    category     VARCHAR(50) NOT NULL,
    unit_price   DECIMAL(10, 2) NOT NULL CHECK (unit_price > 0)
) ENGINE=InnoDB;

CREATE TABLE orders (
    order_id     INT PRIMARY KEY,
    customer_id  INT NOT NULL,
    order_date   DATE NOT NULL,
    status       ENUM('COMPLETED', 'PENDING', 'CANCELLED', 'RETURNED') NOT NULL,
    total_amount DECIMAL(12, 2) NOT NULL CHECK (total_amount >= 0),
    CONSTRAINT fk_ord_cust FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
) ENGINE=InnoDB;

CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY,
    order_id      INT NOT NULL,
    product_id    INT NOT NULL,
    quantity      INT NOT NULL CHECK (quantity > 0),
    unit_price    DECIMAL(10, 2) NOT NULL CHECK (unit_price > 0),
    CONSTRAINT fk_oi_order   FOREIGN KEY (order_id)   REFERENCES orders(order_id),
    CONSTRAINT fk_oi_product FOREIGN KEY (product_id) REFERENCES products(product_id)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 3. Engagement & Data Cleaning Tables (Streaks, Retention, Deduplication)
-- ----------------------------------------------------------------------------
CREATE TABLE user_logins (
    login_id   INT PRIMARY KEY,
    user_id    INT NOT NULL,
    login_date DATE NOT NULL,
    CONSTRAINT fk_login_cust FOREIGN KEY (user_id) REFERENCES customers(customer_id)
) ENGINE=InnoDB;

CREATE TABLE raw_leads (
    lead_id    INT PRIMARY KEY,
    email      VARCHAR(100) NOT NULL,
    full_name  VARCHAR(80) NOT NULL,
    source     VARCHAR(40) NOT NULL,
    created_at DATETIME NOT NULL
) ENGINE=InnoDB;
