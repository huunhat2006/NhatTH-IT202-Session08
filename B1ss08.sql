CREATE DATABASE IF NOT EXISTS b1ss8;
USE b1ss8;

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(10) NOT NULL UNIQUE
);

CREATE TABLE categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(255) NOT NULL UNIQUE
);

CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(255) NOT NULL UNIQUE,
    price DECIMAL(10,2) NOT NULL CHECK (price > 0),
    category_id INT NOT NULL,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    status ENUM('Pending', 'Completed', 'Cancelled') DEFAULT 'Pending',
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT NOT NULL CHECK (quantity > 0),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO categories (category_name) VALUES ('Electronics'), ('Clothing'), ('Home & Garden');

INSERT INTO products (product_name, price, category_id) VALUES 
('Laptop', 1500.00, 1), ('Smartphone', 800.00, 1), ('Tablet', 400.00, 1),
('T-Shirt', 20.00, 2), ('Jeans', 50.00, 2), ('Jacket', 100.00, 2),
('Sofa', 1200.00, 3), ('Lamp', 45.00, 3);

INSERT INTO customers (customer_name, email, phone) VALUES 
('Alice', 'alice@gmail.com', '0912345678'), 
('Bob', 'bob@gmail.com', '0987654321'), 
('Charlie', 'charlie@gmail.com', '0900112233');

INSERT INTO orders (customer_id, status) VALUES (1, 'Completed'), (1, 'Pending'), (2, 'Completed'), (3, 'Cancelled');

INSERT INTO order_items (order_id, product_id, quantity) VALUES (1, 1, 1), (1, 2, 2), (2, 4, 5), (3, 7, 1);

-- PHẦN A
SELECT * FROM categories;

SELECT * FROM orders WHERE status = 'Completed';

SELECT * FROM products ORDER BY price DESC;

SELECT * FROM products ORDER BY price DESC LIMIT 5 OFFSET 2;

-- PHẦN B
SELECT p.product_name, c.category_name 
FROM products p 
JOIN categories c ON p.category_id = c.category_id;

SELECT o.order_id, o.order_date, c.customer_name, o.status 
FROM orders o 
JOIN customers c ON o.customer_id = c.customer_id;

SELECT order_id, SUM(quantity) AS total_quantity 
FROM order_items 
GROUP BY order_id;

SELECT c.customer_name, COUNT(o.order_id) AS order_count 
FROM customers c 
LEFT JOIN orders o ON c.customer_id = o.customer_id 
GROUP BY c.customer_id, c.customer_name;

SELECT c.customer_name, COUNT(o.order_id) AS order_count 
FROM customers c 
JOIN orders o ON c.customer_id = o.customer_id 
GROUP BY c.customer_id, c.customer_name 
HAVING order_count >= 2;

SELECT c.category_name, AVG(p.price), MIN(p.price), MAX(p.price) 
FROM categories c 
JOIN products p ON c.category_id = p.category_id 
GROUP BY c.category_id, c.category_name;

-- PHẦN C
SELECT * FROM products 
WHERE price > (SELECT AVG(price) FROM products);

SELECT * FROM customers 
WHERE customer_id IN (SELECT DISTINCT customer_id FROM orders);

SELECT * FROM orders 
WHERE order_id = (
    SELECT order_id 
    FROM order_items 
    GROUP BY order_id 
    ORDER BY SUM(quantity) DESC 
    LIMIT 1
);

SELECT customer_name 
FROM customers 
WHERE customer_id IN (
    SELECT o.customer_id 
    FROM orders o 
    JOIN order_items oi ON o.order_id = oi.order_id 
    WHERE oi.product_id IN (
        SELECT product_id FROM products WHERE category_id = (
            SELECT category_id FROM products GROUP BY category_id ORDER BY AVG(price) DESC LIMIT 1
        )
    )
);

SELECT customer_name, total_bought 
FROM (
    SELECT c.customer_name, SUM(oi.quantity) AS total_bought 
    FROM customers c 
    JOIN orders o ON c.customer_id = o.customer_id 
    JOIN order_items oi ON o.order_id = oi.order_id 
    GROUP BY c.customer_id, c.customer_name
) AS customer_stats;

SELECT * FROM products 
WHERE price = (SELECT MAX(price) FROM products);