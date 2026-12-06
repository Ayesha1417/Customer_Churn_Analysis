#Dataset: business_case_replica

### old db name is business_case_replica

### new db name is customer_churn_analysis

USE customer_churn_analysis;




## Section A — Basic SELECT, WHERE, ORDER BY
#1. Display the full name and hire date of all employees whose title is Sales Representative.

SELECT concat(first_name, ' ', last_name) AS Full_name, hire_date
FROM employees
where title = 'Sales Representative';

#2. List products whose units in stock are at or below their reorder level.
# Show product name, stock, reorder level, and discontinued status.

SELECT product_name, units_in_stock, reorder_level, discontinued
FROM products
WHERE units_in_stock <= reorder_level;

#3. Display all customers located in Bengaluru or Chennai, sorted by company name.

SELECT *
FROM customers
WHERE city IN ('Bengaluru', 'Chennai')
ORDER BY company_name;

#4. Show the five most expensive products, including their category and supplier.

SELECT product_name, unit_price, category_name, company_name
FROM products
INNER JOIN categories
ON products.category_id = categories.category_id
INNER JOIN suppliers
ON products.supplier_id = suppliers.supplier_id
order by unit_price desc
limit 5;


#5. List orders that have not been shipped yet, showing order date, customer, and assigned employee.

SELECT order_id, order_date, contact_name, concat(first_name, ' ', last_name) AS employee_name
FROM orders 
INNER JOIN customers
ON orders.customer_id = customers.customer_id
INNER JOIN employees
ON orders.employee_id = employees.employee_id
WHERE shipped_date IS NULL;

#6. Find products marked as discontinued that still have stock available.

SELECT product_name, units_in_stock, discontinued
FROM products
WHERE units_in_stock > 0 AND discontinued = 1;

#7. Display employees hired after 2022, ordered from newest hire to oldest.

SELECT employee_id, 
       concat(first_name, ' ',last_name) AS employee_name,
       hire_date
FROM employees
WHERE year(hire_date) > 2022
order by hire_date desc;

#SELECT employee_id, concat(first_name, ' ',last_name) AS employee_name, hire_date
#FROM employees
#WHERE hire_date >= '2023-01-01'
#order by hire_date desc;

#8. Show customers whose company names begin with the letter A.

SELECT customer_id, company_name
FROM customers
WHERE company_name like 'A%';



## Section B — Aggregation and GROUP BY / HAVING

#9. Find customers who have placed more than five orders.

SELECT customer_id, count(order_id) AS no_of_orders
FROM orders
group by customer_id
Having no_of_orders > 5;


#10. Count the number of orders handled by each employee and show employees with at least 20 orders.

SELECT employee_id, count(order_id) AS no_of_orders
FROM orders
GROUP BY employee_id
HAVING no_of_orders >= 20;

#11. Calculate the total quantity sold for every product.

SELECT product_id, sum(quantity) AS total_quantity
FROM order_details
group by product_id;


#12. Identify the top 10 orders with the largest number of individual order-detail lines.

SELECT order_id, count(*) AS total_lines
FROM order_details
group by order_id
order by total_lines desc
limit  10;

#13. Calculate total sales revenue by product category.

SELECT c.category_name,
round(sum(od.quantity * od.unit_price * (1-od.discount)), 2) AS total_revenue
FROM order_details od
INNER JOIN products p
ON od.product_id = p.product_id
INNER JOIN categories c
ON p.category_id = c.category_id
group by c.category_name;

#14. Show the average order value for each customer.

SELECT o.customer_id,
 sum(od.unit_price * od.quantity * (1 - od.discount)) / count(distinct o.order_id) AS avg_order_value
FROM orders o 
INNER JOIN order_details od
ON o.order_id = od.order_id
group by o.customer_id;

#15. Find suppliers that provide more than three products.

SELECT supplier_id, count(product_name) AS  no_of_products
FROM products
group by supplier_id
having no_of_products > 3;

#16. Count orders by shipper and calculate the average freight charge for each shipper.

SELECT ship_via, count(order_id) AS orders_by_shipper, avg(freight) AS average_freight
FROM orders
group by ship_via;


#17. Find the cities with the highest number of customers.

SELECT city, count(customer_id) AS no_of_customers
FROM customers
group by city
order by no_of_customers desc;

