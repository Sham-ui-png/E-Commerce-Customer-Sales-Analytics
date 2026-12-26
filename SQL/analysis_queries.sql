
-- =====================================================
-- PROJECT: E-Commerce Customer & Sales Analytics
-- FILE: analysis_queries.sql
-- =====================================================

USE ecommerce_analytics;


-- Q1. Display all records

SELECT *
FROM retail_transactions;


-- Q2. Display first 10 records

SELECT *
FROM retail_transactions
LIMIT 10;


-- Q3. Find total number of transactions

SELECT
    COUNT(*) AS total_transactions
FROM retail_transactions;


-- Q4. Find total unique customers

SELECT
    COUNT(DISTINCT CustomerID) AS total_customers
FROM retail_transactions
WHERE CustomerID IS NOT NULL;


-- Q5. Find total unique products

SELECT
    COUNT(DISTINCT StockCode) AS total_products
FROM retail_transactions;


-- Q6. Find total unique invoices

SELECT
    COUNT(DISTINCT InvoiceNo) AS total_invoices
FROM retail_transactions;


-- Q7. Find all transactions from United Kingdom

SELECT *
FROM retail_transactions
WHERE Country = 'United Kingdom'
LIMIT 100;


-- Q8. Find products with quantity greater than 10

SELECT *
FROM retail_transactions
WHERE Quantity > 10
AND Is_Cancelled = 0
ORDER BY Quantity DESC;


-- Q9. Find products with unit price greater than 100

SELECT *
FROM retail_transactions
WHERE UnitPrice > 100
AND Is_Cancelled = 0
ORDER BY UnitPrice DESC;


-- Q10. Find transactions during 2011

SELECT *
FROM retail_transactions
WHERE InvoiceDate >= '2011-01-01'
AND InvoiceDate < '2012-01-01'
ORDER BY InvoiceDate;


-- Q11. Calculate total sales revenue

SELECT
    ROUND(SUM(Revenue), 2) AS total_revenue
FROM retail_transactions
WHERE Is_Cancelled = 0;


-- Q12. Calculate total products sold

SELECT
    SUM(Quantity) AS total_units_sold
FROM retail_transactions
WHERE Is_Cancelled = 0
AND Quantity > 0;


-- Q13. Calculate average order value

SELECT
    ROUND(
        SUM(Revenue) /
        NULLIF(COUNT(DISTINCT InvoiceNo), 0),
        2
    ) AS average_order_value
FROM retail_transactions
WHERE Is_Cancelled = 0;


-- Q14. Find monthly revenue

SELECT

    Year,

    Month,

    Month_Name,

    ROUND(SUM(Revenue), 2) AS monthly_revenue

FROM retail_transactions

WHERE Is_Cancelled = 0

GROUP BY
    Year,
    Month,
    Month_Name

ORDER BY
    Year,
    Month;


-- Q15. Find yearly revenue

SELECT

    Year,

    ROUND(SUM(Revenue), 2) AS yearly_revenue

FROM retail_transactions

WHERE Is_Cancelled = 0

GROUP BY Year

ORDER BY Year;


-- Q16. Find daily revenue

SELECT

    DATE(InvoiceDate) AS sales_date,

    ROUND(SUM(Revenue), 2) AS daily_revenue

FROM retail_transactions

WHERE Is_Cancelled = 0

GROUP BY DATE(InvoiceDate)

ORDER BY sales_date;


-- Q17. Find top 10 best-selling products

SELECT

    StockCode,

    MAX(Description) AS product_name,

    SUM(Quantity) AS total_quantity_sold

FROM retail_transactions

WHERE Is_Cancelled = 0
AND Quantity > 0

GROUP BY StockCode

ORDER BY total_quantity_sold DESC

LIMIT 10;


-- Q18. Find top 10 revenue-generating products

SELECT

    StockCode,

    MAX(Description) AS product_name,

    ROUND(SUM(Revenue), 2) AS product_revenue

FROM retail_transactions

WHERE Is_Cancelled = 0

GROUP BY StockCode

ORDER BY product_revenue DESC

LIMIT 10;


-- Q19. Find top 10 customers by spending

SELECT

    CustomerID,

    ROUND(SUM(Revenue), 2) AS total_spending

FROM retail_transactions

WHERE CustomerID IS NOT NULL
AND Is_Cancelled = 0

GROUP BY CustomerID

ORDER BY total_spending DESC

LIMIT 10;


-- Q20. Find customers who made more than 5 purchases

SELECT

    CustomerID,

    COUNT(DISTINCT InvoiceNo) AS total_purchases

FROM retail_transactions

WHERE CustomerID IS NOT NULL
AND Is_Cancelled = 0

