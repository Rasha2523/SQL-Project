#AMAZON E_COMMERCE MARKETPLACE 

#creating a database
create database amazon;
use amazon;
#check databse creation
show databases;

#create 3 tables
CREATE TABLE customers (customer_id varchar(20) PRIMARY KEY,customer_name VARCHAR(150),region VARCHAR(100),is_prime_member VARCHAR(20),account_created_date DATE);
CREATE TABLE products (product_id varchar(20) PRIMARY KEY,product_name VARCHAR(200),category VARCHAR(100),sub_category VARCHAR(100),brand VARCHAR(100),unit_cost_gbp DECIMAL(10,2),list_price_gbp DECIMAL(10,2),avg_rating DECIMAL(3,2),review_count int);
CREATE TABLE orders (order_item_id varchar(20) PRIMARY KEY,order_id varchar(20),order_date DATE,customer_id Varchar(20),product_id varchar(20),quantity INT,unit_list_price_gbp DECIMAL(10,2),discount_pct DECIMAL(5,2),unit_selling_price_gbp DECIMAL(10,2),shipping_mode VARCHAR(100),shipping_fee_gbp DECIMAL(10,2),payment_method VARCHAR(100),  order_status VARCHAR(50),total_revenue DECIMAL(12,2),total_cost DECIMAL(12,2),net_profit_gbp DECIMAL(12,2),FOREIGN KEY (customer_id)REFERENCES customers(customer_id),FOREIGN KEY (product_id)REFERENCES products(product_id));

#Display the records of each tables
select *from customers;
select * from products;
select * from orders;

#count total records
select "customers",count(*) as total_records from customers;
select "products",count(*) as total_records from products;
select "orders",count(*) as total_records from orders;

#Data cleaning
#check Null values:
-- Check missing customer information
SELECT *FROM customers WHERE customer_id IS NULL OR customer_name IS NULL OR region IS NULL OR is_prime_member IS NULL OR account_created_date IS NULL;
-- Check missing product information
SELECT *FROM products WHERE product_id IS NULL OR product_name IS NULL OR category IS NULL OR sub_category is null or brand is null or unit_cost_gbp is null or list_price_gbp is null or avg_rating is null or review_count is null;
-- Check missing order information
SELECT *FROM orders WHERE order_item_id IS NULL OR order_id IS NULL OR order_date IS NULL OR customer_id IS NULL OR product_id IS NULL OR quantity IS NULL OR unit_list_price_gbp is null or discount_pct is null or unit_selling_price_gbp is null or
shipping_mode is null or shipping_fee_gbp is null or payment_method is null or order_status is null or total_revenue IS NULL OR net_profit_gbp IS NULL;

#check duplicate records
#customer table:
select customer_id,count(*) as duplicate_count from customers group by customer_id having count(*)>1;
#prodcut table:
select product_id,count(*) as duplicate_count from products group by product_id having count(*)>1;
#orders table:
select order_item_id,count(*) as duplicate_count from orders group by order_item_id having count(*)>1;

#check incorrect text formats
-- remove unnecessary spaces
update customers set region=trim(region);
set sql_safe_updates=0;
-- standardize membership values
update customers set is_prime_member=lower(trim(is_prime_member));
-- standardize product category
update products set category=trim(category);

#check date formats
select * from orders where order_date is null;
#check orders placed before the customer's account was created:
select orders.order_id,orders.order_date,customers.account_created_date from orders join customers on orders.customer_id=customers.customer_id where orders.order_date<customers.account_created_date;

#check revenue and profit calculations
-- Verify total revenue calculations
select order_item_id,quantity,unit_selling_price_gbp,total_revenue,quantity*unit_selling_price_gbp as calculated_revenue from orders;
-- verify net profit calculations
select order_item_id,quantity,unit_selling_price_gbp,total_revenue-total_cost as calculated_profit from orders;

#10 business questions:

#Q1:What is overall financial perfomance of Amazon_ecommerce
select sum(total_revenue)as total_revnue ,sum(total_cost)as total_cost,sum(net_profit_gbp) as total_profit from orders where order_status="delivered";
#Insight:The business generated 182954.80 in revenue and 100840.30 in net profit during the analysis period.

#Q2:Which products have the highest customer demand?
select products.product_name,sum(orders.quantity) as total_quantity from orders join products on orders.product_id=products.product_id where orders.order_status="Delivered" group by products.product_id,products.product_name order by total_quantity desc limit 10;
#Insight:Product 'Insulated Stainless Steel Travel Mug 500ml' recorded the highest sales quantity(359), indicating strong customer demand.

#Q3:How does business perfomance change each month
-- Analyze monthly revenue and profit
select year(order_date) as sales_year,month(order_date)as sales_month,sum(total_revenue) as monthly_revenue,sum(net_profit_gbp) as monthly_profit from orders where order_status="Delivered" group by year(order_date),month(order_date) order by sales_year,sales_month;
#Insight:in months,July have the highest monthly revenue  and montly profit.

