-- Marketing Performance Dashboard: analysis queries
-- SAMPLE data (portfolio demonstration, not a real client)
-- Table: marketing_campaign_data(date, channel, campaign, spend_bdt, impressions,
--        clicks, conversions, revenue_bdt, ctr, cpc_bdt, cpa_bdt, roas)

-- 1. Headline KPIs
SELECT SUM(spend_bdt) AS total_spend, SUM(revenue_bdt) AS revenue,
       SUM(revenue_bdt)*1.0/SUM(spend_bdt) AS blended_roas,
       SUM(spend_bdt)*1.0/SUM(conversions) AS cpa,
       SUM(clicks)*1.0/SUM(impressions) AS ctr
FROM marketing_campaign_data;

-- 2. Channel performance ranked by ROAS
SELECT channel, SUM(spend_bdt) AS spend, SUM(revenue_bdt) AS revenue,
       SUM(revenue_bdt)*1.0/NULLIF(SUM(spend_bdt),0) AS roas,
       SUM(spend_bdt)*1.0/SUM(conversions) AS cpa
FROM marketing_campaign_data GROUP BY channel ORDER BY roas DESC;

-- 3. Campaign performance: find budget waste (high spend, low ROAS)
SELECT channel, campaign, SUM(spend_bdt) AS spend, SUM(revenue_bdt) AS revenue,
       SUM(revenue_bdt)*1.0/SUM(spend_bdt) AS roas
FROM marketing_campaign_data WHERE spend_bdt > 0
GROUP BY channel, campaign HAVING SUM(revenue_bdt)*1.0/SUM(spend_bdt) < 2.0
ORDER BY spend DESC;

-- 4. Monthly trend with ROAS
SELECT substr(date,1,7) AS month, SUM(spend_bdt) AS spend, SUM(revenue_bdt) AS revenue,
       SUM(revenue_bdt)*1.0/SUM(spend_bdt) AS roas
FROM marketing_campaign_data GROUP BY month ORDER BY month;

-- 5. Funnel drop-off by channel
SELECT channel, SUM(impressions) AS impressions, SUM(clicks) AS clicks,
       SUM(conversions) AS conversions,
       SUM(clicks)*1.0/SUM(impressions) AS ctr,
       SUM(conversions)*1.0/SUM(clicks) AS click_to_conversion_rate
FROM marketing_campaign_data GROUP BY channel;

-- 6. Budget reallocation scenario: move 20% of sub-2.0x spend to the best campaign
WITH waste AS (
  SELECT SUM(spend) AS waste_spend, SUM(revenue) AS waste_revenue FROM (
    SELECT SUM(spend_bdt) AS spend, SUM(revenue_bdt) AS revenue
    FROM marketing_campaign_data WHERE spend_bdt > 0
    GROUP BY channel, campaign HAVING SUM(revenue_bdt)*1.0/SUM(spend_bdt) < 2.0)),
best AS (
  SELECT SUM(revenue_bdt)*1.0/SUM(spend_bdt) AS best_roas
  FROM marketing_campaign_data WHERE campaign = 'Search - Brand')
SELECT waste_spend*0.20 AS budget_to_move,
       waste_spend*0.20*(best_roas - waste_revenue*1.0/waste_spend) AS estimated_extra_revenue
FROM waste, best;
