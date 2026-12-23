-- ============================================================================
-- Project      : Instacart Market Basket Analysis
-- Day          : Day 3 - Exploratory Data Analysis (EDA)
-- File         : 02_order_distribution_eda.sql
-- Database     : instacart_db (PostgreSQL 17+ / pgAdmin 4)
-- Purpose      : Explore the statistical distribution of orders per customer,
--                ordering intervals (days_since_prior_order), day-of-week
--                volume, and hour-of-day volume.
-- ============================================================================

-- 1. Distribution Summary: Total Orders per Customer (across all eval_sets)
WITH user_orders AS (
    SELECT
        user_id,
        COUNT(*) AS total_orders
    FROM instacart.orders
    GROUP BY user_id
)
SELECT
    COUNT(*) AS total_customers,
    MIN(total_orders) AS min_orders,
    PERCENTILE_CONT(0.10) WITHIN GROUP (ORDER BY total_orders) AS p10_orders,
    PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY total_orders) AS p25_orders,
    PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY total_orders) AS median_orders,
    ROUND(AVG(total_orders), 2) AS mean_orders,
    ROUND(STDDEV_POP(total_orders), 2) AS stddev_orders,
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY total_orders) AS p75_orders,
    PERCENTILE_CONT(0.90) WITHIN GROUP (ORDER BY total_orders) AS p90_orders,
    PERCENTILE_CONT(0.95) WITHIN GROUP (ORDER BY total_orders) AS p95_orders,
    PERCENTILE_CONT(0.99) WITHIN GROUP (ORDER BY total_orders) AS p99_orders,
    MAX(total_orders) AS max_orders
FROM user_orders;

-- 2. Bucketed Orders-per-Customer Distribution (including 100-order cap check)
WITH user_orders AS (
    SELECT
        user_id,
        COUNT(*) AS total_orders
    FROM instacart.orders
    GROUP BY user_id
),
bucketed AS (
    SELECT
        CASE
            WHEN total_orders < 4  THEN '01. 1-3 orders'
            WHEN total_orders <= 9 THEN '02. 4-9 orders'
            WHEN total_orders <= 19 THEN '03. 10-19 orders'
            WHEN total_orders <= 39 THEN '04. 20-39 orders'
            WHEN total_orders <= 59 THEN '05. 40-59 orders'
            WHEN total_orders <= 99 THEN '06. 60-99 orders'
            ELSE '07. 100 orders (cap)'
        END AS order_count_bucket,
        total_orders
    FROM user_orders
)
SELECT
    order_count_bucket,
    COUNT(*) AS customer_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_customers,
    SUM(total_orders) AS orders_in_bucket,
    ROUND(100.0 * SUM(total_orders) / SUM(SUM(total_orders)) OVER (), 2) AS pct_of_orders
FROM bucketed
GROUP BY order_count_bucket
ORDER BY order_count_bucket;

-- 3. Order Volume Distribution by Day of Week (Kaggle convention: 0 = Sun ... 6 = Sat)
SELECT
    order_dow,
    CASE order_dow
        WHEN 0 THEN 'Sunday'
        WHEN 1 THEN 'Monday'
        WHEN 2 THEN 'Tuesday'
        WHEN 3 THEN 'Wednesday'
        WHEN 4 THEN 'Thursday'
        WHEN 5 THEN 'Friday'
        WHEN 6 THEN 'Saturday'
    END AS day_name,
    COUNT(*) AS order_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_orders
FROM instacart.orders
GROUP BY order_dow
ORDER BY order_dow;

-- 4. Order Volume Distribution by Hour of Day (summary grouped into 4-hour blocks)
SELECT
    CASE
        WHEN order_hour_of_day BETWEEN 0  AND 3  THEN '00-03 (Late Night)'
        WHEN order_hour_of_day BETWEEN 4  AND 7  THEN '04-07 (Early Morning)'
        WHEN order_hour_of_day BETWEEN 8  AND 11 THEN '08-11 (Morning)'
        WHEN order_hour_of_day BETWEEN 12 AND 15 THEN '12-15 (Afternoon)'
        WHEN order_hour_of_day BETWEEN 16 AND 19 THEN '16-19 (Evening)'
        ELSE '20-23 (Night)'
    END AS hour_block,
    COUNT(*) AS order_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_orders
FROM instacart.orders
GROUP BY 1
ORDER BY 1;

-- 5. Ordering Interval Distribution (days_since_prior_order, non-null repeat orders)
--    Note: Kaggle right-censors values at 30.0 days (30+ days).
SELECT
    COUNT(*) AS repeat_orders_measured,
    MIN(days_since_prior_order) AS min_days,
    PERCENTILE_CONT(0.10) WITHIN GROUP (ORDER BY days_since_prior_order) AS p10_days,
    PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY days_since_prior_order) AS p25_days,
    PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY days_since_prior_order) AS median_days,
    ROUND(AVG(days_since_prior_order), 2) AS mean_days,
    ROUND(STDDEV_POP(days_since_prior_order), 2) AS stddev_days,
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY days_since_prior_order) AS p75_days,
    PERCENTILE_CONT(0.90) WITHIN GROUP (ORDER BY days_since_prior_order) AS p90_days,
    MAX(days_since_prior_order) AS max_days,
    ROUND(100.0 * COUNT(*) FILTER (WHERE days_since_prior_order = 30.0) / COUNT(*), 2) AS pct_at_30d_cap
FROM instacart.orders
WHERE days_since_prior_order IS NOT NULL;
