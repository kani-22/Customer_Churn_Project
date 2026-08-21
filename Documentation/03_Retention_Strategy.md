# Step 6: Retention Strategy & Business Recommendations

## 1. Contract Optimization
**Action:** Offer a structured incentive to migrate Month-to-Month customers (39.9%
churn) onto One-Year or Two-Year contracts — e.g., one month free or a 10% discount
for a 12-month commitment.
**Estimated impact:** If even 20% of the ~3,570 Month-to-Month customers convert to
annual contracts and their churn rate falls to the One-Year average (21.9%), that's
roughly **125 retained customers/quarter**, worth an estimated
**₹9-11 lakh in annual recurring revenue** at current average charges.

## 2. First-6-Months Onboarding Program
**Action:** Since new customers (0-6 month tenure) show the highest churn risk, launch
a structured onboarding journey: welcome call at day 7, proactive check-in at day 30,
and a loyalty milestone reward at day 90.
**Estimated impact:** Reducing early-tenure churn by even 15% would meaningfully lower
overall churn given how disproportionately new customers churn — this is the highest
-leverage, lowest-cost intervention available.

## 3. Support-Call Triage & Escalation
**Action:** Customers with 3+ support calls should be automatically flagged for
supervisor-level follow-up rather than routine queue handling — repeated contact is a
churn warning sign, not just an operational cost.
**Estimated impact:** Targeted resolution for the ~15% of customers with 3+ calls could
meaningfully cut churn within that specific segment.

## 4. Satisfaction-Triggered Save Desk
**Action:** Any customer scoring 1-2 on satisfaction should be automatically routed to
a "save desk" with authority to offer a discount, service upgrade, or credit — not
left to the standard support flow. Satisfaction score is the model's #1 predictive
feature.
**Estimated impact:** This is the segment with the highest concentration of the 1,649
"High Risk" customers — direct intervention here has the best chance of moving the
needle on total churn.

## 5. Fiber Optic Experience Review
**Action:** Investigate why Fiber Optic customers churn more (37.3%) than DSL (26.5%)
despite being the premium product — likely candidates: price-to-value perception,
installation/reliability issues, or aggressive competitor offers targeting this segment.
**Estimated impact:** Fiber customers also carry the highest average bill — even a
modest churn reduction here protects disproportionate revenue.

## 6. Payment Method Nudge
**Action:** Incentivize Electronic Check users (34.3% churn, the highest of any payment
method) to switch to Bank Transfer or Credit Card auto-pay with a small one-time credit.
**Estimated impact:** Auto-pay customers churn ~7 points lower — reducing payment
friction is a low-cost, high-ROI lever.

## 7. Loyalty & Milestone Rewards
**Action:** Introduce tenure-based loyalty tiers (1-year, 2-year, 3-year) with
increasing perks (bill credits, priority support, service upgrades) to reward and
reinforce long-tenure behavior, reinforcing the natural tenure-churn relationship
already visible in the data.

## 8. Proactive Retention Targeting via the ML Model
**Action:** Operationalize the model's `ChurnProbability` score as a monthly batch
job. Route the top-decile risk customers directly to the retention team with a
suggested offer, instead of waiting for cancellation requests.
**Estimated impact:** Even a modest 10% save rate on the 1,649 High Risk customers
protects roughly **₹22 lakh/year** in recurring revenue (165 customers x average
monthly charge x 12).

## Summary — Prioritized Roadmap
| Priority | Initiative | Effort | Expected Impact |
|---|---|---|---|
| 1 | Satisfaction-triggered save desk | Medium | High |
| 2 | ML-driven proactive retention targeting | Medium | High |
| 3 | Contract migration incentives | Low | High |
| 4 | First-6-months onboarding | Medium | Medium-High |
| 5 | Support-call triage | Low | Medium |
| 6 | Payment method nudge | Low | Medium |
| 7 | Fiber experience review | High | Medium |
| 8 | Loyalty tiers | Medium | Medium (long-term) |

*Note: Rupee estimates are illustrative, derived from the dataset's own average charges
and churn deltas — intended to demonstrate the analytical method (impact sizing) that a
Data Analyst is expected to apply, not audited financial projections.*
