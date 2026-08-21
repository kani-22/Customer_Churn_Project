# Step 1: Business Problem

## Business Objective
TelecomX (fictional telecom operator, modeled on realistic industry data) is losing a
significant share of its subscriber base every quarter. Leadership wants to move from
a reactive "find out after the customer cancels" posture to a **proactive retention
model** — identifying customers likely to churn *before* they leave, understanding
*why* they churn, and acting on that insight through targeted retention offers.

## Problem Statement
Using 6,500 telecom customer records (demographics, billing, service usage, support
interactions, and satisfaction data), build an end-to-end analytics solution that:
1. Cleans and validates raw customer data (SQL + Python)
2. Explores churn patterns and their business drivers (EDA)
3. Predicts the probability that an individual customer will churn (Machine Learning)
4. Surfaces the findings in a self-service Power BI dashboard for business stakeholders

## Success Metrics
| Metric | Target |
|---|---|
| Model ROC-AUC | ≥ 0.75 (achieved: **0.79**, Logistic Regression) |
| Model Recall (Churn class) | ≥ 0.65 (achieved: **0.73**) — catching actual churners matters more than raw accuracy |
| Dashboard adoption | Used weekly by Retention & CX teams |
| Data quality | 100% of null/duplicate/invalid records resolved before analysis |
| Business actionability | ≥ 10 concrete, testable retention actions delivered |

## Expected Business Impact
- **Revenue at risk identified:** ₹1,33,806 / month (≈ 33% of total monthly recurring
  revenue) currently tied to churned accounts — quantifying the size of the problem.
- **Early-warning capability:** ~1,649 customers (25% of the base) are flagged
  "High Risk" by the model, allowing the retention team to intervene before cancellation
  instead of after.
- **Targeted spend:** Instead of blanket discounts to the entire base, retention offers
  can be targeted at the ~25% high-risk segment — a materially more efficient use of the
  retention budget.
- **Contract strategy:** Clear, data-backed case for incentivizing migration from
  month-to-month to annual contracts (40% churn vs 14% churn — see Business Insights).
