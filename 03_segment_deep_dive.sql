-- ============================================================================
-- 03_SEGMENT_DEEP_DIVE.SQL
-- SMB Customer Retention Diagnostic
-- Purpose: Deep-dive into problem segments (Social, Mobile)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- SECTION 1: SOCIAL CHANNEL DEEP-DIVE
-- ----------------------------------------------------------------------------

-- Social traffic sources breakdown
SELECT 
    trafficSource.source,
    COUNT(*) AS sessions,
    COUNTIF(totals.transactions > 0) AS transactions,
    ROUND(COUNTIF(totals.transactions > 0) * 100.0 / COUNT(*), 4) AS conversion_rate_pct
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
  AND channelGrouping = 'Social'
GROUP BY trafficSource.source
ORDER BY sessions DESC
LIMIT 10;

-- Shows which social platforms drive the most (low-converting) traffic


-- ----------------------------------------------------------------------------
-- SECTION 2: REFERRAL CHANNEL DEEP-DIVE (HIGH PERFORMER)
-- ----------------------------------------------------------------------------

-- Top referral sources
SELECT 
    trafficSource.source,
    COUNT(*) AS sessions,
    COUNTIF(totals.transactions > 0) AS transactions,
    ROUND(COUNTIF(totals.transactions > 0) * 100.0 / COUNT(*), 2) AS conversion_rate_pct,
    ROUND(SUM(totals.totalTransactionRevenue) / 1000000, 2) AS revenue_usd
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
  AND channelGrouping = 'Referral'
GROUP BY trafficSource.source
HAVING sessions > 100
ORDER BY revenue_usd DESC
LIMIT 10;

-- Identifies which referral partners to scale


-- ----------------------------------------------------------------------------
-- SECTION 3: ENGAGEMENT METRICS BY CHANNEL
-- ----------------------------------------------------------------------------

-- Bounce rate and time on site by channel
SELECT 
    channelGrouping,
    COUNT(*) AS sessions,
    ROUND(COUNTIF(totals.bounces = 1) * 100.0 / COUNT(*), 2) AS bounce_rate_pct,
    ROUND(AVG(totals.pageviews), 2) AS avg_pageviews,
    ROUND(AVG(totals.timeOnSite), 0) AS avg_time_on_site_sec
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
GROUP BY channelGrouping
ORDER BY bounce_rate_pct DESC;

-- Social likely has high bounce rate = low-intent traffic


-- ----------------------------------------------------------------------------
-- SECTION 4: GEOGRAPHIC ANALYSIS
-- ----------------------------------------------------------------------------

-- Top countries by conversion
SELECT 
    geoNetwork.country,
    COUNT(*) AS sessions,
    COUNTIF(totals.transactions > 0) AS transactions,
    ROUND(COUNTIF(totals.transactions > 0) * 100.0 / COUNT(*), 2) AS conversion_rate_pct
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
GROUP BY geoNetwork.country
HAVING sessions > 1000
ORDER BY conversion_rate_pct DESC
LIMIT 10;
