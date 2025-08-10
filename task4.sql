DROP TABLE IF EXISTS order_details;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

-- Create tables
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    country VARCHAR(50)
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    price DECIMAL(10,2)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    total_amount DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_details (
    order_detail_id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

--  Insert sample data
INSERT INTO customers VALUES
(1, 'John', 'Doe', 'USA'),
(2, 'Jane', 'Smith', 'UK'),
(3, 'Amit', 'Kumar', 'India'),
(4, 'Sara', 'Lee', 'USA');

INSERT INTO products VALUES
(101, 'Laptop', 800.00),
(102, 'Phone', 500.00),
(103, 'Headphones', 100.00);

INSERT INTO orders VALUES
(1001, 1, '2025-01-15', 1300.00),
(1002, 2, '2025-01-20', 500.00),
(1003, 3, '2025-02-05', 900.00),
(1004, 4, '2025-02-10', 500.00);

INSERT INTO order_details VALUES
(1, 1001, 101, 1, 800.00),
(2, 1001, 102, 1, 500.00),
(3, 1002, 102, 1, 500.00),
(4, 1003, 101, 1, 800.00),
(5, 1003, 103, 1, 100.00),
(6, 1004, 102, 1, 500.00);

-- QUERIES

-- a. SELECT + WHERE + ORDER BY
SELECT customer_id, first_name, last_name, country
FROM customers
WHERE country = 'USA'
ORDER BY last_name ASC;

-- b. GROUP BY + SUM
SELECT product_id, SUM(quantity * price) AS total_sales
FROM order_details
GROUP BY product_id
ORDER BY total_sales DESC;

-- c. INNER JOIN
SELECT o.order_id, c.first_name, c.last_name, o.order_date
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
ORDER BY o.order_date DESC;

-- d. Subquery (customers who spent more than average)
SELECT customer_id, first_name, last_name
FROM customers
WHERE customer_id IN (
    SELECT customer_id
    FROM orders
    GROUP BY customer_id
    HAVING SUM(total_amount) > (
        SELECT AVG(total_amount) FROM orders
    )
);

-- e. Create View for monthly sales
CREATE VIEW monthly_sales AS
SELECT 
    strftime('%Y-%m', order_date) AS month,  -- For SQLite; use DATE_FORMAT in MySQL
    SUM(total_amount) AS total_sales
FROM orders
GROUP BY month;

-- f. Optimization: Create index
CREATE INDEX idx_country ON customers(country);

-- g. View data from monthly_sales
SELECT * FROM monthly_sales;
