-- E-commerce Sales Analysis (PostgreSQL / MySQL style)
-- Table: ecommerce_sales (see ecommerce_sales_data.csv)

-- 1) Executive KPIs
SELECT COUNT(*) AS orders,
       SUM(revenue_bdt) AS revenue_bdt,
       SUM(profit_bdt) AS profit_bdt,
       SUM(profit_bdt) * 1.0 / NULLIF(SUM(revenue_bdt),0) AS profit_margin,
       AVG(CASE WHEN order_status='Completed' THEN net_sales_bdt END) AS avg_order_value,
       AVG(CASE WHEN order_status='Returned' THEN 1.0 ELSE 0 END) AS return_rate
FROM ecommerce_sales;

-- 2) Monthly trend with month-over-month growth
WITH monthly AS (
  SELECT DATE_TRUNC('month', order_date) AS month,
         SUM(revenue_bdt) AS revenue, SUM(profit_bdt) AS profit
  FROM ecommerce_sales GROUP BY 1
)
SELECT month, revenue, profit,
       revenue * 1.0 / NULLIF(LAG(revenue) OVER (ORDER BY month),0) - 1 AS revenue_growth
FROM monthly ORDER BY month;

-- 3) Category performance
SELECT category, COUNT(*) AS orders, SUM(revenue_bdt) AS revenue,
       SUM(profit_bdt) AS profit,
       SUM(profit_bdt)*1.0/NULLIF(SUM(revenue_bdt),0) AS margin,
       AVG(CASE WHEN order_status='Returned' THEN 1.0 ELSE 0 END) AS return_rate
FROM ecommerce_sales GROUP BY category ORDER BY profit DESC;

-- 4) Region and channel performance
SELECT region, channel, COUNT(*) AS orders, SUM(revenue_bdt) AS revenue,
       SUM(profit_bdt) AS profit
FROM ecommerce_sales GROUP BY region, channel ORDER BY profit DESC;

-- 5) Top products by profit
SELECT category, product, SUM(quantity) AS units, SUM(revenue_bdt) AS revenue,
       SUM(profit_bdt) AS profit
FROM ecommerce_sales GROUP BY category, product ORDER BY profit DESC LIMIT 10;

-- 6) Discount impact: does discounting create profit or only revenue?
SELECT CASE WHEN discount_pct=0 THEN '0%'
            WHEN discount_pct<=10 THEN '1-10%'
            WHEN discount_pct<=20 THEN '11-20%' ELSE '21%+' END AS discount_band,
       COUNT(*) AS orders, SUM(revenue_bdt) AS revenue, SUM(profit_bdt) AS profit,
       SUM(profit_bdt)*1.0/NULLIF(SUM(revenue_bdt),0) AS margin,
       AVG(CASE WHEN order_status='Returned' THEN 1.0 ELSE 0 END) AS return_rate
FROM ecommerce_sales GROUP BY 1 ORDER BY MIN(discount_pct);
