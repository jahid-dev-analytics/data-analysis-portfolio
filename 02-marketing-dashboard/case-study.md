# Marketing Performance Dashboard

**Portfolio Project 02 — Jahidul Islam**
Tools: Excel · SQL · Python · HTML/CSS/JavaScript

## Business problem
A business can see ad spend and total sales, but that does not show which channels and campaigns actually return profit, where budget is wasted on low-ROAS campaigns, or where the funnel leaks between impression, click and conversion.

## Data
Clearly labelled **sample data** created for portfolio demonstration: 8,190 daily campaign rows from January 2025 to June 2026 across Meta Ads, Google Ads, TikTok Ads, Email and Organic/SEO, with spend, impressions, clicks, conversions and attributed revenue. It is not presented as a real client's data.

## Headline results
- Spend: **BDT 15,071,599**
- Revenue: **BDT 56,339,429**
- Blended ROAS: **3.74x**
- Conversions: **15,574** at **BDT 968** CPA
- CTR: **1.77%**; click-to-conversion rate: **1.38%**

## Findings
- Blended ROAS was 3.74x on BDT 1.51 crore spend, returning BDT 5.63 crore sample revenue.
- Search - Brand (Google Ads) was the strongest scalable paid-media campaign at 8.22x ROAS and BDT 499 CPA.
- YouTube - Awareness (Google Ads) was the weakest paid campaign at 0.56x ROAS despite BDT 10.8 lakh spend.
- Campaigns below 2.0x ROAS consumed BDT 37.4 lakh (24.8% of spend) for only 1.02x ROAS.
- Moving 20% of that low-ROAS budget (BDT 7.5 lakh) to Search - Brand at its historical ROAS implies about BDT 53.9 lakh extra revenue, before diminishing returns.
- Only 1.77% of impressions became clicks and 1.38% of clicks converted, so creative and landing-page quality matter as much as budget.
- Revenue in the last 6 months grew 17.6% vs the previous 6 while spend grew 14.3%; ROAS moved from 3.72x to 3.83x.

## Recommendations
1. Cap or pause sub-2.0x ROAS campaigns (Traffic - Broad, Lead Gen - Lookalike, YouTube - Awareness) and reallocate budget in stages, watching CPA as spend scales.
2. Scale Search - Brand carefully — it has the best ROAS, but retargeting audiences saturate.
3. Fix the funnel before buying more traffic: raise CTR with stronger creative and lift click-to-conversion with landing-page and offer testing.
4. Protect Email flows (cart abandonment especially) — small spend, high intent.
5. Report blended ROAS, CPA and funnel rates monthly by channel and campaign, not spend alone.

## Files
- `index.html` — interactive dashboard with channel and period filters
- `marketing_performance_dashboard.xlsx` — Excel dashboard, summary tables and full data
- `marketing_campaign_data.csv` — dataset
- `analysis_queries.sql` — SQL analysis queries
- `dashboard_preview.png` — portfolio thumbnail
