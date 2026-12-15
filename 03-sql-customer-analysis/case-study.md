# SQL Customer Analysis

**Portfolio Project 03 — Jahidul Islam**
Tools: SQL · Excel · Python · HTML/CSS/JavaScript

## Business problem
Total sales hide who actually creates value. A store needs to know which customers
buy again, which segments carry revenue, when new customers drop off, and which
repeat buyers are quietly going inactive — before spending more on acquisition.

## Data
Clearly labelled **sample data** created for portfolio demonstration:
14,359 orders from 3,800 customers, Jan 2024–Nov 2026, with order
date, amount (BDT), category, channel and region. It is not a real client's data.

## Headline results
- Revenue: **BDT 48,384,390**; average lifetime value **BDT 12,732** (median BDT 6,635)
- Repeat rate: **60.7%** (2,305 of 3,800 customers bought again)
- Top 20% of customers = **60.4% of revenue**; top 10% = 40.6%
- Champions: 18.1% of customers, **49.1% of revenue**
- Cohort retention: 16.3% reorder in month 1, then a loyal core holds ~16.1% at month 12
- Median time to second order: **73 days**; 57.7% of repeat buyers return within 90 days
- At-risk repeat buyers (no order in 180+ days): 508 customers holding **13.0% of lifetime revenue**

## Method (SQL-first)
RFM segmentation with NTILE(5) quintiles, cohort retention by first-purchase month,
Pareto revenue concentration with running window sums, time-to-second-order with
LAG, and repeat rate by acquisition quarter — each query in `analysis_queries.sql`
states its business question. Python validated every number; Excel presents it.

## Recommendations
1. Protect Champions with early access and service priority — they carry half of revenue.
2. Win the second order inside 90 days: onboarding offers timed to the 73-day median.
3. Run a win-back campaign for the 508 at-risk repeat buyers before buying new traffic.
4. Stop discounting Lost customers; reallocate that budget to New/Promising second-order offers.
5. Report repeat rate, cohort month-1 retention and at-risk revenue monthly, not sales alone.

## Files
- `index.html` — interactive dashboard with channel/region filters
- `sql_customer_analysis.xlsx` — Excel dashboard, RFM, cohort heatmap, concentration, data
- `customer_orders_data.csv` — dataset
- `analysis_queries.sql` — SQL with CTEs and window functions
- `dashboard_preview.png` — portfolio thumbnail
