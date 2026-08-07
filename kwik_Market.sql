--Top 5 best-selling products by quantity

SELECT p.product_name, SUM(f.quantity) AS total_qty_sold
FROM  dbo.[fact_sales] f
JOIN dbo.[dim_products] p ON f.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_qty_sold DESC;

--Total revenue per product category

SELECT p.category, SUM(f.quantity * p.price) AS total_revenue
FROM fact_sales f
JOIN dim_products p ON f.product_id = p.product_id
GROUP BY p.category
ORDER BY total_revenue DESC;

--State with the highest number of customers

SELECT top (1) s.state_name, COUNT(c.customer_id) AS customer_count
FROM dim_customers c
JOIN dim_state s ON c.state_id = s.state_id
GROUP BY s.state_name
ORDER BY customer_count DESC;

--Most preferred delivery method by order count

SELECT top (1) d.method_name, COUNT(*) AS order_count
FROM fact_sales f
JOIN dim_delivery_method d ON f.delivery_id = d.delivery_id
GROUP BY d.method_name
ORDER BY order_count DESC

--Average order value (AOV)

SELECT AVG(f.quantity * p.price) AS avg_order_value
FROM fact_sales f
JOIN
dim_products p ON f.product_id = p.product_id;

--Monthly revenue trend for the past 12 months


SELECT 
    FORMAT(f.sale_date, 'yyyy-MM') AS month,
    SUM(f.quantity * p.price) AS monthly_revenue
FROM fact_sales f
JOIN dim_products p ON f.product_id = p.product_id
WHERE f.sale_date >= DATEADD(month, -12, (SELECT MAX(sale_date) FROM fact_sales))
GROUP BY FORMAT(f.sale_date, 'yyyy-MM')
ORDER BY month;

--Most commonly used payment method

SELECT Top (1) pm.method_name, COUNT(*) AS usage_count
FROM fact_sales f
JOIN dim_payment_method pm ON f.payment_id = pm.payment_id
GROUP BY pm.method_name
ORDER BY usage_count DESC

--Number of repeat customers

SELECT COUNT(*) AS repeat_customers
FROM (
    SELECT customer_id
    FROM fact_sales
    GROUP BY customer_id
    HAVING COUNT(sale_id) > 1
) AS repeat_cust;

--Distribution of sales among employees

SELECT e.full_name, 
COUNT(f.sale_id) AS total_sales, 
SUM(f.quantity * p.price) AS total_revenue
FROM dim_products p
JOIN 
fact_sales f on p.product_id = f.product_id
JOIN 
dim_employees e ON f.employee_id = e.employee_id
GROUP BY e.full_name
ORDER BY total_revenue DESC;

--Gender distribution of customers and purchasing behavior

SELECT g.gender_name, 
       COUNT(DISTINCT c.customer_id) AS num_customers,
       SUM(f.quantity * p.price) AS total_spent,
       AVG(f.quantity * p.price) AS avg_order_value
FROM dim_products p
JOIN fact_sales f ON p.product_id = f.product_id
JOIN dim_customers c ON f.customer_id = c.customer_id
JOIN dim_gender g ON c.gender_id = g.gender_id
GROUP BY g.gender_name;

--Top 5 customers by total spending

SELECT top(5) 
c.full_name, 
SUM(f.quantity * p.price) AS total_spent
FROM dim_products p
JOIN fact_sales f on p.product_id = f.product_id
JOIN dim_customers c ON f.customer_id = c.customer_id
GROUP BY c.full_name
ORDER BY total_spent DESC;

--Most popular product category in each state

WITH state_category_sales AS (
    SELECT s.state_name, p.category, SUM(f.quantity) AS total_qty,
           RANK() OVER (PARTITION BY s.state_name ORDER BY SUM(f.quantity) DESC) AS rnk
    FROM fact_sales f
    JOIN dim_customers c ON f.customer_id = c.customer_id
    JOIN dim_state s ON c.state_id = s.state_id
    JOIN dim_products p ON f.product_id = p.product_id
    GROUP BY s.state_name, p.category
)
SELECT state_name, category, total_qty
FROM state_category_sales
WHERE rnk = 1;

--Percentage of total revenue from each payment method

SELECT pm.method_name,
       SUM(f.quantity * p.price) AS revenue,
       ROUND(SUM(f.quantity * p.price) * 100.0 / (SELECT SUM(f.quantity * p.price) FROM fact_sales f JOIN dim_products p on f.product_id = p.product_id), 2) AS pct_of_total
FROM dim_products p
JOIN fact_sales f on p.product_id = f.product_id
JOIN dim_payment_method pm ON f.payment_id = pm.payment_id
GROUP BY pm.method_name
ORDER BY pct_of_total DESC;

--Average number of items per order

SELECT AVG(quantity) AS avg_items_per_order
FROM fact_sales;

--Revenue from new vs. existing customers

WITH first_purchase AS (
    SELECT customer_id, MIN(sale_date) AS first_order_date
    FROM fact_sales
    GROUP BY customer_id
)
SELECT
    CASE
        WHEN f.sale_date = fp.first_order_date THEN 'New Customer'
        ELSE 'Existing Customer'
    END AS customer_type,
    SUM(f.quantity * p.price) AS revenue
FROM dim_products p
JOIN fact_sales f ON p.product_id = f.product_id
JOIN first_purchase fp ON f.customer_id = fp.customer_id
GROUP BY
    CASE
        WHEN f.sale_date = fp.first_order_date THEN 'New Customer'
        ELSE 'Existing Customer'
    END;

