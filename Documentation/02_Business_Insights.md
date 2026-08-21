# Step 5: Business Insights

All figures below are computed directly from the cleaned 6,500-record dataset and the
Random Forest / Logistic Regression model outputs (see `/Python/outputs/`).

1. **Overall churn rate is 30.5%** — roughly 1 in 3 customers churns, a materially high
   rate for a subscription telecom business and a clear signal that retention needs
   active management, not a "set and forget" approach.

2. **Contract type is the single strongest churn driver.** Month-to-Month customers
   churn at **39.9%**, versus **21.9%** for One-Year and just **14.2%** for Two-Year
   contracts. Customers with no long-term commitment are nearly 3x more likely to leave
   than customers on two-year contracts.

3. **Satisfaction score is the top predictive feature in the ML model** (24% of Random
   Forest feature importance) and has the strongest linear correlation with churn
   (-0.27). Customers rating satisfaction 1-2 churn far more often than those rating 4-5.

4. **Tenure and churn are inversely related** (correlation -0.22). New customers
   (0-6 months) churn at a much higher rate than long-tenured customers — the first
   six months are the highest-risk window and the best point to intervene.

5. **Customer support call volume correlates positively with churn** (+0.11). Customers
   making 5+ support calls churn noticeably more than those with 0-2 calls, suggesting
   unresolved issues (not just contact frequency) are pushing customers out.

6. **Fiber Optic internet customers churn more (37.3%) than DSL (26.5%) or No-Internet
   customers (22.2%).** This is counter-intuitive (fiber is the "premium" product) and
   likely reflects higher price sensitivity and higher service expectations among fiber
   subscribers — worth a dedicated CX review.

7. **Electronic Check payment users churn the most among payment methods (34.3%)**,
   versus Bank Transfer (27.9%) and Credit Card (27.4%) users. Automatic/recurring
   payment methods are associated with lower churn — likely a proxy for lower friction
   and higher commitment.

8. **Monthly charges have a positive, moderate correlation with churn (+0.14)** — higher
   bills increase churn risk, but the effect is smaller than contract type or
   satisfaction, suggesting price alone isn't the primary driver; perceived value is.

9. **High-risk segment identified: 1,649 customers (~25% of the base)** carry a
   model-predicted churn probability above 60%. This group should be the first target
   for retention outreach given limited retention budget.

10. **The typical high-risk customer profile:** Month-to-Month contract, low
    satisfaction score (1-2), tenure under 6 months, 3+ support calls, and paying by
    Electronic Check — when three or more of these co-occur, churn probability rises
    sharply.

11. **Revenue exposure is concentrated, not evenly spread.** Churned customers account
    for **₹1,33,806 of the ₹4,05,725 total monthly recurring revenue (33%)** — losing
    a third of revenue to a group that is identifiable in advance is the core business
    case for this project.

12. **Logistic Regression slightly outperforms Random Forest on this dataset**
    (ROC-AUC 0.788 vs 0.775, Recall 0.73 vs 0.68) — for a churn use case where missing
    an actual churner is costlier than a false alarm, the higher-recall model is the
    better operational choice even though both are close in overall accuracy.
