-- Business Case Study Replica (synthetic practice dataset)
-- Import the CSV files after creating tables. Empty CSV cells represent NULL.
CREATE DATABASE IF NOT EXISTS business_case_replica;
USE business_case_replica;

CREATE TABLE categories (
  category_id INT PRIMARY KEY, category_name VARCHAR(100) NOT NULL,
  description VARCHAR(255)
);
CREATE TABLE suppliers (
  supplier_id INT PRIMARY KEY, company_name VARCHAR(150) NOT NULL,
  contact_name VARCHAR(100), contact_title VARCHAR(100), address VARCHAR(200),
  city VARCHAR(80), region VARCHAR(80), postal_code VARCHAR(20), country VARCHAR(80),
  phone VARCHAR(40), fax VARCHAR(40), homepage VARCHAR(255)
);
CREATE TABLE employees (
  employee_id INT PRIMARY KEY, last_name VARCHAR(80) NOT NULL, first_name VARCHAR(80) NOT NULL,
  title VARCHAR(100), title_of_courtesy VARCHAR(20), birth_date DATE, hire_date DATE,
  address VARCHAR(200), city VARCHAR(80), region VARCHAR(80), postal_code VARCHAR(20),
  country VARCHAR(80), home_phone VARCHAR(40), extension VARCHAR(20),
  reports_to INT NULL, photo_path VARCHAR(255),
  CONSTRAINT fk_employee_manager FOREIGN KEY (reports_to) REFERENCES employees(employee_id)
);
CREATE TABLE region (
  region_id INT PRIMARY KEY, region_description VARCHAR(100) NOT NULL
);
CREATE TABLE territories (
  territory_id INT PRIMARY KEY, territory_description VARCHAR(100) NOT NULL,
  region_id INT NOT NULL, FOREIGN KEY (region_id) REFERENCES region(region_id)
);
CREATE TABLE shippers (
  shipper_id INT PRIMARY KEY, company_name VARCHAR(120) NOT NULL, phone VARCHAR(40)
);
CREATE TABLE customers (
  customer_id VARCHAR(10) PRIMARY KEY, company_name VARCHAR(150) NOT NULL,
  contact_name VARCHAR(100), contact_title VARCHAR(100), address VARCHAR(200),
  city VARCHAR(80), region VARCHAR(80), postal_code VARCHAR(20), country VARCHAR(80),
  phone VARCHAR(40), fax VARCHAR(40)
);
CREATE TABLE products (
  product_id INT PRIMARY KEY, product_name VARCHAR(150) NOT NULL,
  supplier_id INT NOT NULL, category_id INT NOT NULL, quantity_per_unit VARCHAR(100),
  unit_price DECIMAL(10,2) NOT NULL, units_in_stock INT NOT NULL, units_on_order INT NOT NULL,
  reorder_level INT NOT NULL, discontinued TINYINT NOT NULL DEFAULT 0,
  FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id),
  FOREIGN KEY (category_id) REFERENCES categories(category_id)
);
CREATE TABLE orders (
  order_id INT PRIMARY KEY, customer_id VARCHAR(10) NOT NULL, employee_id INT NOT NULL,
  order_date DATE NOT NULL, required_date DATE, shipped_date DATE, ship_via INT NOT NULL,
  freight DECIMAL(10,2), ship_name VARCHAR(150), ship_address VARCHAR(200), ship_city VARCHAR(80),
  ship_region VARCHAR(80), ship_postal_code VARCHAR(20), ship_country VARCHAR(80),
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
  FOREIGN KEY (employee_id) REFERENCES employees(employee_id),
  FOREIGN KEY (ship_via) REFERENCES shippers(shipper_id)
);
CREATE TABLE order_details (
  order_id INT NOT NULL, product_id INT NOT NULL, unit_price DECIMAL(10,2) NOT NULL,
  quantity INT NOT NULL, discount DECIMAL(4,2) NOT NULL DEFAULT 0,
  PRIMARY KEY (order_id, product_id),
  FOREIGN KEY (order_id) REFERENCES orders(order_id),
  FOREIGN KEY (product_id) REFERENCES products(product_id)
);
CREATE TABLE employee_territories (
  employee_id INT NOT NULL, territory_id INT NOT NULL,
  PRIMARY KEY (employee_id, territory_id),
  FOREIGN KEY (employee_id) REFERENCES employees(employee_id),
  FOREIGN KEY (territory_id) REFERENCES territories(territory_id)
);
CREATE TABLE customer_demographics (
  customer_type_id VARCHAR(10) PRIMARY KEY, customer_desc VARCHAR(150) NOT NULL
);
CREATE TABLE customer_customer_demo (
  customer_id VARCHAR(10) NOT NULL, customer_type_id VARCHAR(10) NOT NULL,
  PRIMARY KEY (customer_id, customer_type_id),
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
  FOREIGN KEY (customer_type_id) REFERENCES customer_demographics(customer_type_id)
);
CREATE TABLE us_states (
  state_id INT PRIMARY KEY, state_name VARCHAR(80) NOT NULL,
  state_abbr VARCHAR(10) NOT NULL, state_region VARCHAR(80)
);



