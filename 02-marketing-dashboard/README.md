# Marketing Performance Dashboard — data dictionary

**Sample data:** generated for portfolio demonstration (seeded simulation). Not a real client.

- Period: 2025-01-01 to 2026-06-30, daily rows, 15 campaigns across Meta Ads, Google Ads, TikTok Ads, Email, Organic/SEO (8,190 rows).
- `spend_bdt` daily spend in BDT (0 for Organic/SEO); `impressions`, `clicks`, `conversions` daily funnel counts; `revenue_bdt` attributed revenue.
- Derived: `ctr` = clicks/impressions, `cpc_bdt` = spend/clicks, `cpa_bdt` = spend/conversions, `roas` = revenue/spend (blank where spend = 0).
