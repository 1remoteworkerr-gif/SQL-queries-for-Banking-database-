use classicmodels;

-- Find the customer whose revenue increased the most compared to the previous year.

 with total_revenue as (select
    customerNumber , 
    year(paymentDate) as payment_year ,
    sum(amount) as total_amount
from payments 
group by customerNumber , payment_year),

previous_year as (select
      customerNumber,
      payment_year , 
      total_amount, 
      lag(total_amount)over(partition by customerNumber order by payment_year) as previous_year_revenue
      from total_revenue)
select 
	customerNumber , 
	payment_year , 
    total_amount , 
    previous_year_revenue , 
    (total_amount - previous_year_revenue) as revenue_increase
    from previous_year
where previous_year_revenue is not null
order by total_amount desc
limit 1;
     
---------------------------------------------------------------------------------------------

-- Calculate monthly sales and return

-- Month

-- Revenue

-- Growth % 

WITH monthly_sales AS (
    SELECT
        YEAR(paymentDate) AS year,
        MONTH(paymentDate) AS month,
        SUM(amount) AS revenue
    FROM payments
    GROUP BY YEAR(paymentDate), MONTH(paymentDate
    
),
growth AS (
    SELECT *,
           LAG(revenue) OVER(ORDER BY year, month) AS previous_revenue
    FROM monthly_sales
)

SELECT
    year,
    month,
    revenue,
    previous_revenue,
    ROUND(
        ((revenue - previous_revenue) / previous_revenue) * 100,
        2
    ) AS growth_percentage
FROM growth;

----------------------------------------------------------------------------

-- Find customers whose payment amount is greater than their average payment.

select 
   customerNumber , 
   sum(amount) as total_sum ,
   avg(amount) as average
from payments
group by customerNumber
having total_sum > average;
        
WITH payment_avg AS (
    SELECT
        customerNumber,
        paymentDate,
        amount,
        AVG(amount) OVER(PARTITION BY customerNumber) AS avg_payment
    FROM payments
)

SELECT *
FROM payment_avg
WHERE amount > avg_payment;


----------------------------------------------------------------------------

-- Find products whose selling price is lower than their buy price.(should never happen)

select productLine as flop_product from products 
	where buyPrice > MSRP;


--------------------------------------------------------------------------------------

-- Find customers who have not purchased anything in the last two years.

SELECT
    c.customerNumber,
    c.customerName
FROM customers c
LEFT JOIN orders o
ON c.customerNumber = o.customerNumber
GROUP BY c.customerNumber, c.customerName
HAVING MAX(YEAR(o.orderDate)) < 2004
    OR MAX(YEAR(o.orderDate)) IS NULL;

-----------------------------------------------------------------------------------------

-- Find products that contribute 80% of company revenue.
WITH product_revenue AS (
    SELECT
        productCode,
        SUM(quantityOrdered * priceEach) AS revenue
    FROM orderdetails
    GROUP BY productCode
),

revenue_analysis AS (
    SELECT
        productCode,
        revenue,
        SUM(revenue) OVER(ORDER BY revenue DESC) AS running_revenue,
        SUM(revenue) OVER() AS total_revenue
    FROM product_revenue
)

SELECT
    productCode,
    revenue,
    running_revenue,
    total_revenue,
    ROUND((running_revenue / total_revenue) * 100, 2) AS cumulative_percentage
FROM revenue_analysis
WHERE (running_revenue / total_revenue) <= 0.80
ORDER BY revenue DESC;

--------------------------------------------------------------------------

-- Find the busiest sales representative.

SELECT
    e.employeeNumber,
    CONCAT(e.firstName, ' ', e.lastName) AS sales_representative,
    COUNT(o.orderNumber) AS total_orders
FROM employees e
JOIN customers c
    ON e.employeeNumber = c.salesRepEmployeeNumber
JOIN orders o
    ON c.customerNumber = o.customerNumber
GROUP BY
    e.employeeNumber,
    e.firstName,
    e.lastName
ORDER BY total_orders DESC
LIMIT 1;

----------------------------------------------------------------------------------

-- Find products with the highest revenue but lowest stock.

WITH product_revenue AS (
    SELECT
        productCode,
        SUM(quantityOrdered * priceEach) AS revenue
    FROM orderdetails
    GROUP BY productCode
)

SELECT
    p.productCode,
    p.productName,
    pr.revenue,
    p.quantityInStock
FROM product_revenue pr
JOIN products p
    ON pr.productCode = p.productCode
ORDER BY
    pr.revenue DESC,
    p.quantityInStock ASC;
    
-----------------------------------------------------------------------------------

-- Calculate Average Order Value for every customer.
	
WITH order_value AS (
    SELECT
        orderNumber,
        SUM(quantityOrdered * priceEach) AS order_value
    FROM orderdetails
    GROUP BY orderNumber
),

customer_aov AS (
    SELECT
        o.customerNumber,
        AVG(ov.order_value) AS average_order_value
    FROM orders o
    JOIN order_value ov
        ON o.orderNumber = ov.orderNumber
    GROUP BY o.customerNumber
)

SELECT
    c.customerNumber,
    c.customerName,
    ca.average_order_value
FROM customers c
JOIN customer_aov ca
    ON c.customerNumber = ca.customerNumber
ORDER BY ca.average_order_value DESC;