#18. Calculate monthly order counts for 2025.

SELECT month(order_date) as month,
 count(*) AS no_of_orders
FROM orders
WHERE order_date >= '2025-01-01' and order_date < '2026-01-01'
group by month(order_date)
order by month(order_date);


#SELECT month(order_date) as month_number, count(*) AS no_of_orders
#FROM orders
#WHERE year(order_date) = 2025 
#group by month(order_date)
#order by month(order_date);




## Section C — JOINs and Relationship Analysis

#19. Display each order with the customer company name, employee full name, and shipper company name

SELECT o.order_id, 
  c.company_name AS customer_company_name, 
  concat(e.first_name, ' ', e.last_name) AS employee_full_name, 
  s.company_name AS shipper_company_name
FROM orders o
INNER JOIN customers c
ON o.customer_id = c.customer_id
INNER JOIN employees e
ON o.employee_id = e.employee_id
INNER JOIN shippers s
ON o.ship_via = s.shipper_id;

#20. Show product name, category name, supplier name, unit price, and units in stock.

SELECT p.product_name, 
	   c.category_name,
       s.company_name,
       p.unit_price,
       p.units_in_stock
FROM products p
INNER JOIN categories c
ON p.category_id = c.category_id
INNER JOIN suppliers s
ON p.supplier_id = s.supplier_id;

#21. Find customers who have never placed an order.

SELECT c.customer_id, c.contact_name
FROM customers c
LEFT JOIN orders o
ON c.customer_id = o.customer_id
where o.order_id IS NULL;

#22. Find customers who have never placed an order handled by a specified employee.

SELECT c.customer_id, c.contact_name  
FROM customers c
LEFT JOIN orders o
ON c.customer_id = o.customer_id
AND o.employee_id = 1
where o.order_id IS NULL;


#SELECT c.customer_id, c.contact_name, concat(first_name, ' ', last_name) AS employee_name   
#FROM customers c
#LEFT JOIN orders o
#ON c.customer_id = o.customer_id
#LEFT JOIN employees e
#ON o.employee_id = e.employee_id
#where o.order_id IS NULL;

#23. Display each order line with order date, customer, product, quantity, unit price, discount, and line revenue.

SELECT o.order_id, o.order_date, c.contact_name, p.product_name, 
       od.quantity, od.unit_price, od.discount, 
       od.unit_price * od.quantity * (1- od.discount) AS line_revenue
FROM order_details od
INNER JOIN orders o
ON od.order_id = o.order_id
INNER JOIN products p
ON od.product_id = p.product_id
INNER JOIN customers c
ON o.customer_id = c.customer_id;

#24. Identify employees who are not assigned to any territory.

 SELECT e.employee_id, et.territory_id
 FROM employees e 
 Left JOIN employee_territories et
 ON et.employee_id = e.employee_id
 where et.territory_id IS NULL;
 
#SELECT e.employee_id, territory_id
 #FROM employees e Left JOIN employee_territories et
 #ON et.employee_id = e.employee_id
 #where territory_id IS NULL;

#25. Show every region and the number of territories associated with it, including regions with zero territories.

SELECT r.region_id, r.region_description, count(territory_id) AS no_of_territories
FROM region r
LEFT JOIN territories t
ON r.region_id = t.region_id
group by r.region_id, r.region_description;

#26. Find products that have never appeared in any order detail.

SELECT p.product_id, p.product_name
FROM products p
LEFT JOIN order_details od
ON p.product_id = od.product_id
WHERE od.product_id IS NULL;

#27. List all customers and their orders, retaining customers with no orders.

SELECT c.customer_id, c.contact_name AS customer_name,
       o.order_id, o.order_date, o.shipped_date
FROM customers c 
LEFT JOIN orders o
ON c.customer_id = o.customer_id;

#28. Compare the number of orders shipped by each shipper with the number of orders still awaiting shipment.

SELECT s.company_name, count(order_id) AS no_of_orders,
SUM(CASE
	WHEN o.shipped_date IS NOT NULL THEN 1
	ELSE 0
	END) AS orders_shipped,
SUM(CASE
	WHEN o.shipped_date IS NULL THEN 1
	ELSE 0
	END) AS orders_awaiting_shipment