GROUP BY CustomerID

HAVING COUNT(DISTINCT InvoiceNo) > 5

ORDER BY total_purchases DESC;


-- Q21. Calculate average customer spending

SELECT

    ROUND(AVG(customer_revenue), 2)
        AS average_customer_spending

FROM (

    SELECT

        CustomerID,

        SUM(Revenue) AS customer_revenue

    FROM retail_transactions

    WHERE CustomerID IS NOT NULL
    AND Is_Cancelled = 0

    GROUP BY CustomerID

) AS customer_sales;


-- Q22. Find repeat customers

SELECT

    CustomerID,

    COUNT(DISTINCT InvoiceNo) AS purchase_count

FROM retail_transactions

WHERE CustomerID IS NOT NULL
AND Is_Cancelled = 0

GROUP BY CustomerID

HAVING COUNT(DISTINCT InvoiceNo) > 1

ORDER BY purchase_count DESC;


-- Q23. Find each customer's first purchase date

SELECT

    CustomerID,

    MIN(InvoiceDate) AS first_purchase_date

FROM retail_transactions

WHERE CustomerID IS NOT NULL
AND Is_Cancelled = 0

GROUP BY CustomerID

ORDER BY first_purchase_date;


-- Q24. Find each customer's last purchase date

SELECT

    CustomerID,

    MAX(InvoiceDate) AS last_purchase_date

FROM retail_transactions

WHERE CustomerID IS NOT NULL
AND Is_Cancelled = 0

GROUP BY CustomerID

ORDER BY last_purchase_date DESC;


-- Q25. Calculate revenue by country

SELECT

    Country,

    ROUND(SUM(Revenue), 2) AS total_revenue

FROM retail_transactions

WHERE Is_Cancelled = 0

GROUP BY Country

ORDER BY total_revenue DESC;


-- Q26. Find top 10 countries by customer count

SELECT

    Country,

    COUNT(DISTINCT CustomerID) AS total_customers

FROM retail_transactions

WHERE CustomerID IS NOT NULL
AND Is_Cancelled = 0

GROUP BY Country

ORDER BY total_customers DESC

LIMIT 10;


-- Q27. Find country-wise products sold

SELECT

    Country,

    SUM(Quantity) AS total_units_sold

FROM retail_transactions

WHERE Is_Cancelled = 0
AND Quantity > 0

GROUP BY Country

ORDER BY total_units_sold DESC;


-- Q28. Analyze cancelled orders

SELECT

    COUNT(DISTINCT InvoiceNo) AS cancelled_invoices,

    COUNT(*) AS cancelled_records,

    ROUND(SUM(ABS(Revenue)), 2)
        AS cancelled_revenue_value

FROM retail_transactions

WHERE Is_Cancelled = 1;


-- Q29. Rank top 10 customers using DENSE_RANK()

WITH customer_revenue AS (

    SELECT

        CustomerID,

        SUM(Revenue) AS total_revenue

    FROM retail_transactions

    WHERE CustomerID IS NOT NULL
    AND Is_Cancelled = 0

    GROUP BY CustomerID

),

customer_ranking AS (

    SELECT

        CustomerID,

        ROUND(total_revenue, 2) AS total_revenue,

        DENSE_RANK() OVER (
            ORDER BY total_revenue DESC
        ) AS customer_rank

    FROM customer_revenue

)

SELECT *

FROM customer_ranking

WHERE customer_rank <= 10

ORDER BY customer_rank;


-- Q30. Calculate monthly revenue growth percentage

WITH monthly_sales AS (

    SELECT

        STR_TO_DATE(
            CONCAT(Year, '-', LPAD(Month, 2, '0'), '-01'),
            '%Y-%m-%d'
        ) AS sales_month,

        SUM(Revenue) AS monthly_revenue

    FROM retail_transactions

    WHERE Is_Cancelled = 0

    GROUP BY Year, Month

),

revenue_growth AS (

    SELECT

        sales_month,

        monthly_revenue,

        LAG(monthly_revenue) OVER (
            ORDER BY sales_month
        ) AS previous_month_revenue

    FROM monthly_sales

)

SELECT

    DATE_FORMAT(sales_month, '%Y-%m') AS month,

    ROUND(monthly_revenue, 2) AS monthly_revenue,

    ROUND(previous_month_revenue, 2)
        AS previous_month_revenue,

    ROUND(

        (
            (monthly_revenue - previous_month_revenue)

            / NULLIF(previous_month_revenue, 0)

        ) * 100,

        2

    ) AS growth_percentage

FROM revenue_growth

ORDER BY sales_month;


-- =====================================================
-- END OF ANALYSIS QUERIES
-- =====================================================
