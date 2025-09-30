create database sales;

use sales;

create table Customers (
customer_id int primary key,
customer_name varchar(100),
signup_date date
);

create table Products(
product_id int primary key,
product_name varchar(100),
category varchar(50),
price decimal(10,2)
);

create table Orders(
order_id int primary key,
customer_id int,
order_date date,
foreign key (customer_id) references Customers(customer_id)
);

create table Order_items(
order_item_id int primary key,
order_id int,
product_id int,
quantity int,
foreign key (order_id) references Orders(order_id),
foreign key (product_id) references Products(product_id)
);

create table Payments(
payment_id int primary key,
order_id int,
amount decimal(10,2),
payment_date date,
payment_method varchar(50),
foreign key (order_id) references Orders(order_id)
);

insert into Customers values
(1, 'valli', '2025-01-30'),
(2, 'jyothi', '2025-09-07'),
(3, 'divya', '2025-04-05'),
(4, 'padma', '2025-07-04');

insert into Products values
(1, 'Laptop', 'Electronics', 60000),
(2, 'Mouse', 'Electronics', 500),
(3, 'Phone', 'Electronics', 30000),
(4, 'Shoes', 'Fashion', 2000);

insert into Orders values
(101, 1, '2025-03-04'),
(102, 2, '2025-07-09'),
(103, 3, '2025-09-04'),
(104, 4, '2025-06-01');

insert into Order_items values
(1, 101, 1, 1),
(2, 102, 2, 2),
(3, 103, 3, 1),
(4, 104, 4, 3);

insert into Payments values
(1, 101, 60000, '2025-03-04','Credit card'),
(2, 102, 1000, '2025-07-09','UPI'),
(3, 103, 30000, '2025-09-04','Wallet'),
(4, 104, 6000, '2025-06-01','Credit card');

SELECT 
    DATE_FORMAT(p.payment_date, '%Y-%m') AS month,
    SUM(p.amount) AS total_revenue
FROM Payments p  
JOIN Orders o ON p.order_id = o.order_id
GROUP BY DATE_FORMAT(p.payment_date, '%Y-%m')
ORDER BY month;

WITH first_order AS (
    SELECT 
        customer_id,
        MIN(order_date) AS first_purchase_date
    FROM Orders
    GROUP BY customer_id
)
SELECT 
    DATE_FORMAT(o.order_date, '%Y-%m') AS month,
    SUM(CASE WHEN o.order_date = f.first_purchase_date THEN 1 ELSE 0 END) AS new_customers,
    SUM(CASE WHEN o.order_date <> f.first_purchase_date THEN 1 ELSE 0 END) AS repeat_customers
FROM Orders o
JOIN first_order f ON o.customer_id = f.customer_id
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY month;

WITH order_totals AS (
    SELECT 
        o.order_id,
        SUM(oi.quantity * p.price) AS order_value
    FROM Orders o
    JOIN Order_Items oi ON o.order_id = oi.order_id
    JOIN Products p ON oi.product_id = p.product_id
    GROUP BY o.order_id
)
SELECT 
    DATE_FORMAT(o.order_date, '%Y-%m') AS month,
    AVG(ot.order_value) AS avg_order_value
FROM Orders o
JOIN order_totals ot ON o.order_id = ot.order_id
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY month;



