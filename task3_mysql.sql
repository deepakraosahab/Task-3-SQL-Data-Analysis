-- DATA ANALYST INTERNSHIP | TASK 3: SQL FOR DATA ANALYSIS
-- Database: MySQL 8.0+
-- Dataset: Small, self-contained sample E-commerce database
-- Run this complete file in MySQL Workbench (or MySQL CLI).

CREATE DATABASE IF NOT EXISTS ecommerce_task3;
USE ecommerce_task3;

-- Reset tables so the script can be re-run safely.
DROP VIEW IF EXISTS customer_order_summary;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

-- 1. CREATE TABLES
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(60),
    email VARCHAR(120) UNIQUE
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(60),
    price DECIMAL(10,2) NOT NULL,
    stock INT NOT NULL DEFAULT 0
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE NOT NULL,
    status VARCHAR(30) NOT NULL,
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_items_order
        FOREIGN KEY (order_id) REFERENCES orders(order_id),
    CONSTRAINT fk_items_product
        FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- 2. INSERT SAMPLE DATA
INSERT INTO customers VALUES
(1, 'Aarav Sharma', 'Delhi', 'aarav@example.com'),
(2, 'Diya Verma', 'Mumbai', 'diya@example.com'),
(3, 'Kabir Singh', 'Jaipur', 'kabir@example.com'),
(4, 'Meera Patel', 'Ahmedabad', 'meera@example.com'),
(5, 'Rohan Gupta', 'Pune', 'rohan@example.com');

INSERT INTO products VALUES
(101, 'Laptop', 'Electronics', 55000.00, 12),
(102, 'Wireless Mouse', 'Electronics', 800.00, 50),
(103, 'Office Chair', 'Furniture', 6500.00, 20),
(104, 'Notebook Pack', 'Stationery', 250.00, 100),
(105, 'Water Bottle', 'Accessories', 500.00, 40);

INSERT INTO orders VALUES
(1001, 1, '2026-01-05', 'Delivered'),
(1002, 2, '2026-01-08', 'Delivered'),
(1003, 1, '2026-02-10', 'Shipped'),
(1004, 3, '2026-02-15', 'Delivered'),
(1005, 4, '2026-03-01', 'Pending');

INSERT INTO order_items VALUES
(1, 1001, 101, 1, 55000.00),
(2, 1001, 102, 2, 800.00),
(3, 1002, 103, 1, 6500.00),
(4, 1002, 104, 4, 250.00),
(5, 1003, 102, 1, 800.00),
(6, 1003, 105, 2, 500.00),
(7, 1004, 104, 10, 250.00),
(8, 1005, 103, 2, 6500.00);

-- 3. BASIC QUERIES: SELECT, WHERE, ORDER BY
-- Q1: Display all customers.
SELECT * FROM customers;

-- Q2: Products costing more than Rs. 1,000, highest price first.
SELECT product_id, product_name, price
FROM products
WHERE price > 1000
ORDER BY price DESC;

-- 4. GROUP BY AND AGGREGATE FUNCTIONS
-- Q3: Number of orders by status.
SELECT status, COUNT(*) AS total_orders
FROM orders
GROUP BY status
ORDER BY total_orders DESC;

-- Q4: Revenue by product category.
SELECT p.category,
       SUM(oi.quantity * oi.unit_price) AS category_revenue
FROM order_items oi
INNER JOIN products p ON p.product_id = oi.product_id
GROUP BY p.category
ORDER BY category_revenue DESC;

-- Q5: Average product price.
SELECT AVG(price) AS average_product_price
FROM products;

-- 5. JOINS
-- Q6: INNER JOIN - show orders with the customer who placed them.
SELECT o.order_id, c.customer_name, o.order_date, o.status
FROM orders o
INNER JOIN customers c ON c.customer_id = o.customer_id
ORDER BY o.order_id;

-- Q7: LEFT JOIN - include customers even if they have no orders.
SELECT c.customer_id, c.customer_name, o.order_id
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
ORDER BY c.customer_id, o.order_id;

-- Q8: RIGHT JOIN - include all customers, including those without orders.
-- Here customers is on the right, so every customer is retained.
SELECT c.customer_id, c.customer_name, o.order_id
FROM orders o
RIGHT JOIN customers c ON c.customer_id = o.customer_id
ORDER BY c.customer_id, o.order_id;

-- 6. SUBQUERIES
-- Q9: Products priced above the overall average product price.
SELECT product_name, price
FROM products
WHERE price > (SELECT AVG(price) FROM products)
ORDER BY price DESC;

-- Q10: Customers who have placed at least one order.
SELECT customer_name
FROM customers
WHERE customer_id IN (
    SELECT customer_id
    FROM orders
    WHERE customer_id IS NOT NULL
);

-- 7. REVENUE ANALYSIS
-- Q11: Total revenue from all order items in this sample.
SELECT SUM(quantity * unit_price) AS total_revenue
FROM order_items;

-- Q12: Revenue per customer (customers with no orders show zero).
SELECT c.customer_id,
       c.customer_name,
       COALESCE(SUM(oi.quantity * oi.unit_price), 0) AS customer_revenue
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
LEFT JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY c.customer_id, c.customer_name
ORDER BY customer_revenue DESC;

-- Average revenue per purchasing user (ARPU):
-- total revenue divided by distinct customers who made an order.
SELECT
    SUM(oi.quantity * oi.unit_price) /
    NULLIF(COUNT(DISTINCT o.customer_id), 0) AS average_revenue_per_user
FROM orders o
INNER JOIN order_items oi ON oi.order_id = o.order_id;

-- 8. VIEW FOR ANALYSIS
CREATE VIEW customer_order_summary AS
SELECT c.customer_id,
       c.customer_name,
       COUNT(DISTINCT o.order_id) AS total_orders,
       COALESCE(SUM(oi.quantity * oi.unit_price), 0) AS total_spent
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
LEFT JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY c.customer_id, c.customer_name;

-- Q13: Read the analysis view.
SELECT * FROM customer_order_summary
ORDER BY total_spent DESC;

-- 9. INDEXES FOR QUERY OPTIMIZATION
CREATE INDEX idx_orders_customer_id ON orders(customer_id);
CREATE INDEX idx_orders_order_date ON orders(order_date);
CREATE INDEX idx_products_category ON products(category);

-- Q14: Inspect the query plan; MySQL chooses whether an index is useful.
EXPLAIN
SELECT order_id, order_date, status
FROM orders
WHERE customer_id = 1;

-- 10. OPTIONAL NULL-HANDLING EXAMPLE
SELECT customer_id,
       customer_name,
       COALESCE(city, 'Unknown') AS city_name
FROM customers;
