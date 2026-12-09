-- 1. DATABASE SELECTION
-- =====================================================

USE my_data;

-- Current database
SELECT DATABASE();

-- Available tables
SHOW TABLES;


-- 2. INITIAL DATA INSPECTION
-- =====================================================

-- Check table structure
DESCRIBE bank_additional;

-- Total row count
SELECT
    COUNT(*) AS total_records
FROM bank_additional;

-- Show first 10 rows
SELECT *
FROM bank_additional
LIMIT 10;

-- =====================================================
-- 3. MISSING VALUES CHECK
-- =====================================================

SELECT
    COUNT(*) AS total_records,

    SUM(age IS NULL) AS age_nulls,
    SUM(job IS NULL) AS job_nulls,
    SUM(marital IS NULL) AS marital_nulls,
    SUM(education IS NULL) AS education_nulls,
    SUM(`default` IS NULL) AS default_nulls,
    SUM(housing IS NULL) AS housing_nulls,
    SUM(loan IS NULL) AS loan_nulls,
    SUM(contact IS NULL) AS contact_nulls,
    SUM(`month` IS NULL) AS month_nulls,
    SUM(day_of_week IS NULL) AS day_of_week_nulls,
    SUM(duration IS NULL) AS duration_nulls,
    SUM(campaign IS NULL) AS campaign_nulls,
    SUM(pdays IS NULL) AS pdays_nulls,
    SUM(previous IS NULL) AS previous_nulls,
    SUM(poutcome IS NULL) AS poutcome_nulls,
    SUM(`emp.var.rate` IS NULL) AS emp_var_rate_nulls,
    SUM(`cons.price.idx` IS NULL) AS cons_price_idx_nulls,
    SUM(`cons.conf.idx` IS NULL) AS cons_conf_idx_nulls,
    SUM(euribor3m IS NULL) AS euribor3m_nulls,
    SUM(`nr.employed` IS NULL) AS nr_employed_nulls,
    SUM(y IS NULL) AS target_nulls

FROM bank_additional;

-- =====================================================
-- 4. DUPLICATE RECORDS CHECK
-- =====================================================

-- Number of duplicate groups

SELECT
    COUNT(*) AS duplicate_groups
FROM (
    SELECT COUNT(*) AS record_count
    FROM bank_additional
    GROUP BY
        age,
        job,
        marital,
        education,
        `default`,
        housing,
        loan,
        contact,
        `month`,
        day_of_week,
        duration,
        campaign,
        pdays,
        previous,
        poutcome,
        `emp.var.rate`,
        `cons.price.idx`,
        `cons.conf.idx`,
        euribor3m,
        `nr.employed`,
        y
    HAVING COUNT(*) > 1
) AS duplicates;


-- Number of extra duplicate rows

SELECT
    SUM(record_count - 1) AS extra_duplicate_rows
FROM (
    SELECT COUNT(*) AS record_count
    FROM bank_additional
    GROUP BY
        age,
        job,
        marital,
        education,
        `default`,
        housing,
        loan,
        contact,
        `month`,
        day_of_week,
        duration,
        campaign,
        pdays,
        previous,
        poutcome,
        `emp.var.rate`,
        `cons.price.idx`,
        `cons.conf.idx`,
        euribor3m,
        `nr.employed`,
        y
    HAVING COUNT(*) > 1
) AS duplicates;

-- =====================================================
-- 5. UNKNOWN VALUES CHECK
-- =====================================================

SELECT
    SUM(LOWER(TRIM(job)) = 'unknown') AS job_unknown,
    SUM(LOWER(TRIM(marital)) = 'unknown') AS marital_unknown,
    SUM(LOWER(TRIM(education)) = 'unknown') AS education_unknown,
    SUM(LOWER(TRIM(`default`)) = 'unknown') AS default_unknown,
    SUM(LOWER(TRIM(housing)) = 'unknown') AS housing_unknown,
    SUM(LOWER(TRIM(loan)) = 'unknown') AS loan_unknown
FROM bank_additional;

-- =====================================================
-- 6. TARGET VARIABLE DISTRIBUTION
-- =====================================================

SELECT
    y,
    COUNT(*) AS total_records,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM bank_additional),
        2
    ) AS percentage
FROM bank_additional
GROUP BY y;

-- =====================================================
-- 7. NUMERIC DATA VALIDATION
-- =====================================================

SELECT
    MIN(age) AS min_age,
    MAX(age) AS max_age,
    ROUND(AVG(age), 2) AS average_age,

    MIN(duration) AS min_duration,
    MAX(duration) AS max_duration,
    ROUND(AVG(duration), 2) AS average_duration,

    MIN(campaign) AS min_campaign,
    MAX(campaign) AS max_campaign,

    MIN(pdays) AS min_pdays,
    MAX(pdays) AS max_pdays,

    MIN(previous) AS min_previous,
    MAX(previous) AS max_previous

