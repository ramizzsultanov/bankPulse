-- =====================================================================
-- 0. Overall KPIs
-- =====================================================================
SELECT
    COUNT(*) AS total_customers,
    SUM(subscription) AS subscriptions,
    ROUND(AVG(subscription) * 100, 2) AS conversion_rate
FROM bank_marketing_clean;


-- =====================================================================
-- 1. Customer Profile
-- =====================================================================

-- 1.1. By age group
SELECT
    age_group,
    COUNT(*) AS total_customers,
    SUM(subscription) AS subscriptions,
    ROUND(AVG(subscription) * 100, 2) AS conversion_rate,
    ROUND(AVG(subscription) * 100
- (SELECT AVG(subscription) * 100 FROM bank_marketing_clean), 2) AS lift_vs_avg
FROM bank_marketing_clean
GROUP BY age_group
HAVING COUNT(*) >= 100
ORDER BY age_group;

-- 1.2. By job sector
SELECT
    job,
    COUNT(*) AS total_customers,
    SUM(subscription) AS subscriptions,
    ROUND(AVG(subscription) * 100, 2) AS conversion_rate,
    ROUND(AVG(subscription) * 100
- (SELECT AVG(subscription) * 100 FROM bank_marketing_clean), 2) AS lift_vs_avg
FROM bank_marketing_clean
GROUP BY job
HAVING COUNT(*) >= 100
ORDER BY conversion_rate DESC;

-- 1.3. By education level
SELECT
    education,
    COUNT(*) AS total_customers,
    SUM(subscription) AS subscriptions,
    ROUND(AVG(subscription) * 100, 2) AS conversion_rate,
    ROUND(AVG(subscription) * 100
- (SELECT AVG(subscription) * 100 FROM bank_marketing_clean), 2) AS lift_vs_avg
FROM bank_marketing_clean
GROUP BY education
HAVING COUNT(*) >= 100
ORDER BY conversion_rate DESC;

-- 1.4. By marital status
SELECT
    marital,
    COUNT(*) AS total_customers,
    SUM(subscription) AS subscriptions,
    ROUND(AVG(subscription) * 100, 2) AS conversion_rate,
    ROUND(AVG(subscription) * 100
- (SELECT AVG(subscription) * 100 FROM bank_marketing_clean), 2) AS lift_vs_avg
FROM bank_marketing_clean
GROUP BY marital
HAVING COUNT(*) >= 100
ORDER BY conversion_rate DESC;

-- 1.5. By housing and personal loan status
SELECT
    housing,
    loan,
    COUNT(*) AS total_customers,
    SUM(subscription) AS subscriptions,
    ROUND(AVG(subscription) * 100, 2) AS conversion_rate,
    ROUND(AVG(subscription) * 100
- (SELECT AVG(subscription) * 100 FROM bank_marketing_clean), 2) AS lift_vs_avg
FROM bank_marketing_clean
GROUP BY housing, loan
HAVING COUNT(*) >= 100
ORDER BY conversion_rate DESC;


-- =====================================================================
-- 2. Campaign Behavior
-- =====================================================================

-- 2.1. By contact type
SELECT
    contact,
    COUNT(*) AS total_customers,
    SUM(subscription) AS subscriptions,
    ROUND(AVG(subscription) * 100, 2) AS conversion_rate,
    ROUND(AVG(subscription) * 100
- (SELECT AVG(subscription) * 100 FROM bank_marketing_clean), 2) AS lift_vs_avg
FROM bank_marketing_clean
GROUP BY contact
HAVING COUNT(*) >= 100
ORDER BY conversion_rate DESC;

-- 2.2. By month (chronological order)
SELECT
    campaign_month,
    month_number,
    COUNT(*) AS total_customers,
    SUM(subscription) AS subscriptions,
    ROUND(AVG(subscription) * 100, 2) AS conversion_rate
FROM bank_marketing_clean
GROUP BY campaign_month, month_number
ORDER BY month_number;

-- 2.3. By number of calls
SELECT
    campaign_frequency,
    COUNT(*) AS total_customers,
    SUM(subscription) AS subscriptions,
    ROUND(AVG(subscription) * 100, 2) AS conversion_rate
FROM bank_marketing_clean
GROUP BY campaign_frequency
ORDER BY FIELD(campaign_frequency, '1 Call', '2-3 Calls', '4-6 Calls', '7+ Calls');

-- 2.4. By call duration
-- Note: Duration is only known after the call ends, so this is not a predictive factor,
-- rather an indicator that "a good conversation leads to a sale."
SELECT
    duration_group,
    COUNT(*) AS total_customers,
    SUM(subscription) AS subscriptions,
    ROUND(AVG(subscription) * 100, 2) AS conversion_rate
FROM bank_marketing_clean
GROUP BY duration_group
ORDER BY FIELD(duration_group, 'Very Short', 'Short', 'Medium', 'Long', 'Very Long');

