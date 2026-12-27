-- E-Commerce Order Management System 
CREATE DATABASE ecommerce_management;
USE ecommerce_management;
## Creating Categories table
CREATE TABLE Categories (
    category_id   INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL UNIQUE
);
## Creating Product Table 
CREATE TABLE Products (
    product_id     INT AUTO_INCREMENT PRIMARY KEY,
    name           VARCHAR(100) NOT NULL,
    category_id    INT NOT NULL,
    price          DECIMAL(10,2) NOT NULL CHECK (price > 0),
    stock_quantity INT NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
    added_date     DATE NOT NULL,
    FOREIGN KEY (category_id) REFERENCES Categories(category_id)
);
## Creating Customers Table  
CREATE TABLE Customers (
    customer_id       INT AUTO_INCREMENT PRIMARY KEY,
    name              VARCHAR(100) NOT NULL,
    email             VARCHAR(100) UNIQUE,
    phone_number      VARCHAR(15),
    address           VARCHAR(200),
    registration_date DATE NOT NULL
);
## Creating Orders Table 
CREATE TABLE Orders (
    order_id     INT AUTO_INCREMENT PRIMARY KEY,
    customer_id  INT NOT NULL,
    order_date   DATE NOT NULL,
    total_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
    status       ENUM('Pending','Shipped','Delivered','Cancelled') NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);
## Creating Order_Item Table 
CREATE TABLE Order_Items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id      INT NOT NULL,
    product_id    INT NOT NULL,
    quantity      INT NOT NULL CHECK (quantity > 0),
    subtotal      DECIMAL(12,2) NOT NULL DEFAULT 0,
    FOREIGN KEY (order_id)   REFERENCES Orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);
## Creating Payment Table
CREATE TABLE Payments (
    payment_id     INT AUTO_INCREMENT PRIMARY KEY,
    order_id       INT NOT NULL,
    payment_date   DATE,
    payment_method ENUM('Credit Card','PayPal','UPI') NOT NULL,
    payment_status ENUM('Paid','Pending','Failed') NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE
);
## Creating Shipping Table 
CREATE TABLE Shipping (
    shipping_id     INT AUTO_INCREMENT PRIMARY KEY,
    order_id        INT NOT NULL,
    shipping_date   DATE,
    delivery_date   DATE,
    shipping_status ENUM('Dispatched','In Transit','Delivered') NOT NULL,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE
);
#TASK 1: CRUD - INSERT SAMPLE DATA 
INSERT INTO Categories (category_name) VALUES
('Electronics'), ('Clothing'), ('Books'), ('Home & Kitchen');

INSERT INTO Products (name, category_id, price, stock_quantity, added_date) VALUES
('Laptop',         1, 55000, 50,   '2023-01-10'),
('Smartphone',     1, 25000, 100,  '2023-03-15'),
('Headphones',     1,  2000, 300,  '2023-05-20'),
('T-Shirt',        2,   500, 1000, '2022-11-01'),
('Jeans',          2,  1500, 500,  '2023-02-12'),
('SQL Guide',      3,   600, 800,  '2024-01-05'),
('Mixer Grinder',  4,  3500, 40,   '2024-02-18'),
('Pressure Cooker',4,  2200, 0,    '2024-04-01');   -- out of stock, never ordered

INSERT INTO Customers (name, email, phone_number, address, registration_date) VALUES
('  Aarav Shah  ', 'aarav@example.com', '9000000001', 'Ahmedabad', '2022-05-10'),
('Priya Patel',    'priya@example.com', '9000000002', 'Surat',     '2023-02-14'),
('Rohan Mehta',    NULL,                '9000000003', 'Vadodara',  '2023-08-21'),
('Sneha Iyer ',    'sneha@example.com', '9000000004', 'Mumbai',    '2021-12-01'),
('Karan Singh',    'karan@example.com', '9000000005', 'Delhi',     '2024-03-30'),
('Neha Joshi',     NULL,                '9000000006', 'Pune',      '2024-06-15'); -- no orders

