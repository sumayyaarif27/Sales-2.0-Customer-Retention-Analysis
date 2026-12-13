-- =====================================================================
-- SALES 2.0: Customer Retention, Churn & Revenue Loss Analysis
-- SQLite queries | Table: sales (from superstore_for_sql.csv)
-- Previous period = 2016, Current period = 2017
-- Dates are stored as text YYYY-MM-DD, so SUBSTR(Order_Date,1,4) = year
-- =====================================================================

-- 01. Overall KPIs: sales, profit, orders, customers, AOV, margin
SELECT
    ROUND(SUM(Sales), 2)                            AS total_sales,
    ROUND(SUM(Profit), 2)                           AS total_profit,
    COUNT(DISTINCT Order_ID)                        AS total_orders,
    COUNT(DISTINCT Customer_ID)                     AS total_customers,
    ROUND(SUM(Sales) / COUNT(DISTINCT Order_ID), 2) AS avg_order_value,
    ROUND(100.0 * SUM(Profit) / SUM(Sales), 2)      AS profit_margin_pct
FROM sales;

-- 02. Active customers, orders and sales by year
SELECT
    SUBSTR(Order_Date, 1, 4)    AS year,
    COUNT(DISTINCT Customer_ID) AS active_customers,
    COUNT(DISTINCT Order_ID)    AS orders,
    ROUND(SUM(Sales), 2)        AS sales
FROM sales
GROUP BY SUBSTR(Order_Date, 1, 4)
ORDER BY year;

-- 03. Retained / Lost customers + Retention and Churn Rate (2016 vs 2017)
WITH prev AS (
    SELECT DISTINCT Customer_ID FROM sales WHERE SUBSTR(Order_Date,1,4) = '2016'
),
curr AS (
    SELECT DISTINCT Customer_ID FROM sales WHERE SUBSTR(Order_Date,1,4) = '2017'
)
SELECT
    (SELECT COUNT(*) FROM prev) AS customers_2016,
    (SELECT COUNT(*) FROM curr) AS customers_2017,
    (SELECT COUNT(*) FROM prev WHERE Customer_ID IN (SELECT Customer_ID FROM curr))     AS retained,
    (SELECT COUNT(*) FROM prev WHERE Customer_ID NOT IN (SELECT Customer_ID FROM curr)) AS lost,
    (SELECT COUNT(*) FROM curr WHERE Customer_ID NOT IN (SELECT Customer_ID FROM prev)) AS not_in_2016,
    ROUND(100.0 * (SELECT COUNT(*) FROM prev WHERE Customer_ID IN (SELECT Customer_ID FROM curr))
          / (SELECT COUNT(*) FROM prev), 2) AS retention_rate_pct,
    ROUND(100.0 * (SELECT COUNT(*) FROM prev WHERE Customer_ID NOT IN (SELECT Customer_ID FROM curr))
          / (SELECT COUNT(*) FROM prev), 2) AS churn_rate_pct;

-- 04. Lost customers: count, historical (2016) sales, share of 2016 sales
WITH prev AS (
    SELECT Customer_ID, SUM(Sales) AS prev_sales FROM sales
    WHERE SUBSTR(Order_Date,1,4) = '2016' GROUP BY Customer_ID
),
curr AS (
    SELECT DISTINCT Customer_ID FROM sales WHERE SUBSTR(Order_Date,1,4) = '2017'
),
lost AS (
    SELECT * FROM prev WHERE Customer_ID NOT IN (SELECT Customer_ID FROM curr)
)
SELECT
    COUNT(*)                  AS lost_customers,
    ROUND(SUM(prev_sales), 2) AS lost_customers_2016_sales,
    ROUND(100.0 * SUM(prev_sales) /
        (SELECT SUM(Sales) FROM sales WHERE SUBSTR(Order_Date,1,4) = '2016'), 2) AS pct_of_2016_sales
FROM lost;

-- 05. Top 10 lost customers by 2016 (historical) sales
WITH prev AS (
    SELECT Customer_ID, Customer_Name,
           ROUND(SUM(Sales), 2)     AS sales_2016,
           COUNT(DISTINCT Order_ID) AS orders_2016
    FROM sales WHERE SUBSTR(Order_Date,1,4) = '2016'
    GROUP BY Customer_ID, Customer_Name
),
curr AS (
    SELECT DISTINCT Customer_ID FROM sales WHERE SUBSTR(Order_Date,1,4) = '2017'
),
lost AS (
    SELECT * FROM prev WHERE Customer_ID NOT IN (SELECT Customer_ID FROM curr)
)
SELECT
    l.Customer_ID, l.Customer_Name, l.sales_2016, 0 AS sales_2017, l.orders_2016,
    (SELECT MAX(Order_Date) FROM sales s WHERE s.Customer_ID = l.Customer_ID) AS last_purchase_date,
    ROUND((SELECT SUM(Sales) FROM sales s WHERE s.Customer_ID = l.Customer_ID), 2) AS lifetime_sales,
    'Lost' AS status,
    ROUND(0 - l.sales_2016, 2) AS revenue_difference
FROM lost l
ORDER BY l.sales_2016 DESC
LIMIT 10;