#Q4:Which customer regions contribute the most revenue
-- Analyze revenue by customer region
select customers.region,sum(orders.total_revenue) as total_revenue,sum(orders.net_profit_gbp) as total_profit from  orders inner join customers on orders.customer_id=customers.customer_id where orders.order_status="Delivered" group by customers.region order by total_revenue desc;
#Insight:Region London contributed the highest revenue(39865.95) compared with other regions.

#Q5:Which product categories generate the highest revenue
-- Analyze the revnue by product category
select products.category,sum(orders.quantity) as total_quantity,sum(orders.total_revenue) as total_revenue,sum(orders.net_profit_gbp) as total_profit from orders join products on orders.product_id=products.product_id where orders.order_status="Delivered" group by products.category order by total_revenue desc;
#Insight:Category 'Electronics' generated the highest revenue(55955.35), making it the leading product category.

#Q6:How much revenue comes from Prime and non-prime customers?
-- Compare prime and non prime customer perfomance
select customers.is_prime_member,count(distinct customers.customer_id) as total_customers,sum(orders.total_revenue) as total_revenue,sum(orders.net_profit_gbp) as total_profit from orders join customers on orders.customer_id=customers.customer_id where orders.order_status="Delivered" group by customers.is_prime_member;
#Insight:Prime members contributed 110436.20 of total revenue, indicating their importance to business performance.

#Q7:How many orders fall into high,medium and low profit catgoreis?
-- Classify orders based on profit
select order_id,sum(net_profit_gbp) as total_profit,
			case
               when sum(net_profit_gbp) >=100 then "High Profit" when sum(net_profit_gbp)>=50 then "Medium Profit" else "Low Profit" end as profit_category 
               from orders where order_status="Delivered" group by order_id order by total_profit desc;              

#Q8:Which products perform best within each product category?
-- Find the top 3 products in each category
WITH product_revenue AS (
SELECT products.category,products.product_name,SUM(orders.total_revenue) AS total_revenue FROM orders JOIN products ON orders.product_id = products.product_id WHERE orders.order_status ="Delivered"
GROUP BY products.category,products.product_id,products.product_name),ranked_products AS (SELECT category,product_name,total_revenue,DENSE_RANK() OVER (PARTITION BY category ORDER BY total_revenue DESC) AS product_rank
FROM product_revenue)SELECT *FROM ranked_products WHERE product_rank <= 3;
#Insight:
#in Beauty & Personal Care,Sonic Electric Toothbrush with 4 Brush Heads have the highest total revenue(9690.90)
#in Books,Atomic Habits & Daily Systems (Paperback) have the highest total revenue(5373.90)
#in Electronics,Active Noise Cancelling Wireless Headphones have the highest total revenue(19642.91)
#in Home & Kitchen,5.5L Digital Air Fryer Non-Stick Basket have the highest total revenue(19390.63)
#in Office Products,Ergonomic Mesh Office Desk Chair have the highest total revenue(14004.82)
#in Sports & Outdoors,Adjustable Dumbbell Pair (2kg - 10kg) have the highest total revenue(10926.49)

#Q9:Who are the customers spending more than the average customer?
-- Identify customers spending above average
WITH customer_spending AS (SELECT customers.customer_id,customers.customer_name,SUM(orders.total_revenue) AS total_spending FROM customers JOIN orders ON customers.customer_id = orders.customer_id
WHERE orders.order_status = "Delivered" GROUP BY customers.customer_id,customers.customer_name) 
SELECT *FROM customer_spending WHERE total_spending > (SELECT AVG(total_spending)FROM customer_spending) ORDER BY total_spending DESC;
#Insight:George Johnson is the highest revenue spending more than average 

#Q10:How does cumulative revenue grow over the analysis period?
-- Calculate cumulative monthly revenue
WITH monthly_sales AS (SELECT YEAR(order_date) AS sales_year,MONTH(order_date) AS sales_month,SUM(total_revenue) AS monthly_revenue FROM orders
WHERE order_status = "Delivered" GROUP BY YEAR(order_date),MONTH(order_date))
SELECT sales_year,sales_month,monthly_revenue,SUM(monthly_revenue) OVER (ORDER BY sales_year, sales_month) AS cumulative_revenue FROM monthly_sales ORDER BY sales_year,sales_month desc;
#Insight:Revenue reached its highest level in October and its lowest level in Jan .

#Business Recommendations:
#1. Product Optimization
#Maintain sufficient inventory for top-selling products and investigate low-performing products to improve product demand.
#2. Customer Retention
#Introduce exclusive offers and rewards for Prime members to encourage repeat purchases and improve customer retention.
#3. Regional Sales Improvement
#Focus on regions with lower revenue by analyzing customer preferences, pricing and product demand.