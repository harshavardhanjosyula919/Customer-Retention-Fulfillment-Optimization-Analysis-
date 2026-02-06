-- ============================================================================
-- 01_DATA_EXPLORATION.SQL
-- SMB Customer Retention Diagnostic
-- Purpose: Dataset profiling, quality checks, baseline metrics
-- ============================================================================

-- ----------------------------------------------------------------------------
-- SECTION 1: DATASET OVERVIEW
-- ----------------------------------------------------------------------------

-- Total sessions and date range
SELECT 
    COUNT(*) AS total_sessions,
    COUNT(DISTINCT fullVisitorId) AS unique_visitors,
    MIN(date) AS earliest_date,
    MAX(date) AS latest_date
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801';

-- Result: 903,653 sessions, ~700K unique visitors, Aug 2016 - Aug 2017


-- ----------------------------------------------------------------------------
-- SECTION 2: TRAFFIC SOURCE BREAKDOWN
-- ----------------------------------------------------------------------------

-- Traffic by channel
SELECT 
    channelGrouping,
    COUNT(*) AS sessions,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS pct_of_traffic
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
GROUP BY channelGrouping
ORDER BY sessions DESC;


-- ----------------------------------------------------------------------------
-- SECTION 3: DEVICE BREAKDOWN
-- ----------------------------------------------------------------------------

-- Traffic by device
SELECT 
    device.deviceCategory,
    COUNT(*) AS sessions,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS pct_of_traffic
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
GROUP BY device.deviceCategory
ORDER BY sessions DESC;


-- ----------------------------------------------------------------------------
-- SECTION 4: CONVERSION BASELINE
-- ----------------------------------------------------------------------------

-- Overall conversion rate
SELECT 
    COUNT(*) AS total_sessions,
    COUNTIF(totals.transactions > 0) AS converting_sessions,
    ROUND(COUNTIF(totals.transactions > 0) * 100.0 / COUNT(*), 3) AS conversion_rate_pct,
    SUM(totals.transactions) AS total_transactions,
    ROUND(SUM(totals.totalTransactionRevenue) / 1000000, 2) AS total_revenue_usd
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801';

-- Result: ~1.3% conversion rate, 12,115 transactions


-- ----------------------------------------------------------------------------
-- SECTION 5: NEW VS RETURNING VISITORS
-- ----------------------------------------------------------------------------

-- Visitor type breakdown
SELECT 
    CASE WHEN totals.newVisits = 1 THEN 'New' ELSE 'Returning' END AS visitor_type,
    COUNT(*) AS sessions,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS pct_of_sessions
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
GROUP BY visitor_type;


-- ----------------------------------------------------------------------------
-- SECTION 6: DATA QUALITY CHECKS
-- ----------------------------------------------------------------------------

-- Check for nulls in key fields
SELECT 
    COUNTIF(fullVisitorId IS NULL) AS null_visitor_id,
    COUNTIF(date IS NULL) AS null_date,
    COUNTIF(channelGrouping IS NULL) AS null_channel,
    COUNTIF(device.deviceCategory IS NULL) AS null_device
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801';

-- Result: No critical nulls - data quality is good