-- 06. Lost customers and lost sales by Region
-- NOTE: a customer can buy in several regions, so customer counts overlap
-- across regions, but lost sales add up exactly.
WITH curr AS (
    SELECT DISTINCT Customer_ID FROM sales WHERE SUBSTR(Order_Date,1,4) = '2017'
)
SELECT
    Region,
    COUNT(DISTINCT Customer_ID) AS customers_2016,
    COUNT(DISTINCT CASE WHEN Customer_ID NOT IN (SELECT Customer_ID FROM curr) THEN Customer_ID END) AS lost_customers,
    ROUND(SUM(CASE WHEN Customer_ID NOT IN (SELECT Customer_ID FROM curr) THEN Sales END), 2) AS lost_sales_2016,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN Customer_ID NOT IN (SELECT Customer_ID FROM curr) THEN Customer_ID END)
          / COUNT(DISTINCT Customer_ID), 1) AS churn_pct
FROM sales
WHERE SUBSTR(Order_Date,1,4) = '2016'
GROUP BY Region
ORDER BY lost_sales_2016 DESC;

-- 07. Lost customers and lost sales by Category (same overlap note as 06)
WITH curr AS (
    SELECT DISTINCT Customer_ID FROM sales WHERE SUBSTR(Order_Date,1,4) = '2017'
)
SELECT
    Category,
    COUNT(DISTINCT Customer_ID) AS customers_2016,
    COUNT(DISTINCT CASE WHEN Customer_ID NOT IN (SELECT Customer_ID FROM curr) THEN Customer_ID END) AS lost_customers,
    ROUND(SUM(CASE WHEN Customer_ID NOT IN (SELECT Customer_ID FROM curr) THEN Sales END), 2) AS lost_sales_2016,
    ROUND(100.0 * SUM(CASE WHEN Customer_ID NOT IN (SELECT Customer_ID FROM curr) THEN Sales END)
          / SUM(Sales), 1) AS pct_of_category_sales
FROM sales
WHERE SUBSTR(Order_Date,1,4) = '2016'
GROUP BY Category
ORDER BY lost_sales_2016 DESC;

-- 08. Lost customers and lost sales by Segment (each customer has one segment)
WITH curr AS (
    SELECT DISTINCT Customer_ID FROM sales WHERE SUBSTR(Order_Date,1,4) = '2017'
)
SELECT
    Segment,
    COUNT(DISTINCT Customer_ID) AS customers_2016,
    COUNT(DISTINCT CASE WHEN Customer_ID NOT IN (SELECT Customer_ID FROM curr) THEN Customer_ID END) AS lost_customers,
    ROUND(SUM(CASE WHEN Customer_ID NOT IN (SELECT Customer_ID FROM curr) THEN Sales END), 2) AS lost_sales_2016,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN Customer_ID NOT IN (SELECT Customer_ID FROM curr) THEN Customer_ID END)
          / COUNT(DISTINCT Customer_ID), 1) AS churn_pct
FROM sales
WHERE SUBSTR(Order_Date,1,4) = '2016'
GROUP BY Segment
ORDER BY lost_sales_2016 DESC;

-- 09. Purchase frequency: how many customers placed 1, 2, 3... orders (all years)
WITH cust_orders AS (
    SELECT Customer_ID, COUNT(DISTINCT Order_ID) AS orders
    FROM sales GROUP BY Customer_ID
)
SELECT orders AS orders_placed, COUNT(*) AS customers
FROM cust_orders
GROUP BY orders
ORDER BY orders;

-- 10. CUSTOMER-LEVEL COMPARISON TABLE (export this to CSV for Power BI)
-- Status rules (2016 = previous, 2017 = current):
--   Retained  : bought in 2016 and 2017
--   Lost      : bought in 2016, not in 2017
--   Returning : not in 2016, bought in 2017, but had bought before 2016
--   New       : first-ever purchase in 2017
--   Inactive before 2016 : no purchase in 2016 or 2017
WITH y AS (
    SELECT
        Customer_ID, Customer_Name, MAX(Segment) AS Segment,
        ROUND(SUM(CASE WHEN SUBSTR(Order_Date,1,4) = '2016' THEN Sales ELSE 0 END), 2) AS sales_2016,
        ROUND(SUM(CASE WHEN SUBSTR(Order_Date,1,4) = '2017' THEN Sales ELSE 0 END), 2) AS sales_2017,
        ROUND(SUM(CASE WHEN SUBSTR(Order_Date,1,4) < '2016' THEN Sales ELSE 0 END), 2) AS sales_before_2016,
        MAX(Order_Date) AS last_purchase_date,
        ROUND(SUM(Sales), 2) AS lifetime_sales
    FROM sales
    GROUP BY Customer_ID, Customer_Name
)
SELECT
    Customer_ID, Customer_Name, Segment,
    sales_2016, sales_2017,
    ROUND(sales_2017 - sales_2016, 2) AS revenue_difference,
    last_purchase_date, lifetime_sales,
    CASE
        WHEN sales_2016 > 0 AND sales_2017 > 0 THEN 'Retained'
        WHEN sales_2016 > 0 AND sales_2017 = 0 THEN 'Lost'
        WHEN sales_2016 = 0 AND sales_2017 > 0 AND sales_before_2016 > 0 THEN 'Returning'
        WHEN sales_2016 = 0 AND sales_2017 > 0 THEN 'New'
        ELSE 'Inactive before 2016'
    END AS customer_status
FROM y
ORDER BY customer_status, sales_2016 DESC;