-- Dates are relative to today, so date-based queries always return rows
INSERT INTO Orders (customer_id, order_date, status) VALUES
(1, CURDATE() - INTERVAL 300 DAY, 'Delivered'),
(1, CURDATE() - INTERVAL 150 DAY, 'Delivered'),
(1, CURDATE() - INTERVAL 90 DAY,  'Delivered'),
(1, CURDATE() - INTERVAL 20 DAY,  'Shipped'),
(2, CURDATE() - INTERVAL 120 DAY, 'Delivered'),
(2, CURDATE() - INTERVAL 10 DAY,  'Pending'),
(3, CURDATE() - INTERVAL 60 DAY,  'Delivered'),
(4, CURDATE() - INTERVAL 200 DAY, 'Delivered'),
(4, CURDATE() - INTERVAL 45 DAY,  'Pending'),
(5, CURDATE() - INTERVAL 5 DAY,   'Pending');

INSERT INTO Order_Items (order_id, product_id, quantity) VALUES
(1,1,1), (1,3,2),
(2,4,300),
(3,4,250),
(4,6,220),
(5,2,1), (5,5,2),
(6,3,3),
(7,4,10), (7,6,5),
(8,2,1),
(9,7,1),
(10,5,4);

-- Calculate subtotal for each item
UPDATE Order_Items oi JOIN Products p ON p.product_id = oi.product_id
SET oi.subtotal = oi.quantity * p.price;

-- Calculate total amount for each order
UPDATE Orders o
SET o.total_amount = (SELECT COALESCE(SUM(subtotal), 0) FROM Order_Items oi
                      WHERE oi.order_id = o.order_id);

## Task 1: update stock for the orders placed
UPDATE Products p
JOIN (SELECT product_id, SUM(quantity) AS qty FROM Order_Items GROUP BY product_id) i
  ON p.product_id = i.product_id
SET p.stock_quantity = p.stock_quantity - i.qty;

## Cancel order 9 and return its stock
UPDATE Orders o
JOIN Order_Items oi ON oi.order_id = o.order_id
JOIN Products p ON p.product_id = oi.product_id
SET o.status = 'Cancelled', p.stock_quantity = p.stock_quantity + oi.quantity
WHERE o.order_id = 9 AND o.status <> 'Cancelled';

INSERT INTO Payments (order_id, payment_date, payment_method, payment_status)
SELECT order_id, order_date,
       ELT(1 + MOD(order_id, 3), 'UPI', 'Credit Card', 'PayPal'),
       CASE WHEN order_id = 9  THEN 'Failed'
            WHEN order_id = 10 THEN 'Pending'
            ELSE 'Paid' END
FROM Orders;

-- Orders 6, 9 and 10 are not shipped, so they have no Shipping row
INSERT INTO Shipping (order_id, shipping_date, delivery_date, shipping_status)
SELECT order_id,
       order_date + INTERVAL 1 DAY,
       IF(status = 'Delivered', order_date + INTERVAL (3 + MOD(order_id, 4)) DAY, NULL),
       IF(status = 'Delivered', 'Delivered', 'In Transit')
FROM Orders WHERE status IN ('Shipped','Delivered');

-- Revenue rule used below: only paid orders that are not cancelled
CREATE VIEW Sales AS
SELECT o.order_id, o.customer_id, o.order_date, o.total_amount
FROM Orders o
WHERE o.status <> 'Cancelled'
  AND EXISTS (SELECT 1 FROM Payments p
              WHERE p.order_id = o.order_id AND p.payment_status = 'Paid');

## Manage products & orders (search/update/delete) 
-- search
SELECT * FROM Products WHERE name LIKE '%phone%';   
-- update                
UPDATE Products SET price = 2100 WHERE product_id = 3;           
INSERT INTO Categories (category_name) VALUES ('Toys');
DELETE FROM Categories WHERE category_name = 'Toys';  
-- history & tracking            
SELECT o.*, s.shipping_status                                     
FROM Orders o LEFT JOIN Shipping s ON s.order_id = o.order_id
WHERE o.customer_id = 1 ORDER BY o.order_date;

