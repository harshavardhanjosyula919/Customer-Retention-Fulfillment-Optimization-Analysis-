-- ============================================================================
-- 02_CONVERSION_FUNNEL.SQL
-- SMB Customer Retention Diagnostic
-- Purpose: Analyze conversion rates across segments
-- ============================================================================

-- ----------------------------------------------------------------------------
-- SECTION 1: CONVERSION BY CHANNEL
-- ----------------------------------------------------------------------------

-- Channel performance with gap analysis
SELECT 
    channelGrouping,
    COUNT(*) AS sessions,
    COUNTIF(totals.transactions > 0) AS transactions,
    ROUND(COUNTIF(totals.transactions > 0) * 100.0 / COUNT(*), 3) AS conversion_rate_pct,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS traffic_share_pct,
    ROUND(COUNTIF(totals.transactions > 0) * 100.0 / 
          SUM(COUNTIF(totals.transactions > 0)) OVER(), 2) AS transaction_share_pct
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
GROUP BY channelGrouping
ORDER BY sessions DESC;

-- KEY FINDING: Social has 25% traffic but only 1.1% of transactions (0.05% CVR)
-- KEY FINDING: Referral has 11.6% traffic but 45.8% of transactions (5.08% CVR)


-- ----------------------------------------------------------------------------
-- SECTION 2: CONVERSION BY DEVICE
-- ----------------------------------------------------------------------------

-- Device performance
SELECT 
    device.deviceCategory,
    COUNT(*) AS sessions,
    COUNTIF(totals.transactions > 0) AS transactions,
    ROUND(COUNTIF(totals.transactions > 0) * 100.0 / COUNT(*), 3) AS conversion_rate_pct
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
GROUP BY device.deviceCategory
ORDER BY sessions DESC;


-- ----------------------------------------------------------------------------
-- SECTION 3: CONVERSION BY VISITOR TYPE
-- ----------------------------------------------------------------------------

-- New vs Returning conversion
SELECT 
    CASE WHEN totals.newVisits = 1 THEN 'New Visitor' ELSE 'Returning Visitor' END AS visitor_type,
    COUNT(*) AS sessions,
    COUNTIF(totals.transactions > 0) AS transactions,
    ROUND(COUNTIF(totals.transactions > 0) * 100.0 / COUNT(*), 3) AS conversion_rate_pct
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
GROUP BY visitor_type;

-- KEY FINDING: Returning visitors convert at 3.53% vs 0.64% for new (5.5x lift)


-- ----------------------------------------------------------------------------
-- SECTION 4: CHANNEL + DEVICE CROSS-TAB
-- ----------------------------------------------------------------------------

-- Identify worst-performing segments
SELECT 
    device.deviceCategory,
    channelGrouping,
    COUNT(*) AS sessions,
    COUNTIF(totals.transactions > 0) AS transactions,
    ROUND(COUNTIF(totals.transactions > 0) * 100.0 / COUNT(*), 3) AS conversion_rate_pct
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
GROUP BY device.deviceCategory, channelGrouping
HAVING sessions > 1000
ORDER BY conversion_rate_pct ASC
LIMIT 10;

-- Shows which channel+device combinations have lowest conversion