FROM bank_additional;

-- =====================================================
-- 8. CREATE CLEAN ANALYTICAL VIEW
-- =====================================================

CREATE OR REPLACE VIEW bank_marketing_clean AS

SELECT

    -- Original numeric columns
    age,
    
    -- Clean text columns
    TRIM(job) AS job,
    TRIM(marital) AS marital,
    TRIM(education) AS education,

    TRIM(`default`) AS default_status,
    TRIM(housing) AS housing,
    TRIM(loan) AS loan,

    TRIM(contact) AS contact,

    TRIM(`month`) AS campaign_month,
    TRIM(day_of_week) AS day_of_week,

    -- Campaign information
    duration,
    campaign,
    pdays,
    previous,
    TRIM(poutcome) AS previous_campaign_outcome,

    -- Economic indicators
    `emp.var.rate` AS emp_var_rate,
    `cons.price.idx` AS cons_price_idx,
    `cons.conf.idx` AS cons_conf_idx,
    euribor3m,
    `nr.employed` AS nr_employed,

    -- Target transformation
    CASE
        WHEN LOWER(TRIM(y)) = 'yes' THEN 1
        WHEN LOWER(TRIM(y)) = 'no' THEN 0
        ELSE NULL
    END AS subscription,


    -- Previous contact status
    CASE
        WHEN pdays = 999
            THEN 'Never Contacted'
        ELSE 'Previously Contacted'
    END AS previous_contact_status,


    -- Age segmentation
    CASE
        WHEN age BETWEEN 17 AND 25 THEN '17-25'
        WHEN age BETWEEN 26 AND 35 THEN '26-35'
        WHEN age BETWEEN 36 AND 45 THEN '36-45'
        WHEN age BETWEEN 46 AND 55 THEN '46-55'
        WHEN age BETWEEN 56 AND 65 THEN '56-65'
        WHEN age > 65 THEN '66+'
        ELSE 'Unknown'
    END AS age_group,


    -- Campaign frequency segmentation
    CASE
        WHEN campaign = 1 THEN '1 Call'
        WHEN campaign BETWEEN 2 AND 3 THEN '2-3 Calls'
        WHEN campaign BETWEEN 4 AND 6 THEN '4-6 Calls'
        WHEN campaign >= 7 THEN '7+ Calls'
        ELSE 'Unknown'
    END AS campaign_frequency,


    -- Call duration segmentation
    CASE
        WHEN duration <= 60 THEN 'Very Short'
        WHEN duration <= 180 THEN 'Short'
        WHEN duration <= 300 THEN 'Medium'
        WHEN duration <= 600 THEN 'Long'
        ELSE 'Very Long'
    END AS duration_group,

    -- Month sorting
    CASE TRIM(`month`)
        WHEN 'jan' THEN 1
        WHEN 'feb' THEN 2
        WHEN 'mar' THEN 3
        WHEN 'apr' THEN 4
        WHEN 'may' THEN 5
        WHEN 'jun' THEN 6
        WHEN 'jul' THEN 7
        WHEN 'aug' THEN 8
        WHEN 'sep' THEN 9
        WHEN 'oct' THEN 10
        WHEN 'nov' THEN 11
        WHEN 'dec' THEN 12
    END AS month_number
FROM bank_additional;

-- =====================================================
-- 9. FINAL VALIDATION
-- =====================================================

-- View structure
DESCRIBE bank_marketing_clean;


-- Total row count
SELECT
    COUNT(*) AS total_records
FROM bank_marketing_clean;


-- First 10 rows
SELECT *
FROM bank_marketing_clean
LIMIT 10;


-- New age groups
SELECT
    age_group,
    COUNT(*) AS total_records
FROM bank_marketing_clean
GROUP BY age_group
ORDER BY age_group;


-- Campaign frequency
SELECT
    campaign_frequency,
    COUNT(*) AS total_records
FROM bank_marketing_clean
GROUP BY campaign_frequency;


-- Call duration
SELECT
    duration_group,
    COUNT(*) AS total_records
FROM bank_marketing_clean
GROUP BY duration_group;


-- Previous contact status
SELECT
    previous_contact_status,
    COUNT(*) AS total_records
FROM bank_marketing_clean
GROUP BY previous_contact_status;

-- Previous campaign outcome
SELECT previous_campaign_outcome, COUNT(*) AS total_records
FROM bank_marketing_clean
GROUP BY previous_campaign_outcome;