-- 2.5. By day of the week
SELECT
    day_of_week,
    COUNT(*) AS total_customers,
    SUM(subscription) AS subscriptions,
    ROUND(AVG(subscription) * 100, 2) AS conversion_rate
FROM bank_marketing_clean
GROUP BY day_of_week
ORDER BY FIELD(day_of_week, 'mon', 'tue', 'wed', 'thu', 'fri');


-- =====================================================================
-- 3. Previous History and Economic Context
-- =====================================================================

-- 3.1. By previous campaign outcome
SELECT
    previous_campaign_outcome,
    COUNT(*) AS total_customers,
    SUM(subscription) AS subscriptions,
    ROUND(AVG(subscription) * 100, 2) AS conversion_rate,
    ROUND(AVG(subscription) * 100
- (SELECT AVG(subscription) * 100 FROM bank_marketing_clean), 2) AS lift_vs_avg
FROM bank_marketing_clean
GROUP BY previous_campaign_outcome
HAVING COUNT(*) >= 100
ORDER BY conversion_rate DESC;

-- 3.2. By previous contact status
SELECT
    previous_contact_status,
    COUNT(*) AS total_customers,
    SUM(subscription) AS subscriptions,
    ROUND(AVG(subscription) * 100, 2) AS conversion_rate,
    ROUND(AVG(subscription) * 100
- (SELECT AVG(subscription) * 100 FROM bank_marketing_clean), 2) AS lift_vs_avg
FROM bank_marketing_clean
GROUP BY previous_contact_status
HAVING COUNT(*) >= 100
ORDER BY conversion_rate DESC;

-- 3.3. By employment variation rate (emp_var_rate)
SELECT
    emp_var_rate,
    COUNT(*) AS total_customers,
    SUM(subscription) AS subscriptions,
    ROUND(AVG(subscription) * 100, 2) AS conversion_rate
FROM bank_marketing_clean
GROUP BY emp_var_rate
HAVING COUNT(*) >= 100
ORDER BY emp_var_rate;

-- 3.4. By 3-month Euribor intervals

SELECT
    CASE
        WHEN euribor3m < 2   THEN '1) < 2'
        WHEN euribor3m < 4.5 THEN '2) 2 - 4.5'
        ELSE                      '3) 4.5+'
    END AS euribor_group,
    COUNT(*) AS total_customers,
    SUM(subscription) AS subscriptions,
    ROUND(AVG(subscription) * 100, 2) AS conversion_rate
FROM bank_marketing_clean
GROUP BY euribor_group
ORDER BY euribor_group;


-- =====================================================================
-- 4. Advanced Queries (CTE, Window Functions, Conditional Aggregation)
-- =====================================================================

-- 4.1. Job sector × age group (SQL version of the dashboard matrix)
SELECT
    job,
    ROUND(AVG(CASE WHEN age_group = '17-25' THEN subscription END) * 100, 2) AS `17-25`,
    ROUND(AVG(CASE WHEN age_group = '26-35' THEN subscription END) * 100, 2) AS `26-35`,
    ROUND(AVG(CASE WHEN age_group = '36-45' THEN subscription END) * 100, 2) AS `36-45`,
    ROUND(AVG(CASE WHEN age_group = '46-55' THEN subscription END) * 100, 2) AS `46-55`,
    ROUND(AVG(CASE WHEN age_group = '56-65' THEN subscription END) * 100, 2) AS `56-65`,
    ROUND(AVG(CASE WHEN age_group = '66+'   THEN subscription END) * 100, 2) AS `66+`
FROM bank_marketing_clean
GROUP BY job
ORDER BY job;

-- 4.2. Conversion rate ranking by job sector (window function)
WITH job_stats AS (
    SELECT
        job,
        COUNT(*) AS total_customers,
        ROUND(AVG(subscription) * 100, 2) AS conversion_rate
    FROM bank_marketing_clean
    GROUP BY job
    HAVING COUNT(*) >= 100
)
SELECT
    RANK() OVER (ORDER BY conversion_rate DESC) AS rank_position,
    job,
    total_customers,
    conversion_rate
FROM job_stats
ORDER BY rank_position;

-- 4.3. Share of total subscriptions per group (by previous campaign outcome)
WITH outcome AS (
    SELECT
        previous_campaign_outcome,
        COUNT(*) AS total_customers,
        SUM(subscription) AS subscriptions
    FROM bank_marketing_clean
    GROUP BY previous_campaign_outcome
)
SELECT
    previous_campaign_outcome,
    total_customers,
    subscriptions,
    ROUND(subscriptions * 100.0 / total_customers, 2) AS conversion_rate,
    ROUND(subscriptions * 100.0 / SUM(subscriptions) OVER (), 2) AS share_of_all_subscriptions
FROM outcome
ORDER BY conversion_rate DESC;