-- ============================================================================
-- 04_COHORT_ANALYSIS.SQL
-- SMB Customer Retention Diagnostic
-- Purpose: Analyze visit frequency, retention, and lifecycle patterns
-- ============================================================================

-- ----------------------------------------------------------------------------
-- SECTION 1: CONVERSION BY VISIT NUMBER
-- ----------------------------------------------------------------------------

-- How conversion rate changes with each visit
SELECT 
    CASE 
        WHEN visitNumber = 1 THEN '01 - 1st visit'
        WHEN visitNumber = 2 THEN '02 - 2nd visit'
        WHEN visitNumber = 3 THEN '03 - 3rd visit'
        WHEN visitNumber BETWEEN 4 AND 5 THEN '04 - 4-5 visits'
        WHEN visitNumber BETWEEN 6 AND 10 THEN '05 - 6-10 visits'
        ELSE '06 - 11+ visits'
    END AS visit_bucket,
    COUNT(*) AS sessions,
    COUNTIF(totals.transactions > 0) AS transactions,
    ROUND(COUNTIF(totals.transactions > 0) * 100.0 / COUNT(*), 3) AS conversion_rate_pct
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
GROUP BY visit_bucket
ORDER BY visit_bucket;

-- KEY FINDING: 
-- 1st visit: 0.64% conversion
-- 2nd visit: 2.72% conversion (4.3x lift)
-- 3rd visit: 4.01% conversion (6.3x lift)
-- 4-5 visits: 4.69% conversion (7.4x lift)
-- Diminishing returns after visit 6


-- ----------------------------------------------------------------------------
-- SECTION 2: TIME BETWEEN VISITS
-- ----------------------------------------------------------------------------

-- Distribution of return visits
SELECT 
    CASE 
        WHEN visitNumber = 1 THEN 'First-time visitor'
        WHEN visitNumber = 2 THEN 'Returned once'
        WHEN visitNumber BETWEEN 3 AND 5 THEN 'Returned 2-4 times'
        WHEN visitNumber BETWEEN 6 AND 10 THEN 'Returned 5-9 times'
        ELSE 'Returned 10+ times'
    END AS retention_bucket,
    COUNT(DISTINCT fullVisitorId) AS unique_visitors,
    ROUND(COUNT(DISTINCT fullVisitorId) * 100.0 / 
          SUM(COUNT(DISTINCT fullVisitorId)) OVER(), 2) AS pct_of_visitors
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
GROUP BY retention_bucket
ORDER BY retention_bucket;

-- Shows retention funnel dropoff


-- ----------------------------------------------------------------------------
-- SECTION 3: MONTHLY COHORT ANALYSIS
-- ----------------------------------------------------------------------------

-- Acquisition cohort retention
WITH first_visit AS (
    SELECT 
        fullVisitorId,
        MIN(SUBSTR(date, 1, 6)) AS acquisition_month
    FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
    WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
    GROUP BY fullVisitorId
),
monthly_activity AS (
    SELECT 
        fullVisitorId,
        SUBSTR(date, 1, 6) AS activity_month
    FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
    WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
    GROUP BY fullVisitorId, activity_month
)
SELECT 
    f.acquisition_month,
    COUNT(DISTINCT f.fullVisitorId) AS cohort_size,
    COUNT(DISTINCT CASE WHEN m.activity_month > f.acquisition_month THEN f.fullVisitorId END) AS returned,
    ROUND(COUNT(DISTINCT CASE WHEN m.activity_month > f.acquisition_month THEN f.fullVisitorId END) * 100.0 / 
          COUNT(DISTINCT f.fullVisitorId), 2) AS retention_rate_pct
FROM first_visit f
LEFT JOIN monthly_activity m ON f.fullVisitorId = m.fullVisitorId
GROUP BY f.acquisition_month
ORDER BY f.acquisition_month;

-- Shows retention rate by acquisition cohort


-- ----------------------------------------------------------------------------
-- SECTION 4: CONVERSION BY ENGAGEMENT DEPTH
-- ----------------------------------------------------------------------------

-- How pageviews correlate with conversion
SELECT 
    CASE 
        WHEN totals.pageviews = 1 THEN '1 page (bounce)'
        WHEN totals.pageviews BETWEEN 2 AND 3 THEN '2-3 pages'
        WHEN totals.pageviews BETWEEN 4 AND 6 THEN '4-6 pages'
        WHEN totals.pageviews BETWEEN 7 AND 10 THEN '7-10 pages'
        ELSE '11+ pages'
    END AS engagement_bucket,
    COUNT(*) AS sessions,
    COUNTIF(totals.transactions > 0) AS transactions,
    ROUND(COUNTIF(totals.transactions > 0) * 100.0 / COUNT(*), 2) AS conversion_rate_pct
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
GROUP BY engagement_bucket
ORDER BY MIN(IFNULL(totals.pageviews, 0));

-- Shows that deeper engagement = higher conversion
