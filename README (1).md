# E-Commerce Order Management System

## Objective
A MySQL database that lets an administrator manage products, categories, customers, orders, payments and shipping, and analyse sales data.

## Files
| File | Purpose |
|---|---|
| `ecommerce_management.sql` | Schema, sample data and all required queries |
| `README.md` | Database schema and explanation |

## How to run
1. Use MySQL 8.0 or later (needed for window functions).
2. Open `ecommerce_management.sql` in MySQL Workbench and execute the whole script.

**Note:** the script drops and recreates the `ecommerce_management` database.

## Database schema

### 1. Categories
| Column | Type | Constraint |
|---|---|---|
| category_id | INT | Primary Key, auto increment |
| category_name | VARCHAR(50) | Not null, unique |

### 2. Products
| Column | Type | Constraint |
|---|---|---|
| product_id | INT | Primary Key, auto increment |
| name | VARCHAR(100) | Not null |
| category_id | INT | Foreign Key → Categories |
| price | DECIMAL(10,2) | Greater than 0 |
| stock_quantity | INT | 0 or more |
| added_date | DATE | Not null |

### 3. Customers
| Column | Type | Constraint |
|---|---|---|
| customer_id | INT | Primary Key, auto increment |
| name | VARCHAR(100) | Not null |
| email | VARCHAR(100) | Unique, may be empty |
| phone_number | VARCHAR(15) | |
| address | VARCHAR(200) | |
| registration_date | DATE | Not null |

### 4. Orders
| Column | Type | Constraint |
|---|---|---|
| order_id | INT | Primary Key, auto increment |
| customer_id | INT | Foreign Key → Customers |
| order_date | DATE | Not null |
| total_amount | DECIMAL(12,2) | Default 0 |
| status | ENUM | Pending, Shipped, Delivered, Cancelled |

### 5. Order_Items
| Column | Type | Constraint |
|---|---|---|
| order_item_id | INT | Primary Key, auto increment |
| order_id | INT | Foreign Key → Orders |
| product_id | INT | Foreign Key → Products |
| quantity | INT | Greater than 0 |
| subtotal | DECIMAL(12,2) | quantity × price |

### 6. Payments
| Column | Type | Constraint |
|---|---|---|
| payment_id | INT | Primary Key, auto increment |
| order_id | INT | Foreign Key → Orders |
| payment_date | DATE | |
| payment_method | ENUM | Credit Card, PayPal, UPI |
| payment_status | ENUM | Paid, Pending, Failed |

### 7. Shipping
| Column | Type | Constraint |
|---|---|---|
| shipping_id | INT | Primary Key, auto increment |
| order_id | INT | Foreign Key → Orders |
| shipping_date | DATE | |
| delivery_date | DATE | Empty until delivered |
| shipping_status | ENUM | Dispatched, In Transit, Delivered |

## Relationships
```mermaid
erDiagram
    Categories ||--o{ Products : contains
    Customers  ||--o{ Orders : places
    Orders     ||--o{ Order_Items : has
    Products   ||--o{ Order_Items : "appears in"
    Orders     ||--o{ Payments : "paid by"
    Orders     ||--o{ Shipping : "shipped by"
```
- One category has many products.
- One customer places many orders.
- Orders and products are many-to-many, linked through `Order_Items`.
- Payments and shipping records belong to an order. Deleting an order also deletes its items, payments and shipping records.

## Explanation of tasks
| No. | Topic | What the queries do |
|---|---|---|
| 1 | CRUD | Insert data, update stock for orders, delete old cancelled orders |
| 2 | WHERE, HAVING, LIMIT | Orders in the last 6 months, top 5 priced products, customers with more than 3 orders |
| 3 | AND, OR, NOT | Pending but paid orders, products in stock, newer or high-spending customers |
| 4 | ORDER BY, GROUP BY | Products by price, orders per customer, revenue per category |
| 5 | Aggregates | Total revenue, most purchased product, average order value |
| 6 | Keys | Primary and foreign keys link all tables |
| 7 | Joins | INNER, LEFT, RIGHT and emulated FULL OUTER JOIN |
| 8 | Subqueries | Orders by customers registered after 2022, top spender, never-ordered products |
| 9 | Date functions | Orders per month, delivery days, DD-MM-YYYY format |
| 10 | String functions | Uppercase names, trim spaces, replace missing emails |
| 11 | Window functions | Spending rank, cumulative revenue, running order count |
| 12 | CASE | Loyalty status (Gold, Silver, Bronze) and product category (Best Seller, Popular, Regular) |

## Assumptions
- Revenue, spending and units sold count only paid orders that are not cancelled (view `Sales`).
- "Cancelled more than 30 days ago" uses `order_date`, as the schema has no cancellation date.
- An unshipped order is a non-cancelled order with no `Shipping` record.
- MySQL has no `FULL OUTER JOIN`, so `LEFT JOIN` and `RIGHT JOIN` are combined with `UNION`.
- Sample order dates are relative to the current date.