FROM orders o
INNER JOIN shippers  s
ON o.ship_via = s.shipper_id
group by s.company_name;

        


## Section D — Subqueries and CTEs


#29. Find products priced above the overall average product price.

SELECT product_id, product_name, unit_price 
FROM products
WHERE unit_price > (
SELECT avg(unit_price) from products);

#30. Find customers whose total order count is greater than the average order count per customer.

SELECT customer_id, count(order_id) AS total_orders
FROM orders
GROUP BY customer_id
HAVING count(order_id) >
(
    SELECT AVG(order_count)
    FROM
    (
        SELECT count(order_id) AS order_count
        FROM orders
        GROUP BY customer_id
    ) AS customer_orders
);



#31. Identify products whose total quantity sold is higher than the average quantity sold across products.

SELECT p.product_id, p.product_name, sum(od.quantity) AS total_quantity
FROM products p
INNER JOIN order_details od
ON p.product_id = od.product_id
group by product_id, product_name
having total_quantity > (SELECT avg(quantity) 
from order_details);


#32. Find employees who have handled orders with freight above the average freight amount.

SELECT DISTINCT e.employee_id, concat(first_name, ' ', last_name) AS employee_name
FROM orders o 
INNER JOIN employees e 
ON o.employee_id = e.employee_id
WHERE freight > (
SELECT avg(freight) 
FROM orders);

#33. List customers whose total purchase revenue is greater than the average customer revenue.

SELECT customer_id, 
       sum(od.unit_price * od.quantity * (1- od.discount)) AS total_revenue
FROM orders o 
INNER JOIN order_details od 
ON o.order_id = od.order_id
group by customer_id 
HAVING total_revenue > (
  SELECT avg(revenue) 
  FROM ( SELECT customer_id,
                 sum(od.unit_price * od.quantity * (1- od.discount)) AS revenue
		 FROM orders o
         INNER JOIN order_details od
         ON o.order_id = od.order_id
         group by customer_id
         ) AS customer_revenue
    );

#34. Find suppliers that supply at least one product currently below its reorder level.

SELECT supplier_id,
       company_name
FROM suppliers 
WHERE supplier_id IN (
SELECT supplier_id
FROM products
WHERE units_in_stock < reorder_level
);

#35. Using a CTE, calculate revenue per order and return orders whose revenue exceeds a chosen threshold.

with order_revenue AS (
SELECT order_id,
       sum(unit_price * quantity * (1 - discount)) AS revenue
FROM order_details
group by order_id
)
SELECT *
FROM order_revenue
WHERE revenue > 10000;

#36. Find the second-highest priced product or products without hard-coding a product name.

SELECT product_name, unit_price
FROM products
WHERE unit_price = (
 SELECT MAX(unit_price)
 FROM products
 WHERE unit_price < (
   SELECT MAX(unit_price)
   FROM products
)
);

#37. Find customers who ordered products from at least three different categories.

SELECT customer_id,
       company_name,
       contact_name
FROM customers
WHERE customer_id IN (  SELECT o.customer_id
  FROM orders o
  INNER JOIN order_details od
  ON o.order_id = od.order_id
  INNER JOIN products p
  ON od.product_id = p.product_id
  GROUP BY o.customer_id
  HAVING count(DISTINCT p.category_id) >= 3
);

#38. Identify orders containing a product whose price is higher than the average price within its category.

SELECT DISTINCT order_id
FROM order_details od
INNER JOIN products p
ON od.product_id = p.product_id
WHERE od.unit_price >
( SELECT avg(od.unit_price)
  FROM order_details od
  INNER JOIN products p1
  ON p1.product_id = od.product_id
  WHERE p1.category_id = p.category_id
  group by category_id
);


## Section E — Date and Business Performance

#39. Calculate the number of days between order date and shipped date for each shipped order.

SELECT order_id, datediff(shipped_date, order_date) AS days_to_ship
FROM orders
WHERE shipped_date IS NOT NULL;

#40. Find orders shipped later than their required date.

SELECT order_id, required_date, shipped_date
FROM orders
WHERE shipped_date > required_date;

#41. Calculate monthly sales revenue and compare each month with the previous month.

SELECT year(o.order_date) AS Ordered_year,
       month(o.order_date) AS ordered_month,
       sum(od.unit_price * od.quantity * (1-discount)) AS revenue,
