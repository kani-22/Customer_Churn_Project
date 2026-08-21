/* ============================================================
   FILE: 01_data_cleaning.sql
   PROJECT: Customer Churn Prediction & Analytics Dashboard
   PURPOSE: Load raw data, handle nulls, remove duplicates,
            validate and standardize the telecom churn dataset.
   DIALECT: PostgreSQL (also compatible with minor tweaks in
            MySQL / SQL Server — noted where syntax differs)
   ============================================================ */

-- --------------------------------------------------------------
-- 0. RAW STAGING TABLE
-- --------------------------------------------------------------
DROP TABLE IF EXISTS raw_customers;

CREATE TABLE raw_customers (
    customer_id             VARCHAR(20),
    gender                  VARCHAR(20),
    age                     INT,
    tenure                  INT,
    contract_type           VARCHAR(30),
    monthly_charges         NUMERIC(10,2),
    total_charges           NUMERIC(12,2),
    internet_service        VARCHAR(30),
    payment_method          VARCHAR(30),
    customer_support_calls  INT,
    satisfaction_score      INT,
    churn                   VARCHAR(5)
);

-- Load via COPY (psql) — adjust path as needed
-- COPY raw_customers FROM '/path/to/telecom_customer_churn.csv'
--     WITH (FORMAT csv, HEADER true);

-- --------------------------------------------------------------
-- 1. DUPLICATE REMOVAL
--    Keep a single row per customer_id (dataset had ~1% duplicates
--    injected to simulate real export duplication issues).
-- --------------------------------------------------------------
DROP TABLE IF EXISTS customers_deduped;

CREATE TABLE customers_deduped AS
WITH ranked_rows AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY customer_id   -- deterministic tie-break; could use a load_ts column
        ) AS rn
    FROM raw_customers
)
SELECT
    customer_id, gender, age, tenure, contract_type, monthly_charges,
    total_charges, internet_service, payment_method,
    customer_support_calls, satisfaction_score, churn
FROM ranked_rows
WHERE rn = 1;

-- --------------------------------------------------------------
-- 2. STANDARDIZE TEXT FIELDS
--    Trim whitespace, fix inconsistent casing (" male" -> "Male",
--    "month-to-month " -> "Month-to-Month")
-- --------------------------------------------------------------
DROP TABLE IF EXISTS customers_standardized;

CREATE TABLE customers_standardized AS
SELECT
    customer_id,
    INITCAP(TRIM(gender))                          AS gender,
    age,
    tenure,
    CASE
        WHEN LOWER(TRIM(contract_type)) = 'month-to-month' THEN 'Month-to-Month'
        WHEN LOWER(TRIM(contract_type)) = 'one year'        THEN 'One Year'
        WHEN LOWER(TRIM(contract_type)) = 'two year'        THEN 'Two Year'
        ELSE INITCAP(TRIM(contract_type))
    END                                              AS contract_type,
    ABS(monthly_charges)                              AS monthly_charges,  -- fix negative data-entry errors
    total_charges,
    TRIM(internet_service)                            AS internet_service,
    TRIM(payment_method)                              AS payment_method,
    customer_support_calls,
    satisfaction_score,
    TRIM(churn)                                       AS churn
FROM customers_deduped;

-- --------------------------------------------------------------
-- 3. HANDLE NULL VALUES
--    - TotalCharges null (mostly tenure = 0 new customers) -> impute
--      with MonthlyCharges (their first bill)
--    - Gender null -> impute with mode ('Male'/'Female' — use most
--      frequent value calculated via CTE)
--    - PaymentMethod null -> label as 'Unknown'
--    - SatisfactionScore null -> impute with median score
-- --------------------------------------------------------------
DROP TABLE IF EXISTS customers_null_handled;

CREATE TABLE customers_null_handled AS
WITH gender_mode AS (
    SELECT gender
    FROM customers_standardized
    WHERE gender IS NOT NULL
    GROUP BY gender
    ORDER BY COUNT(*) DESC
    LIMIT 1
),
satisfaction_median AS (
    SELECT PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY satisfaction_score) AS median_score
    FROM customers_standardized
    WHERE satisfaction_score IS NOT NULL
)
SELECT
    c.customer_id,
    COALESCE(c.gender, (SELECT gender FROM gender_mode))            AS gender,
    c.age,
    c.tenure,
    c.contract_type,
    c.monthly_charges,
    COALESCE(c.total_charges, c.monthly_charges * GREATEST(c.tenure,1)) AS total_charges,
    c.internet_service,
    COALESCE(c.payment_method, 'Unknown')                           AS payment_method,
    c.customer_support_calls,
    COALESCE(c.satisfaction_score, ROUND((SELECT median_score FROM satisfaction_median))) AS satisfaction_score,
    c.churn
FROM customers_standardized c;

-- --------------------------------------------------------------
-- 4. DATA VALIDATION
--    Flag/quarantine rows that fail sanity checks instead of
--    silently deleting them, so the business can audit data quality.
-- --------------------------------------------------------------
DROP TABLE IF EXISTS data_quality_flags;

CREATE TABLE data_quality_flags AS
SELECT
    customer_id,
    CASE WHEN age NOT BETWEEN 18 AND 100 THEN 1 ELSE 0 END              AS flag_invalid_age,
    CASE WHEN tenure NOT BETWEEN 0 AND 100 THEN 1 ELSE 0 END            AS flag_invalid_tenure,
    CASE WHEN monthly_charges <= 0 THEN 1 ELSE 0 END                    AS flag_invalid_monthly_charges,
    CASE WHEN total_charges < monthly_charges * 0.5 AND tenure > 3
              THEN 1 ELSE 0 END                                         AS flag_charges_mismatch,
    CASE WHEN churn NOT IN ('Yes','No') THEN 1 ELSE 0 END               AS flag_invalid_churn,
    CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END                     AS flag_missing_id
FROM customers_null_handled;

-- Summary of data quality issues (useful for a documentation page)
SELECT
    SUM(flag_invalid_age)               AS invalid_age_count,
    SUM(flag_invalid_tenure)            AS invalid_tenure_count,
    SUM(flag_invalid_monthly_charges)   AS invalid_charges_count,
    SUM(flag_charges_mismatch)          AS charges_mismatch_count,
    SUM(flag_invalid_churn)             AS invalid_churn_count
FROM data_quality_flags;

-- --------------------------------------------------------------
-- 5. FINAL CLEAN TABLE
--    Drop rows that fail the hard-fail checks (invalid churn label
--    or missing ID); everything else is business-usable.
-- --------------------------------------------------------------
DROP TABLE IF EXISTS clean_customers;

CREATE TABLE clean_customers AS
SELECT n.*
FROM customers_null_handled n
JOIN data_quality_flags f ON f.customer_id = n.customer_id
WHERE f.flag_invalid_churn = 0
  AND f.flag_missing_id = 0;

-- Quick row-count audit trail
SELECT 'raw_customers' AS stage, COUNT(*) AS row_count FROM raw_customers
UNION ALL
SELECT 'customers_deduped', COUNT(*) FROM customers_deduped
UNION ALL
SELECT 'clean_customers', COUNT(*) FROM clean_customers;