desc categories;

desc suppliers;

DESCRIBE employees;

DESCRIBE region;

DESCRIBE territories;

DESCRIBE shippers;

desc customers;

DESCRIBE products;

DESCRIBE orders;

DESCRIBE order_details;

DESCRIBE employee_territories;

DESCRIBE customer_demographics;

DESCRIBE customer_customer_demo;

DESCRIBE us_states;


select * from employees;

SELECT COUNT(*) 
FROM employees;

SHOW ENGINE INNODB STATUS;

ALTER TABLE employees
DROP FOREIGN KEY fk_employee_manager;

SELECT COUNT(*) AS total_employees
FROM employees;

SELECT employee_id, first_name, last_name, reports_to
FROM employees
ORDER BY employee_id;

truncate table employees;

delete from employees;

ALTER TABLE employees
MODIFY reports_to INT NULL;

INSERT INTO employees (
    employee_id, last_name, first_name, title,
    title_of_courtesy, birth_date, hire_date,
    address, city, region, postal_code, country,
    home_phone, extension, reports_to, photo_path
)
VALUES
(1, 'Joshi', 'Neil', 'Sales Manager', 'Dr.',
 '1985-08-16', '2023-02-07', '981 Garden Street',
 'Mumbai', 'West', '411120', 'India', '-4652403',
 '159', NULL, 'employees/1.jpg'),

(2, 'Rao', 'Diya', 'Sales Representative', 'Dr.',
 '1981-04-12', '2018-08-23', '942 Lake View',
 'Bengaluru', 'South', '992697', 'India', '-4117614',
 '170', NULL, 'employees/2.jpg'),

(7, 'Das', 'Vihaan', 'Sales Manager', 'Dr.',
 '1975-08-20', '2025-02-10', '928 MG Road',
 'Bengaluru', 'Central', '969634', 'India', '-5641912',
 '145', NULL, 'employees/7.jpg'),

(10, 'Nair', 'Sana', 'Operations Specialist', 'Dr.',
 '1983-12-03', '2021-12-19', '768 Lake View',
 'Mumbai', 'West', '938742', 'India', '-3970434',
 '522', NULL, 'employees/10.jpg'),

(16, 'Khan', 'Vihaan', 'Operations Specialist', 'Ms.',
 '1974-04-21', '2021-04-26', '431 Garden Street',
 'Delhi', 'West', '745414', 'India', '-6049090',
 '515', NULL, 'employees/16.jpg'),

(18, 'Menon', 'Ishaan', 'Operations Specialist', 'Mrs.',
 '1972-02-05', '2023-10-13', '839 Lake View',
 'Delhi', 'North', '335552', 'India', '-4340834',
 '250', NULL, 'employees/18.jpg');
 
 SELECT COUNT(*) FROM employees;
 
 ALTER TABLE employees
ADD CONSTRAINT fk_employee_manager
FOREIGN KEY (reports_to)
REFERENCES employees(employee_id);

SHOW CREATE TABLE employees;

SELECT employee_id, first_name, last_name, reports_to
FROM employees
ORDER BY employee_id;

select * from territories;

delete from orders;

SELECT COUNT(*) FROM orders;

SELECT MIN(order_id), MAX(order_id), COUNT(*)
FROM orders;

SELECT order_id, shipped_date
FROM orders
WHERE shipped_date IS NULL;