LAG(sum(od.unit_price * od.quantity * (1-discount))) 
over(order by year(o.order_date),  month(o.order_date)) AS previous_month_revenue
FROM orders o
INNER JOIN order_details od
ON o.order_id = od.order_id
group by year(o.order_date),  month(o.order_date)
order by Ordered_year, ordered_month;

#42. Identify the month with the highest revenue in each year.
 
 SELECT *
 FROM
(
SELECT month(o.order_date) AS ordered_month,
       year(o.order_date) AS ordered_year,
       sum(od.unit_price * od.quantity * (1-discount)) AS monthly_revenue,
        MAX(SUM(od.unit_price * od.quantity * (1 - od.discount)))
		OVER (PARTITION BY YEAR(o.order_date)) AS highest_revenue
FROM orders o
INNER JOIN order_details od
ON o.order_id = od.order_id
group by month(o.order_date), year(o.order_date)
) AS monthly_sales
WHERE monthly_revenue = highest_revenue
order by ordered_year;

#43. Calculate year-over-year revenue growth by year.

WITH yearly_sales AS
(
 SELECT year(o.order_date) AS sales_year,
 sum(od.unit_price * od.quantity * (1- od.discount)) AS yearly_revenue
 FROM orders o
 INNER JOIN order_details od
 ON od.order_id = o.order_id
 group by year(o.order_date)
 ) 
 SELECT sales_year,
        yearly_revenue,
	 lag(yearly_revenue) over(order by sales_year) AS previous_revenue,
     round((yearly_revenue - lag(yearly_revenue) over(order by sales_year)) / lag(yearly_revenue) over(order by sales_year) * 100 , 2)
     AS yoy_growth_percentage
FROM yearly_sales
order by sales_year;


#44. Compare order volume across weekdays.

SELECT dayname(order_date) AS  weekdays, count(order_id) AS no_of_orders
FROM orders
group by weekdays, dayofweek(order_date)
order by dayofweek(order_date);


#45. Find customers whose first order occurred in 2025.

SELECT customer_id, 
min(order_date) AS First_order_date
FROM orders
group by customer_id
having year(min(order_date)) = 2025;


#46. Calculate the average shipping delay by shipper.

SELECT ship_via, avg(datediff(shipped_date, required_date)) AS average_shipping_delay
FROM orders
where shipped_date IS NOT NULL
AND shipped_date > required_date
group by ship_via;



## Section F — Window Functions
#47. Rank products by total quantity sold, from highest to lowest.

SELECT p.product_id, p.product_name,
       SUM(od.quantity) AS total_quantity, 
       rank() over(ORDER BY sum(od.quantity) desc) AS product_rank
FROM products p
INNER JOIN order_details od
ON p.product_id = od.product_id
group by product_id, product_name;

#48. Rank employees by total sales revenue handled, including ties.

SELECT e.employee_id, concat(e.first_name, ' ', e.last_name) AS employee_name,
       sum(od.unit_price * od.quantity * (1 - od.discount)) AS total_revenue,
       rank() over(order by sum(od.unit_price * od.quantity * (1 - od.discount)) desc) AS employee_rank 
FROM employees e
INNER JOIN orders o
ON e.employee_id = o.employee_id
INNER JOIN order_details od
ON o.order_id = od.order_id
group by e.employee_id, e.first_name, e.last_name;


#49. Use LAG to show each month's revenue alongside the previous month's revenue and the difference.

SELECT year(order_date) AS year,
       month(o.order_date) AS month_number,
       sum(od.unit_price * od.quantity * (1 - od.discount)) AS monthly_revenue,
       lag(sum(od.unit_price * od.quantity * (1 - od.discount))) over(order by year(order_date) , month(order_date)) AS previous_revenue,
       ROUND(sum(od.unit_price * od.quantity * (1 - od.discount)) - lag(sum(od.unit_price * od.quantity * (1 - od.discount))) over(order by year(order_date) , month(order_date)), 2)
       AS revenue_difference
FROM orders o 
INNER JOIN order_details od
ON o.order_id = od.order_id
group by year(order_date), month(o.order_date)
order by year, month_number;
       

#50. Calculate a running cumulative total of monthly revenue.

