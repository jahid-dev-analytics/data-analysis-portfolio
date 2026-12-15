# SQL Customer Analysis — Data Dictionary

Clearly labelled **sample data** created for portfolio demonstration. Not a real client's data.

## File: customer_orders_data.csv
| Column | Meaning |
|---|---|
| order_id | Unique order ID |
| customer_id | Unique customer ID (3,800 customers) |
| order_date | Order date, Jan 2024–Nov 2026 |
| amount_bdt | Order value in BDT |
| category | Product category |
| channel | Website / Marketplace / Facebook Shop / App |
| region | Customer region |

Reference date for recency/at-risk: 1 Dec 2026. At-risk = 2+ orders, no order in 180+ days.
RFM scores are NTILE(5) quintiles; see analysis_queries.sql.
