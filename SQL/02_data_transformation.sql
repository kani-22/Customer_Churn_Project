/* ============================================================
   FILE: 02_data_transformation.sql
   PURPOSE: Feature engineering & business transformations on
            top of the clean_customers table.
   ============================================================ */

-- --------------------------------------------------------------
-- 1. AGE GROUPS & TENURE BUCKETS (for BI grouping)
-- --------------------------------------------------------------
DROP TABLE IF EXISTS customers_enriched;

CREATE TABLE customers_enriched AS
SELECT
    c.*,
    CASE
        WHEN age BETWEEN 18 AND 25 THEN '18-25'
        WHEN age BETWEEN 26 AND 35 THEN '26-35'
        WHEN age BETWEEN 36 AND 45 THEN '36-45'
        WHEN age BETWEEN 46 AND 55 THEN '46-55'
        WHEN age BETWEEN 56 AND 65 THEN '56-65'
        ELSE '66+'
    END AS age_group,
    CASE
        WHEN tenure <= 6   THEN '0-6 Months'
        WHEN tenure <= 12  THEN '7-12 Months'
        WHEN tenure <= 24  THEN '1-2 Years'
        WHEN tenure <= 48  THEN '2-4 Years'
        ELSE '4+ Years'
    END AS tenure_bucket,
    CASE
        WHEN monthly_charges < 40  THEN 'Low'
        WHEN monthly_charges < 80  THEN 'Medium'
        ELSE 'High'
    END AS charge_tier,
    ROUND(total_charges / NULLIF(tenure, 0), 2) AS avg_monthly_spend,
    CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END   AS churn_flag
FROM clean_customers c;

-- --------------------------------------------------------------
-- 2. CHURN RISK SCORE
--    A simple rule-based risk score (0-100) combining the
--    strongest churn drivers, used for the Customer Segmentation
--    page before the ML model score is available.
-- --------------------------------------------------------------
DROP TABLE IF EXISTS customer_risk_scores;

CREATE TABLE customer_risk_scores AS
SELECT
    customer_id,
    contract_type,
    tenure,
    satisfaction_score,
    customer_support_calls,
    monthly_charges,
    (
        (CASE WHEN contract_type = 'Month-to-Month' THEN 30 ELSE 0 END) +
        (CASE WHEN tenure <= 6 THEN 25
              WHEN tenure <= 12 THEN 15
              ELSE 0 END) +
        (CASE WHEN satisfaction_score <= 2 THEN 25
              WHEN satisfaction_score = 3 THEN 10
              ELSE 0 END) +
        (LEAST(customer_support_calls, 10) * 2) +
        (CASE WHEN monthly_charges > 80 THEN 5 ELSE 0 END)
    ) AS risk_score
FROM customers_enriched;

DROP TABLE IF EXISTS customer_segments;

CREATE TABLE customer_segments AS
SELECT
    customer_id,
    risk_score,
    CASE
        WHEN risk_score >= 55 THEN 'High Risk'
        WHEN risk_score >= 30 THEN 'Medium Risk'
        ELSE 'Low Risk'
    END AS risk_segment
FROM customer_risk_scores;

-- --------------------------------------------------------------
-- 3. WINDOW FUNCTIONS: CUSTOMER RANKING & COHORT METRICS
-- --------------------------------------------------------------

-- 3a. Rank customers by spend within each contract type
SELECT
    customer_id,
    contract_type,
    total_charges,
    RANK() OVER (PARTITION BY contract_type ORDER BY total_charges DESC) AS spend_rank_in_contract,
    ROUND(AVG(total_charges) OVER (PARTITION BY contract_type), 2)       AS avg_spend_in_contract
FROM customers_enriched
ORDER BY contract_type, spend_rank_in_contract
LIMIT 100;

-- 3b. Running (cumulative) churned-customer count ordered by tenure
--     -- useful for a "churn by tenure month" cumulative chart
SELECT
    tenure,
    COUNT(*) FILTER (WHERE churn_flag = 1) AS churned_this_tenure,
    SUM(COUNT(*) FILTER (WHERE churn_flag = 1)) OVER (ORDER BY tenure) AS cumulative_churned
FROM customers_enriched
GROUP BY tenure
ORDER BY tenure;

-- 3c. Percentile ranking of monthly charges (for high-value customer flagging)
SELECT
    customer_id,
    monthly_charges,
    NTILE(4) OVER (ORDER BY monthly_charges) AS spend_quartile
FROM customers_enriched;

-- --------------------------------------------------------------
-- 4. AGGREGATE SUMMARY TABLES (feed Power BI / reporting layer)
-- --------------------------------------------------------------

-- 4a. Churn rate by contract type
DROP VIEW IF EXISTS vw_churn_by_contract;
CREATE VIEW vw_churn_by_contract AS
SELECT
    contract_type,
    COUNT(*)                                              AS total_customers,
    SUM(churn_flag)                                        AS churned_customers,
    ROUND(100.0 * SUM(churn_flag) / COUNT(*), 2)            AS churn_rate_pct,
    ROUND(AVG(monthly_charges), 2)                          AS avg_monthly_charges
FROM customers_enriched
GROUP BY contract_type
ORDER BY churn_rate_pct DESC;

-- 4b. Churn rate by age group and gender (join-style multi-dimension cut)
DROP VIEW IF EXISTS vw_churn_by_demographics;
CREATE VIEW vw_churn_by_demographics AS
SELECT
    age_group,
    gender,
    COUNT(*)                                    AS total_customers,
    SUM(churn_flag)                             AS churned_customers,
    ROUND(100.0 * SUM(churn_flag) / COUNT(*), 2) AS churn_rate_pct
FROM customers_enriched
GROUP BY age_group, gender
ORDER BY age_group, gender;

-- 4c. Revenue lost to churn
DROP VIEW IF EXISTS vw_revenue_impact;
CREATE VIEW vw_revenue_impact AS
SELECT
    SUM(monthly_charges) FILTER (WHERE churn_flag = 1) AS monthly_revenue_lost,
    SUM(total_charges)   FILTER (WHERE churn_flag = 1) AS lifetime_revenue_lost,
    SUM(monthly_charges) FILTER (WHERE churn_flag = 0) AS retained_monthly_revenue,
    ROUND(100.0 * SUM(monthly_charges) FILTER (WHERE churn_flag = 1)
          / SUM(monthly_charges), 2)                    AS pct_monthly_revenue_at_risk
FROM customers_enriched;

-- 4d. Customer support calls vs churn (bucketed) -- CTE + aggregate example
CREATE OR REPLACE VIEW vw_support_calls_vs_churn AS
WITH call_buckets AS (
    SELECT
        CASE
            WHEN customer_support_calls = 0 THEN '0 Calls'
            WHEN customer_support_calls BETWEEN 1 AND 2 THEN '1-2 Calls'
            WHEN customer_support_calls BETWEEN 3 AND 4 THEN '3-4 Calls'
            ELSE '5+ Calls'
        END AS call_bucket,
        churn_flag
    FROM customers_enriched
)
SELECT
    call_bucket,
    COUNT(*)                                     AS total_customers,
    SUM(churn_flag)                              AS churned_customers,
    ROUND(100.0 * SUM(churn_flag) / COUNT(*), 2)  AS churn_rate_pct
FROM call_buckets
GROUP BY call_bucket
ORDER BY churn_rate_pct DESC;
