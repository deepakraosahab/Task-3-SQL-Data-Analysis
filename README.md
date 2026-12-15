# Task 3: SQL for Data Analysis (MySQL)

## Project overview
This project uses a small sample e-commerce database to demonstrate SQL analysis with MySQL 8.0+.

## Files
- `task3_mysql.sql` — creates the database and tables, inserts sample data, and runs analysis queries.
- `README.md` — project description, run instructions, and interview answers.
- `expected_results.txt` — key results you can compare with your MySQL output.

## Requirements
- MySQL Server 8.0 or later
- MySQL Workbench (recommended) or MySQL command-line client

## How to run
1. Open MySQL Workbench and connect to your local MySQL server.
2. Open `task3_mysql.sql`.
3. Execute the complete script using the lightning-bolt **Execute** button.
4. In the Schemas panel, refresh and select `ecommerce_task3`.
5. Run individual SELECT statements again if you want each result set displayed separately.
6. Take screenshots of the result grids and the `EXPLAIN` output for your submission.

The script creates a self-contained sample dataset, so no separate dataset download is required. It drops and recreates its project tables when re-run.

## Analysis covered
- `SELECT`, `WHERE`, `ORDER BY`, `GROUP BY`
- `INNER JOIN`, `LEFT JOIN`, `RIGHT JOIN`
- Scalar and `IN` subqueries
- `COUNT`, `SUM`, `AVG`, `COALESCE`
- Revenue by category and customer; average revenue per purchasing user
- A customer analysis view
- Index creation and `EXPLAIN`

## Interview questions and answers

### 1. What is the difference between WHERE and HAVING?
`WHERE` filters individual rows before grouping. `HAVING` filters groups after `GROUP BY` and can use aggregate conditions such as `HAVING COUNT(*) > 1`.

### 2. What are the different types of joins?
- `INNER JOIN`: returns rows with matching values in both tables.
- `LEFT JOIN`: returns every row from the left table and matching rows from the right; unmatched right-side values are `NULL`.
- `RIGHT JOIN`: returns every row from the right table and matching rows from the left.
- `CROSS JOIN`: returns the Cartesian product of the two tables.
- `FULL OUTER JOIN`: returns matched and unmatched rows from both sides; MySQL does not provide a native `FULL OUTER JOIN` keyword, but it can be emulated with `UNION` of left and right joins.

### 3. How do you calculate average revenue per user in SQL?
Divide total revenue by the number of distinct purchasing users. In this project:
`SUM(quantity * unit_price) / COUNT(DISTINCT customer_id)`.
`NULLIF` is used to avoid division by zero. This definition is average revenue per purchasing user (not necessarily all registered users).

### 4. What are subqueries?
A subquery is a query nested inside another SQL query. It can provide a value or a set of values to the outer query. The project uses subqueries to find products priced above the average and customers who have placed orders.

### 5. How do you optimize a SQL query?
Select only required columns, filter rows early, index columns used often in joins and filters, avoid unnecessary work, and inspect the execution plan with `EXPLAIN`. Indexes should be chosen based on real query patterns because they also add storage and write overhead.

### 6. What is a view in SQL?
A view is a named query that can be used like a virtual table. The `customer_order_summary` view presents order counts and customer spending without storing a separate copy of the result.

### 7. How would you handle NULL values in SQL?
Use `IS NULL` / `IS NOT NULL` to test for missing values, and functions such as `COALESCE()` to provide a fallback value. Avoid comparing NULL with `=` because SQL uses `IS NULL`.

## Submission checklist
- [ ] Run `task3_mysql.sql` successfully in MySQL.
- [ ] Capture screenshots of query outputs in MySQL Workbench.
- [ ] Include this SQL file, README, and screenshots in a new GitHub repository.
- [ ] Submit the GitHub repository URL using the internship submission link.

**Note:** Screenshots are intentionally not fabricated. Capture them from your own MySQL Workbench run so they show genuine execution results.