SELECT month(o.order_date) AS month_number,
       sum(od.unit_price * od.quantity * (1 - od.discount)) AS monthly_revenue,
       sum(sum(od.unit_price * od.quantity * (1 - od.discount))) over(order by month(o.order_date)) AS running_total
FROM orders o
INNER JOIN order_details od
ON o.order_id = od.order_id
group by month(o.order_date)
order by month_number;

#51. Calculate each product's percentage contribution to total revenue.

SELECT p.product_id, p.product_name,
       sum(od.unit_price * od.quantity * (1 - od.discount)) AS product_revenue,
       sum(sum(od.unit_price * od.quantity * (1 - od.discount))) over() AS total_revenue,
       round(sum(od.unit_price * od.quantity * (1 - od.discount)) / sum(sum(od.unit_price * od.quantity * (1 - od.discount))) over() * 100, 2)
       AS percentage
FROM products p
INNER JOIN order_details od 
ON p.product_id = od.product_id
group by p.product_id, p.product_name;


#52. Divide customers into four groups based on their total purchase revenue using NTILE.

SELECT customer_id,
       company_name,
       total_revenue,
       NTILE(4) over(order by total_revenue desc) AS customer_group
FROM (
      SELECT c.customer_id,
			 c.company_name,
             sum(od.unit_price * od.quantity * (1 - od.discount)) AS total_revenue
      FROM customers c
      INNER JOIN orders o
      ON c.customer_id = o.customer_id
      INNER JOIN order_details od
      ON o.order_id = od.order_id
      group by c.customer_id, c.company_name
      ) AS customer_sales
order by total_revenue desc;

#53. For each customer, display each order and the previous order date.

SELECT  c.customer_id, 
        o.order_id,
        order_date,
        lag(order_date) over(partition by customer_id order by order_date) AS previous_order_date
FROM customers c 
INNER JOIN orders o 
ON c.customer_id = o.customer_id;
        

#54. Find the first order and most recent order for each customer using window functions.

SELECT DISTINCT c.customer_id,
       min(order_date) AS first_order,
       max(order_date) AS recent_order
FROM customers c 
INNER JOIN orders o
ON c.customer_id = o.customer_id
group by customer_id;



SELECT DISTINCT customer_id,
       FIRST_VALUE(order_date) OVER(PARTITION BY customer_id ORDER BY order_date) AS first_order,
       LAST_VALUE(order_date) OVER(PARTITION BY customer_id ORDER BY order_date
           ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
       ) AS recent_order
FROM orders
ORDER BY customer_id;

#55. Calculate a rolling three-month average of sales revenue.

