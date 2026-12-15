# 00 — Database Setup & Schema Overview

All practice queries and placement problems in this repository run against a unified **`placement_sql`** database (MySQL 8.0+).

## Setup Instructions

```bash
# 1. Create database and tables
mysql -u root -p < 00_setup/schema.sql

# 2. Load sample dataset
mysql -u root -p < 00_setup/seed_data.sql

# 3. Verify row counts
mysql -u root -p < 00_setup/verify_setup.sql
```

> **Using MySQL Workbench / DBeaver?** Open `schema.sql`, execute all, then open `seed_data.sql` and execute all.

## Entity-Relationship Diagram

```mermaid
erDiagram
    departments ||--o{ employees : "has"
    employees ||--o{ employees : "manages"
    employees ||--o{ salary_history : "tracks"
    departments ||--o{ projects : "owns"
    employees ||--o{ employee_projects : "assigned"
    projects ||--o{ employee_projects : "staffed_by"
    customers ||--o{ orders : "places"
    orders ||--o{ order_items : "contains"
    products ||--o{ order_items : "included_in"
    customers ||--o{ user_logins : "logs_in"

    departments {
        int dept_id PK
        varchar dept_name UK
        varchar location
        decimal budget
    }
    employees {
        int emp_id PK
        varchar first_name
        varchar last_name
        varchar email UK
        date hire_date
        varchar job_title
        decimal salary
        decimal commission_pct
        int manager_id FK
        int dept_id FK
    }
    customers {
        int customer_id PK
        varchar customer_name
        varchar email UK
        varchar city
        varchar country
        date signup_date
    }
    orders {
        int order_id PK
        int customer_id FK
        date order_date
        enum status
        decimal total_amount
    }
```

## Built-in Interview Edge Cases in the Seed Data

| Edge Case | Where in Seed Data | Why It Matters |
|---|---|---|
| `NULL` foreign key | Employee `117` (`dept_id IS NULL`) | Demonstrates `LEFT JOIN` vs `INNER JOIN` and `NOT IN` traps |
| Empty parent table row | Department `60` (`Legal`, 0 employees) | Demonstrates `RIGHT JOIN` / finding departments with no staff |
| `NULL` numeric column | `employees.commission_pct` | Demonstrates `COUNT(*)` vs `COUNT(col)` and `COALESCE` |
| Salary ties | Employees `106` & `107` (`135000`), `108` & `115` (`95000`) | Demonstrates `ROW_NUMBER` vs `RANK` vs `DENSE_RANK` |
| Employee > Manager salary | Employee `116` (`165000`) > Manager `104` (`160000`) | Classic self-join interview question |
| Zero-order customer | Customer `1006` (`Varun Chopra`) | Classic anti-join (`LEFT JOIN ... WHERE NULL` / `NOT EXISTS`) |
| Duplicate same-day logins | `user_logins` (`1001` on `2024-06-01`) | Tests deduplicating before streak calculation |
| Duplicate emails | `raw_leads` (`anita@example.com`, `rohit@example.com`) | Tests row deduplication (`DELETE` + window function) |