-- Task 1: delete orders cancelled more than 30 days ago.
-- The schema has no cancellation date, so order_date is used.
-- Child rows are removed automatically (ON DELETE CASCADE).
DELETE FROM Orders
WHERE status = 'Cancelled' AND order_date < CURDATE() - INTERVAL 30 DAY;

-- TASK 2: WHERE, HAVING, LIMIT 
-- Orders placed in the last 6 months
SELECT * FROM Orders WHERE order_date >= CURDATE() - INTERVAL 6 MONTH;
-- Top 5 highest-priced products
SELECT * FROM Products ORDER BY price DESC LIMIT 5;

-- Customers with more than 3 orders
SELECT c.customer_id, c.name, COUNT(*) AS order_count
FROM Customers c JOIN Orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.name
HAVING COUNT(*) > 3;

-- TASK 3: AND, OR, NOT 
-- Pending orders that are already paid
SELECT o.*, p.payment_status
FROM Orders o JOIN Payments p ON p.order_id = o.order_id
WHERE o.status = 'Pending' AND p.payment_status = 'Paid';
-- Products that are NOT out of stock
SELECT * FROM Products WHERE NOT stock_quantity = 0;

-- Registered after 2022 OR purchases above 10,000
SELECT c.*
FROM Customers c
WHERE c.registration_date > '2022-12-31'
   OR (SELECT COALESCE(SUM(s.total_amount), 0) FROM Sales s
       WHERE s.customer_id = c.customer_id) > 10000;

-- TASK 4: ORDER BY, GROUP BY 
-- Products by price, highest first
SELECT * FROM Products ORDER BY price DESC;
-- Number of orders per customer
SELECT c.customer_id, c.name, COUNT(o.order_id) AS order_count
FROM Customers c LEFT JOIN Orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.name
ORDER BY order_count DESC;

-- Revenue per category
SELECT cat.category_name, COALESCE(SUM(x.subtotal), 0) AS revenue
FROM Categories cat
LEFT JOIN (SELECT p.category_id, oi.subtotal
           FROM Order_Items oi
           JOIN Sales s    ON s.order_id = oi.order_id
           JOIN Products p ON p.product_id = oi.product_id) x
       ON x.category_id = cat.category_id
GROUP BY cat.category_id, cat.category_name
ORDER BY revenue DESC;

-- TASK 5: AGGREGATES 
-- Total revenue
SELECT SUM(total_amount) AS total_revenue FROM Sales;

-- Most purchased product (by units)
SELECT p.product_id, p.name, SUM(oi.quantity) AS units_sold
FROM Order_Items oi
JOIN Sales s    ON s.order_id = oi.order_id
JOIN Products p ON p.product_id = oi.product_id
GROUP BY p.product_id, p.name
ORDER BY units_sold DESC LIMIT 1;

-- Average, highest and lowest order value
SELECT ROUND(AVG(total_amount), 2) AS avg_order_value,
       MAX(total_amount) AS max_order,
       MIN(total_amount) AS min_order
FROM Sales;

--  TASK 7: JOINS 
-- INNER JOIN: products with category names
SELECT p.name, cat.category_name
FROM Products p INNER JOIN Categories cat ON cat.category_id = p.category_id;

-- LEFT JOIN: all orders with customer details
SELECT o.order_id, o.order_date, o.status, c.name, c.email, c.phone_number
FROM Orders o LEFT JOIN Customers c ON c.customer_id = o.customer_id;

-- RIGHT JOIN: orders not yet shipped (cancelled ones excluded)
SELECT o.order_id, o.order_date, o.status
FROM Shipping s RIGHT JOIN Orders o ON o.order_id = s.order_id
WHERE s.shipping_id IS NULL AND o.status <> 'Cancelled';

-- FULL OUTER JOIN: customers who never ordered
-- MySQL has no FULL OUTER JOIN, so it is emulated with LEFT ∪ RIGHT
SELECT customer_id, name FROM (
    SELECT c.customer_id, c.name, o.order_id
    FROM Customers c LEFT JOIN Orders o ON o.customer_id = c.customer_id
    UNION
    SELECT c.customer_id, c.name, o.order_id
    FROM Customers c RIGHT JOIN Orders o ON o.customer_id = c.customer_id
) AS full_join
WHERE order_id IS NULL;

