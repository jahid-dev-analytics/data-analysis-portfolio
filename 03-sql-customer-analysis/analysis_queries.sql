-- ============================================================
-- Portfolio Project 3: SQL Customer Analysis — Jahidul Islam
-- Sample data: customer_orders_data.csv (Jan 2024-Nov 2026)
-- Table assumed: orders(order_id, customer_id, order_date,
--                        amount_bdt, category, channel, region)
-- Reference date for recency: 2026-12-01
-- ============================================================

-- Q1. BUSINESS QUESTION: How many customers buy again, and how
--     much revenue depends on repeat buyers?
WITH per_customer AS (
  SELECT customer_id, COUNT(*) AS orders, SUM(amount_bdt) AS revenue
  FROM orders GROUP BY customer_id
)
SELECT COUNT(*) AS customers,
       SUM(CASE WHEN orders >= 2 THEN 1 ELSE 0 END) AS repeat_customers,
       ROUND(100.0 * AVG(CASE WHEN orders >= 2 THEN 1 ELSE 0 END), 1) AS repeat_rate_pct,
       SUM(CASE WHEN orders >= 2 THEN revenue ELSE 0 END) AS repeat_revenue
FROM per_customer;

-- Q2. BUSINESS QUESTION: Who are our Champions, Loyal, At Risk
--     and Lost customers? (RFM with NTILE quintiles)
WITH rfm AS (
  SELECT customer_id,
         DATE '2026-12-01' - MAX(order_date) AS recency_days,
         COUNT(*) AS frequency,
         SUM(amount_bdt) AS monetary
  FROM orders GROUP BY customer_id
),
scored AS (
  SELECT *,
    6 - NTILE(5) OVER (ORDER BY recency_days) AS r_score,  -- recent = 5
    NTILE(5) OVER (ORDER BY frequency, customer_id) AS f_score,
    NTILE(5) OVER (ORDER BY monetary, customer_id) AS m_score
  FROM rfm
),
segmented AS (
  SELECT *,
    CASE
      WHEN r_score >= 4 AND f_score >= 4 AND r_score + f_score + m_score >= 13 THEN 'Champions'
      WHEN r_score >= 3 AND f_score >= 4 THEN 'Loyal'
      WHEN r_score >= 4 AND f_score <= 2 THEN 'New / Promising'
      WHEN r_score <= 2 AND f_score >= 3 THEN 'At Risk'
      WHEN r_score = 1 AND f_score <= 2 THEN 'Lost'
      ELSE 'Regular'
    END AS segment
  FROM scored
)
SELECT segment, COUNT(*) AS customers, SUM(monetary) AS revenue,
       ROUND(100.0 * SUM(monetary) / SUM(SUM(monetary)) OVER (), 1) AS revenue_share_pct,
       ROUND(AVG(monetary)) AS avg_lifetime_value
FROM segmented GROUP BY segment ORDER BY revenue DESC;

-- Q3. BUSINESS QUESTION: Do new cohorts stick? Cohort retention
--     heatmap data (first-purchase month x months since).
WITH firsts AS (
  SELECT customer_id, DATE_TRUNC('month', MIN(order_date)) AS cohort_month
  FROM orders GROUP BY customer_id
),
activity AS (
  SELECT f.cohort_month, o.customer_id,
         (EXTRACT(YEAR FROM o.order_date) - EXTRACT(YEAR FROM f.cohort_month)) * 12
         + EXTRACT(MONTH FROM o.order_date) - EXTRACT(MONTH FROM f.cohort_month) AS period
  FROM orders o JOIN firsts f USING (customer_id)
),
sizes AS (SELECT cohort_month, COUNT(*) AS cohort_size FROM firsts GROUP BY 1)
SELECT a.cohort_month, a.period,
       COUNT(DISTINCT a.customer_id) AS active_customers,
       ROUND(100.0 * COUNT(DISTINCT a.customer_id) / s.cohort_size, 1) AS retention_pct
FROM activity a JOIN sizes s USING (cohort_month)
GROUP BY a.cohort_month, a.period, s.cohort_size
ORDER BY a.cohort_month, a.period;

-- Q4. BUSINESS QUESTION: How concentrated is revenue?
--     (Pareto: cumulative share with a running window sum)
WITH per_customer AS (
  SELECT customer_id, SUM(amount_bdt) AS revenue
  FROM orders GROUP BY customer_id
),
ranked AS (
  SELECT customer_id, revenue,
         ROW_NUMBER() OVER (ORDER BY revenue DESC) AS rn,
         COUNT(*) OVER () AS total_customers,
         SUM(revenue) OVER (ORDER BY revenue DESC) AS cum_revenue,
         SUM(revenue) OVER () AS total_revenue
  FROM per_customer
)
SELECT ROUND(100.0 * rn / total_customers, 1) AS top_customer_pct,
       ROUND(100.0 * cum_revenue / total_revenue, 1) AS cumulative_revenue_pct
FROM ranked
WHERE rn IN (total_customers / 10, total_customers / 5, total_customers / 2);

-- Q5. BUSINESS QUESTION: How fast must we win the second order?
--     (LAG window function for time-to-second-order)
WITH sequenced AS (
  SELECT customer_id, order_date,
         ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date) AS order_no,
         LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date) AS prev_date
  FROM orders
)
SELECT COUNT(*) AS repeat_customers,
       PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY order_date - prev_date) AS median_days_to_second,
       ROUND(100.0 * AVG(CASE WHEN order_date - prev_date <= 90 THEN 1 ELSE 0 END), 1) AS pct_second_within_90d
FROM sequenced WHERE order_no = 2;

-- Q6. BUSINESS QUESTION: Which repeat buyers are going quiet?
--     At-risk = bought 2+ times, nothing in 180+ days.
WITH per_customer AS (
  SELECT customer_id, COUNT(*) AS orders, SUM(amount_bdt) AS revenue,
         MAX(order_date) AS last_order
  FROM orders GROUP BY customer_id
)
SELECT COUNT(*) AS at_risk_customers, SUM(revenue) AS revenue_at_risk,
       ROUND(AVG(revenue)) AS avg_lifetime_value
FROM per_customer
WHERE orders >= 2 AND DATE '2026-12-01' - last_order > 180;

-- Q7. BUSINESS QUESTION: Is acquisition quality improving?
--     Repeat rate by acquisition quarter (mature cohorts only).
WITH per_customer AS (
  SELECT customer_id, MIN(order_date) AS first_order, COUNT(*) AS orders
  FROM orders GROUP BY customer_id
)
SELECT DATE_TRUNC('quarter', first_order) AS acquisition_quarter,
       COUNT(*) AS customers,
       ROUND(100.0 * AVG(CASE WHEN orders >= 2 THEN 1 ELSE 0 END), 1) AS repeat_rate_pct
FROM per_customer
WHERE first_order <= DATE '2026-06-01'   -- at least 6 months to repeat
GROUP BY 1 ORDER BY 1;