SELECT YEAR(o.order_date) AS sale_year,
       month(o.order_date) AS month,
       avg(sum(od.unit_price * od.quantity * (1 - od.discount))) over(order by YEAR(o.order_date), month(o.order_date)
       ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS 3_month_avg
FROM orders o 
INNER JOIN order_details od
ON o.order_id = od.order_id
group by YEAR(o.order_date), month(o.order_date)
order by sale_year, month;


#56. Show each order's revenue and its rank within the orders handled by the same employee.

SELECT o.order_id,
	   o.employee_id,
       sum(od.unit_price * od.quantity * (1 - od.discount)) AS revenue,
       rank() over(partition by o.employee_id order by sum(od.unit_price * od.quantity * (1 - od.discount)) desc)
       AS revenue_rank
FROM orders o 
INNER JOIN order_details od 
ON o.order_id = od.order_id
group by o.employee_id, o.order_id;







##Section G — Business Recommendations / Analytical Thinking

#57. Which products should the purchasing team review first for replenishment, and what fields would support
#your recommendation?

SELECT p.product_id,                                                        ### Objective:                      
       p.product_name,                                                       # -> avoid stockouts
       p.units_in_stock,                                                     # -> Products with higher demand recieves attention first
       p.units_on_order,                                                     # -> want products whose stock is less than reorder level
       p.reorder_level,                                                      # -> products which r discontinued are not included
       SUM(od.quantity) AS total_quantity_sold
FROM products p
JOIN order_details od
    ON p.product_id = od.product_id
WHERE p.discontinued = 0
GROUP BY p.product_id,
         p.product_name,
         p.units_in_stock,
		 p.units_on_order,
         p.reorder_level
HAVING p.units_in_stock <= p.reorder_level
ORDER BY
    total_quantity_sold DESC,
    p.units_in_stock ASC;


#58. Which customers contribute the greatest share of revenue, and how would you distinguish high-value from
#occasional customers?

# -> Identify customers who contribute the highest share of revenue.
# -> Calculate total revenue generated by each customer.
# -> Identify customers based on their total orders
# -> Calculate each customer's percentage contribution
# -> Classify customers into High-value and Occasional categories.
# -> Prioritise high-value customers based on revenue and purchasing frequency.


SELECT c.customer_id, c.company_name,
       COUNT(DISTINCT o.order_id) AS total_orders,
       SUM(od.unit_price * od.quantity * (1 - od.discount)) AS total_revenue,
       
       ROUND(
        SUM(od.unit_price * od.quantity * (1 - od.discount)) / (SELECT SUM(unit_price * quantity * (1 - discount))
           FROM order_details) * 100, 2
        ) AS revenue_percentage,
        
        CASE
        WHEN COUNT(DISTINCT o.order_id) >= 10 THEN 'High-value'
        ELSE 'Occasional'
        END AS customer_category
    
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
INNER JOIN order_details od ON o.order_id = od.order_id

GROUP BY c.customer_id, c.company_name
ORDER BY total_revenue DESC;



#59. Which shipper appears to provide the fastest delivery performance, and what limitations should be
#considered?

# -> Identify the shipper with the lowest average order-to-shipment time.
# -> Calculate average shipping preparation time for each shipper.
# -> Compare shipping performance across different shippers.
# -> Identify how many orders each shipper handles.
# -> Exclude orders with missing shipping dates.
# -> Consider limitations such as delivery distance, missing data and order volume.


SELECT
    s.shipper_id,
    s.company_name,
    COUNT(o.order_id) AS total_orders,
    ROUND(AVG(DATEDIFF(o.shipped_date, o.order_date)), 2)
        AS avg_shipping_days

FROM shippers s
INNER JOIN orders o
ON s.shipper_id = o.ship_via
WHERE o.shipped_date IS NOT NULL
GROUP BY s.shipper_id, s.company_name
ORDER BY avg_shipping_days ASC;



#60. If monthly revenue declines, what customer, product, employee, and shipping metrics would you
#investigate before recommending action?


# -> Identify months with falling revenue.
# -> Check customer-wise sales and order frequency.
# -> Find products with low sales and low stock.
# -> Compare employee-wise sales and orders handled.
# -> Check shipping delays and average shipping time.



#Customer-wise analysis

SELECT
    c.customer_id,
    c.company_name,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(od.unit_price * od.quantity * (1 - od.discount)) AS total_revenue
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_details od
    ON o.order_id = od.order_id
GROUP BY c.customer_id, c.company_name
ORDER BY total_revenue;

#Product-wise analysis

SELECT
    p.product_id,
    p.product_name,
    SUM(od.quantity) AS total_quantity_sold,
    SUM(od.unit_price * od.quantity * (1 - od.discount)) AS total_revenue,
    p.units_in_stock
FROM products p
JOIN order_details od
    ON p.product_id = od.product_id
GROUP BY p.product_id, p.product_name, p.units_in_stock
ORDER BY total_revenue;

#Employee-wise analysis

SELECT
    e.employee_id,
    e.first_name,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(od.unit_price * od.quantity * (1 - od.discount)) AS total_revenue
FROM employees e
JOIN orders o
    ON e.employee_id = o.employee_id
JOIN order_details od
    ON o.order_id = od.order_id
GROUP BY e.employee_id, e.first_name
ORDER BY total_revenue;

#Shipping analysis

SELECT
    s.shipper_id,
    s.company_name,
    COUNT(o.order_id) AS total_orders,
    AVG(DATEDIFF(o.shipped_date, o.order_date)) AS avg_shipping_days,
    SUM(CASE
        WHEN o.shipped_date > o.required_date THEN 1
        ELSE 0
    END) AS delayed_orders
FROM shippers s
JOIN orders o
    ON s.shipper_id = o.ship_via
WHERE o.shipped_date IS NOT NULL
GROUP BY s.shipper_id, s.company_name
ORDER BY delayed_orders DESC;