-- TASK 8: SUBQUERIES 
-- Orders by customers who registered after 2022
SELECT * FROM Orders
WHERE customer_id IN (SELECT customer_id FROM Customers
                      WHERE registration_date > '2022-12-31');

-- Customer who has spent the most
SELECT * FROM Customers
WHERE customer_id = (SELECT customer_id FROM Sales
                     GROUP BY customer_id
                     ORDER BY SUM(total_amount) DESC LIMIT 1);

-- Products never ordered
SELECT * FROM Products p
WHERE NOT EXISTS (SELECT 1 FROM Order_Items oi WHERE oi.product_id = p.product_id);

-- TASK 9: DATE & TIME FUNCTIONS
-- Orders per month
SELECT YEAR(order_date) AS yr, MONTH(order_date) AS mth, COUNT(*) AS orders_count
FROM Orders GROUP BY yr, mth ORDER BY yr, mth;

-- Delivery time in days
SELECT order_id, shipping_date, delivery_date,
       DATEDIFF(delivery_date, shipping_date) AS delivery_days
FROM Shipping WHERE delivery_date IS NOT NULL;

-- Order date as DD-MM-YYYY
SELECT order_id, DATE_FORMAT(order_date, '%d-%m-%Y') AS formatted_date FROM Orders;

-- TASK 10: STRING FUNCTIONS 
SELECT product_id, UPPER(name) AS product_name FROM Products;
SELECT customer_id, TRIM(name) AS customer_name FROM Customers;
SELECT customer_id, TRIM(name) AS customer_name,
       COALESCE(NULLIF(TRIM(email), ''), 'Not Provided') AS email
FROM Customers;

--  TASK 11: WINDOW FUNCTIONS 
-- Rank customers by total spending
SELECT c.customer_id, TRIM(c.name) AS name,
       COALESCE(SUM(s.total_amount), 0) AS total_spent,
       RANK() OVER (ORDER BY COALESCE(SUM(s.total_amount), 0) DESC) AS spending_rank
FROM Customers c LEFT JOIN Sales s ON s.customer_id = c.customer_id
GROUP BY c.customer_id, c.name;

-- Cumulative revenue per month
SELECT month, revenue,
       SUM(revenue) OVER (ORDER BY month) AS cumulative_revenue
FROM (SELECT DATE_FORMAT(order_date, '%Y-%m') AS month, SUM(total_amount) AS revenue
      FROM Sales GROUP BY month) AS m
ORDER BY month;

-- Running total of orders placed
SELECT order_id, order_date,
       COUNT(*) OVER (ORDER BY order_date, order_id) AS running_total_orders
FROM Orders;

-- TASK 12: CASE EXPRESSIONS 
-- Customer loyalty status
SELECT c.customer_id, TRIM(c.name) AS name,
       COALESCE(SUM(s.total_amount), 0) AS total_spent,
       CASE
           WHEN COALESCE(SUM(s.total_amount), 0) > 50000  THEN 'Gold'
           WHEN COALESCE(SUM(s.total_amount), 0) >= 20000 THEN 'Silver'
           ELSE 'Bronze'
       END AS Loyalty_Status
FROM Customers c LEFT JOIN Sales s ON s.customer_id = c.customer_id
GROUP BY c.customer_id, c.name;

-- Product category by units sold
SELECT p.product_id, p.name, COALESCE(u.units, 0) AS units_sold,
       CASE
           WHEN u.units > 500  THEN 'Best Seller'
           WHEN u.units >= 200 THEN 'Popular'
           ELSE 'Regular'
       END AS sales_category
FROM Products p
LEFT JOIN (SELECT oi.product_id, SUM(oi.quantity) AS units
           FROM Order_Items oi JOIN Sales s ON s.order_id = oi.order_id
           GROUP BY oi.product_id) u ON u.product_id = p.product_id;