SELECT n.order_id
FROM (
    SELECT 1 AS order_id
    UNION ALL SELECT 2
) AS n;


SELECT COUNT(*) AS missing_orders
FROM (
    WITH RECURSIVE order_ids AS (
        SELECT 1 AS order_id
        UNION ALL
        SELECT order_id + 1
        FROM order_ids
        WHERE order_id < 600
    )
    SELECT order_id
    FROM order_ids
) AS all_orders
LEFT JOIN orders o
    ON all_orders.order_id = o.order_id
WHERE o.order_id IS NULL;

WITH RECURSIVE order_ids AS (
    SELECT 1 AS order_id
    UNION ALL
    SELECT order_id + 1
    FROM order_ids
    WHERE order_id < 600
)
SELECT order_ids.order_id
FROM order_ids
LEFT JOIN orders
ON order_ids.order_id = orders.order_id
WHERE orders.order_id IS NULL
ORDER BY order_ids.order_id;

INSERT INTO orders (
    order_id, customer_id, employee_id,
    order_date, required_date, shipped_date,
    ship_via, freight, ship_name, ship_address,
    ship_city, ship_region, ship_postal_code, ship_country
)
VALUES (
    39, 'C0245', 11,
    '2025-01-31', '2025-02-20', NULL,
    3, 200.90, 'Delta Receiving', '850 Warehouse Road',
    'Mumbai', 'North', '891787', 'India'
);

SELECT * FROM orders WHERE order_id = 39;


