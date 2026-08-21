/* ============================================================
   FILE: 03_business_insight_queries.sql
   PURPOSE: Analytical queries answering specific business
            questions — the SQL portion of the analysis story.
   ============================================================ */

-- --------------------------------------------------------------
-- Q1. Which contract type has the highest churn rate?
-- --------------------------------------------------------------
SELECT * FROM vw_churn_by_contract;

-- --------------------------------------------------------------
-- Q2. Top 20 highest-value customers currently at High Risk
--     (JOIN customers_enriched with customer_segments)
-- --------------------------------------------------------------
SELECT
    e.customer_id,
    e.contract_type,
    e.tenure,
    e.monthly_charges,
    e.satisfaction_score,
    s.risk_score,
    s.risk_segment
FROM customers_enriched e
JOIN customer_segments s ON s.customer_id = e.customer_id
WHERE s.risk_segment = 'High Risk'
ORDER BY e.monthly_charges DESC
LIMIT 20;

-- --------------------------------------------------------------
-- Q3. Does satisfaction score correlate with churn?
--     Average churn rate at each satisfaction level.
-- --------------------------------------------------------------
SELECT
    satisfaction_score,
    COUNT(*)                                     AS total_customers,
    SUM(churn_flag)                              AS churned,
    ROUND(100.0 * SUM(churn_flag) / COUNT(*), 2)  AS churn_rate_pct
FROM customers_enriched
GROUP BY satisfaction_score
ORDER BY satisfaction_score;

-- --------------------------------------------------------------
-- Q4. Customer Lifetime Value (CLV) proxy vs churn, by payment method
--     CTE + aggregate + JOIN to overall average for comparison
-- --------------------------------------------------------------
WITH payment_summary AS (
    SELECT
        payment_method,
        ROUND(AVG(total_charges), 2)                 AS avg_clv,
        ROUND(100.0 * SUM(churn_flag) / COUNT(*), 2)  AS churn_rate_pct,
        COUNT(*)                                      AS total_customers
    FROM customers_enriched
    GROUP BY payment_method
),
overall AS (
    SELECT ROUND(AVG(total_charges), 2) AS overall_avg_clv
    FROM customers_enriched
)
SELECT
    p.payment_method,
    p.total_customers,
    p.avg_clv,
    o.overall_avg_clv,
    ROUND(p.avg_clv - o.overall_avg_clv, 2) AS clv_diff_vs_avg,
    p.churn_rate_pct
FROM payment_summary p
CROSS JOIN overall o
ORDER BY p.churn_rate_pct DESC;

-- --------------------------------------------------------------
-- Q5. Tenure cohorts: at what tenure stage do we lose most customers?
--     (window function: % of cohort churned + LAG to see change)
-- --------------------------------------------------------------
WITH cohort AS (
    SELECT
        tenure_bucket,
        COUNT(*)                                     AS total_customers,
        SUM(churn_flag)                              AS churned,
        ROUND(100.0 * SUM(churn_flag) / COUNT(*), 2)  AS churn_rate_pct
    FROM customers_enriched
    GROUP BY tenure_bucket
)
SELECT
    tenure_bucket,
    total_customers,
    churned,
    churn_rate_pct,
    LAG(churn_rate_pct) OVER (ORDER BY
        CASE tenure_bucket
            WHEN '0-6 Months'  THEN 1
            WHEN '7-12 Months' THEN 2
            WHEN '1-2 Years'   THEN 3
            WHEN '2-4 Years'   THEN 4
            ELSE 5
        END) AS prev_bucket_churn_rate,
    churn_rate_pct - LAG(churn_rate_pct) OVER (ORDER BY
        CASE tenure_bucket
            WHEN '0-6 Months'  THEN 1
            WHEN '7-12 Months' THEN 2
            WHEN '1-2 Years'   THEN 3
            WHEN '2-4 Years'   THEN 4
            ELSE 5
        END) AS change_vs_prev_bucket
FROM cohort
ORDER BY
    CASE tenure_bucket
        WHEN '0-6 Months'  THEN 1
        WHEN '7-12 Months' THEN 2
        WHEN '1-2 Years'   THEN 3
        WHEN '2-4 Years'   THEN 4
        ELSE 5
    END;

-- --------------------------------------------------------------
-- Q6. Revenue at risk summary (executive KPI)
-- --------------------------------------------------------------
SELECT * FROM vw_revenue_impact;

-- --------------------------------------------------------------
-- Q7. Internet service type churn comparison
-- --------------------------------------------------------------
SELECT
    internet_service,
    COUNT(*)                                     AS total_customers,
    SUM(churn_flag)                              AS churned,
    ROUND(100.0 * SUM(churn_flag) / COUNT(*), 2)  AS churn_rate_pct,
    ROUND(AVG(monthly_charges), 2)                AS avg_monthly_charges
FROM customers_enriched
GROUP BY internet_service
ORDER BY churn_rate_pct DESC;

-- --------------------------------------------------------------
-- Q8. Support-call intensity vs churn (uses the view built earlier)
-- --------------------------------------------------------------
SELECT * FROM vw_support_calls_vs_churn;

-- --------------------------------------------------------------
-- Q9. Segment size & revenue exposure summary for the dashboard
-- --------------------------------------------------------------
SELECT
    s.risk_segment,
    COUNT(*)                             AS customer_count,
    ROUND(SUM(e.monthly_charges), 2)     AS monthly_revenue_exposure,
    ROUND(AVG(e.satisfaction_score), 2)  AS avg_satisfaction
FROM customer_segments s
JOIN customers_enriched e ON e.customer_id = s.customer_id
GROUP BY s.risk_segment
ORDER BY monthly_revenue_exposure DESC;
