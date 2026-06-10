-- ==========================================
-- Advanced SQL Queries
-- ==========================================

-- Query 1: Rank customers by total revenue within each region

SELECT
    region,
    customer_name,
    SUM(sales) AS total_revenue,
    RANK() OVER (
        PARTITION BY region
        ORDER BY SUM(sales) DESC
    ) AS revenue_rank
FROM superstore
GROUP BY region, customer_name;

-- Query 2: Running total of monthly sales using SUM() OVER

SELECT
    DATE_TRUNC('month', order_date) AS month,
    SUM(sales) AS monthly_sales,
    SUM(SUM(sales)) OVER (
        ORDER BY DATE_TRUNC('month', order_date)
    ) AS running_total_sales
FROM superstore
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month;

-- Query 3: Month-over-month sales change using LAG()

WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', order_date) AS month,
        SUM(sales) AS total_sales
    FROM superstore
    GROUP BY DATE_TRUNC('month', order_date)
)

SELECT
    month,
    total_sales,
    LAG(total_sales) OVER (ORDER BY month) AS previous_month_sales,
    total_sales - LAG(total_sales) OVER (ORDER BY month) AS sales_change
FROM monthly_sales
ORDER BY month;

-- Query 4: Top 3 products by sales within each category

WITH product_sales AS (
    SELECT
        category,
        product_name,
        SUM(sales) AS total_sales,
        ROW_NUMBER() OVER (
            PARTITION BY category
            ORDER BY SUM(sales) DESC
        ) AS row_num
    FROM superstore
    GROUP BY category, product_name
)

SELECT
    category,
    product_name,
    total_sales
FROM product_sales
WHERE row_num <= 3
ORDER BY category, total_sales DESC;

-- Query 5: 3-month rolling average of sales

WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', order_date) AS month,
        SUM(sales) AS total_sales
    FROM superstore
    GROUP BY DATE_TRUNC('month', order_date)
)

SELECT
    month,
    total_sales,
    AVG(total_sales) OVER (
        ORDER BY month
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS rolling_3_month_avg
FROM monthly_sales
ORDER BY month;