INSERT INTO orders (
    order_id, customer_id, employee_id,
    order_date, required_date, shipped_date,
    ship_via, freight, ship_name, ship_address,
    ship_city, ship_region, ship_postal_code, ship_country
)
VALUES
(51, 'C0100', 4, '2024-11-19', '2024-12-09', NULL, 1, 720.60, 'Evergreen Receiving', '47 Warehouse Road', 'Delhi', 'South', '475075', 'India'),
(54, 'C0037', 4, '2025-07-20', '2025-07-24', NULL, 4, 514.92, 'Apex Receiving', '313 Warehouse Road', 'Mumbai', 'North', '322022', 'India'),
(152, 'C0052', 20, '2024-03-02', '2024-03-13', NULL, 1, 72.60, 'Freshway Receiving', '278 Warehouse Road', 'Delhi', 'North', '213132', 'India'),
(190, 'C0027', 17, '2025-04-23', '2025-05-05', NULL, 3, 610.52, 'Bluebird Receiving', '329 Warehouse Road', 'Mumbai', 'West', '400487', 'India'),
(205, 'C0095', 18, '2024-10-28', '2024-11-01', NULL, 3, 113.12, 'Crown Receiving', '887 Warehouse Road', 'Bengaluru', 'West', '552686', 'India'),
(210, 'C0106', 18, '2025-05-28', '2025-06-11', NULL, 1, 544.06, 'Freshway Receiving', '378 Warehouse Road', 'Bengaluru', 'Central', '824038', 'India'),
(233, 'C0113', 7, '2024-03-27', '2024-04-03', NULL, 1, 686.55, 'Evergreen Receiving', '245 Warehouse Road', 'Chennai', 'Central', '166052', 'India'),
(240, 'C0157', 13, '2024-04-12', '2024-04-20', NULL, 4, 85.88, 'Apex Receiving', '184 Warehouse Road', 'Bengaluru', 'North', '536440', 'India'),
(245, 'C0065', 11, '2024-08-02', '2024-08-19', NULL, 1, 879.37, 'Bluebird Receiving', '162 Warehouse Road', 'Kochi', 'South', '608623', 'India'),
(271, 'C0201', 9, '2025-06-23', '2025-07-02', NULL, 4, 646.44, 'Apex Receiving', '525 Warehouse Road', 'Chennai', 'West', '614290', 'India'),
(275, 'C0122', 17, '2024-07-31', '2024-08-13', NULL, 4, 93.14, 'Delta Receiving', '655 Warehouse Road', 'Pune', 'Central', '283388', 'India'),
(330, 'C0242', 19, '2025-02-06', '2025-02-16', NULL, 1, 877.73, 'Freshway Receiving', '627 Warehouse Road', 'Delhi', 'West', '193298', 'India'),
(331, 'C0051', 9, '2026-09-24', '2026-10-02', NULL, 4, 574.37, 'Bluebird Receiving', '92 Warehouse Road', 'Pune', 'West', '694797', 'India'),
(341, 'C0014', 8, '2024-07-12', '2024-07-20', NULL, 3, 163.74, 'Delta Receiving', '447 Warehouse Road', 'Bengaluru', 'Central', '142773', 'India'),
(345, 'C0215', 11, '2026-08-09', '2026-08-16', NULL, 4, 790.86, 'Freshway Receiving', '492 Warehouse Road', 'Chennai', 'North', '723068', 'India'),
(369, 'C0157', 4, '2026-03-11', '2026-03-31', NULL, 1, 167.02, 'Apex Receiving', '892 Warehouse Road', 'Mumbai', 'North', '264660', 'India'),
(374, 'C0103', 6, '2024-12-12', '2024-12-28', NULL, 1, 630.57, 'Freshway Receiving', '155 Warehouse Road', 'Hyderabad', 'South', '762288', 'India'),
(387, 'C0037', 19, '2026-03-21', '2026-04-06', NULL, 3, 845.71, 'Bluebird Receiving', '188 Warehouse Road', 'Kochi', 'Central', '102187', 'India'),
(407, 'C0240', 7, '2025-04-18', '2025-05-05', NULL, 1, 722.92, 'Freshway Receiving', '944 Warehouse Road', 'Delhi', 'North', '300814', 'India'),
(413, 'C0137', 15, '2024-10-11', '2024-10-24', NULL, 2, 324.62, 'Evergreen Receiving', '828 Warehouse Road', 'Bengaluru', 'West', '823044', 'India'),
(427, 'C0050', 19, '2024-10-24', '2024-11-07', NULL, 1, 197.18, 'Crown Receiving', '179 Warehouse Road', 'Mumbai', 'North', '853754', 'India'),
(474, 'C0111', 5, '2025-09-16', '2025-10-04', NULL, 4, 411.75, 'Apex Receiving', '778 Warehouse Road', 'Pune', 'West', '679707', 'India'),
(476, 'C0051', 5, '2026-01-02', '2026-01-11', NULL, 3, 471.97, 'Delta Receiving', '963 Warehouse Road', 'Chennai', 'North', '502692', 'India'),
(545, 'C0082', 2, '2025-03-04', '2025-03-12', NULL, 1, 630.80, 'Crown Receiving', '218 Warehouse Road', 'Pune', 'Central', '393768', 'India'),
(548, 'C0034', 20, '2026-06-27', '2026-07-03', NULL, 2, 191.35, 'Delta Receiving', '948 Warehouse Road', 'Bengaluru', 'South', '673129', 'India'),
(551, 'C0179', 5, '2025-09-05', '2025-09-17', NULL, 1, 756.73, 'Freshway Receiving', '195 Warehouse Road', 'Delhi', 'Central', '619072', 'India'),
(560, 'C0242', 6, '2025-08-06', '2025-08-18', NULL, 2, 842.14, 'Delta Receiving', '704 Warehouse Road', 'Hyderabad', 'West', '172827', 'India'),
(582, 'C0042', 18, '2024-09-02', '2024-09-08', NULL, 1, 721.13, 'Crown Receiving', '193 Warehouse Road', 'Hyderabad', 'West', '769399', 'India'),
(593, 'C0015', 8, '2026-09-27', '2026-10-17', NULL, 1, 283.22, 'Bluebird Receiving', '584 Warehouse Road', 'Chennai', 'South', '333886', 'India');


SELECT COUNT(*) FROM orders;

SELECT COUNT(*)
FROM orders
WHERE shipped_date IS NULL;

select * from customer_customer_demo;

SELECT COUNT(DISTINCT product_id) FROM order_details;



select * from categories;
select * from suppliers;
select * from employees;
select * from region;
select * from territories;
select * from shippers;
select * from customers;
select * from products;
select * from orders;
select * from order_details;
select * from employee_territories;
select * from customer_demographics;
select * from customer_customer_demo;
select * from us_states;


SHOW TABLES;

SELECT COUNT(DISTINCT employee_id)
FROM employee_territories;

