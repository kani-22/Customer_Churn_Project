# Step 7: Power BI Dashboard — Design & DAX Measures

## Data Model
Import `Python/outputs/customers_scored.csv` (the final scored dataset — includes the
cleaned fields plus `ChurnProbability` and `PredictedRiskSegment` from the ML model)
as the single fact table `Customers`. Optionally build a small `DateTable` if you add a
signup-date field for time-trend analysis.

Recommended calculated columns to add in Power Query / Power BI before building
visuals:
- `Age Group` (18-25, 26-35, 36-45, 46-55, 56-65, 66+)
- `Tenure Bucket` (0-6 Months, 7-12 Months, 1-2 Years, 2-4 Years, 4+ Years)
- `Churn Flag` = `IF([Churn] = "Yes", 1, 0)`

---

## Page 1 — Executive Summary
**Visuals:** KPI cards (Total Customers, Churn Rate, Monthly Revenue, Retention %,
Revenue at Risk), a churn trend line if a date field is available, and a donut chart of
Churn vs Retained.

### DAX Measures
```dax
Total Customers = DISTINCTCOUNT(Customers[CustomerID])

Churned Customers = CALCULATE([Total Customers], Customers[Churn] = "Yes")

Retained Customers = CALCULATE([Total Customers], Customers[Churn] = "No")

Churn Rate % =
DIVIDE([Churned Customers], [Total Customers], 0)

Retention Rate % = 1 - [Churn Rate %]

Total Monthly Revenue = SUM(Customers[MonthlyCharges])

Total Lifetime Revenue = SUM(Customers[TotalCharges])

Average Monthly Charge = AVERAGE(Customers[MonthlyCharges])

Average Satisfaction Score = AVERAGE(Customers[SatisfactionScore])

Average Tenure (Months) = AVERAGE(Customers[Tenure])
```

---

## Page 2 — Churn Analysis
**Visuals:** Clustered bar (Churn by Gender), clustered bar (Churn by Contract Type),
bar chart (Churn by Age Group), line/area chart (Churn by Tenure Bucket), and a matrix
combining Contract Type x Internet Service churn rate.

### DAX Measures
```dax
Churn Rate by Gender =
CALCULATE([Churn Rate %], ALLEXCEPT(Customers, Customers[Gender]))

Churn Rate by Contract =
CALCULATE([Churn Rate %], ALLEXCEPT(Customers, Customers[ContractType]))

Churn Rate by Age Group =
CALCULATE([Churn Rate %], ALLEXCEPT(Customers, Customers[Age Group]))

Churn Rate by Tenure Bucket =
CALCULATE([Churn Rate %], ALLEXCEPT(Customers, Customers[Tenure Bucket]))

Churn Rate by Internet Service =
CALCULATE([Churn Rate %], ALLEXCEPT(Customers, Customers[InternetService]))

Churn Rate by Payment Method =
CALCULATE([Churn Rate %], ALLEXCEPT(Customers, Customers[PaymentMethod]))

High Support-Call Churn Rate =
CALCULATE(
    [Churn Rate %],
    Customers[CustomerSupportCalls] >= 3
)

Churn Rate Rank by Contract =
RANKX(ALL(Customers[ContractType]), [Churn Rate by Contract], , DESC)
```

---

## Page 3 — Customer Segmentation
**Visuals:** Donut/bar chart of `PredictedRiskSegment` distribution, KPI cards for
High/Medium/Low Risk counts, a table of top 20 high-risk customers by revenue, and a
scatter plot of `ChurnProbability` vs `MonthlyCharges` colored by risk segment.

### DAX Measures
```dax
High Risk Customers =
CALCULATE([Total Customers], Customers[PredictedRiskSegment] = "High Risk")

Medium Risk Customers =
CALCULATE([Total Customers], Customers[PredictedRiskSegment] = "Medium Risk")

Low Risk Customers =
CALCULATE([Total Customers], Customers[PredictedRiskSegment] = "Low Risk")

High Risk % of Base =
DIVIDE([High Risk Customers], [Total Customers], 0)

Average Churn Probability =
AVERAGE(Customers[ChurnProbability])

High Risk Revenue Exposure =
CALCULATE(
    SUM(Customers[MonthlyCharges]),
    Customers[PredictedRiskSegment] = "High Risk"
)

High Risk Avg Satisfaction =
CALCULATE(
    AVERAGE(Customers[SatisfactionScore]),
    Customers[PredictedRiskSegment] = "High Risk"
)
```

---

## Page 4 — Revenue Impact
**Visuals:** KPI cards (Revenue Lost, Retention Opportunity, % Revenue at Risk),
waterfall chart (Total Revenue -> Revenue Lost -> Net Retained Revenue), bar chart of
revenue lost by contract type / internet service.

### DAX Measures
```dax
Revenue Lost to Churn =
CALCULATE(SUM(Customers[MonthlyCharges]), Customers[Churn] = "Yes")

Revenue Lost (Lifetime) =
CALCULATE(SUM(Customers[TotalCharges]), Customers[Churn] = "Yes")

% Revenue at Risk =
DIVIDE([Revenue Lost to Churn], [Total Monthly Revenue], 0)

Retained Monthly Revenue =
CALCULATE(SUM(Customers[MonthlyCharges]), Customers[Churn] = "No")

Retention Opportunity (High Risk) =
CALCULATE(
    SUM(Customers[MonthlyCharges]),
    Customers[PredictedRiskSegment] = "High Risk"
) * 12   -- annualized opportunity if High Risk segment is retained

Simple Revenue Forecast (Next Month) =
VAR CurrentRevenue = [Total Monthly Revenue]
VAR ExpectedChurnLoss = [Revenue Lost to Churn]
RETURN CurrentRevenue - ExpectedChurnLoss

Potential Revenue Saved (10% Save Rate on High Risk) =
[Retention Opportunity (High Risk)] * 0.10
```

---

## Suggested Slicers (all pages)
`ContractType`, `InternetService`, `Gender`, `Age Group`, `Tenure Bucket`,
`PredictedRiskSegment`, `PaymentMethod`.

## Design Notes
- Color code Churn = red/orange, Retained = blue/green consistently across all pages.
- Use card visuals with conditional formatting (red if Churn Rate % > 30%) on the
  Executive Summary page for instant visual triage.
- Add a bookmark-based "story mode" (Executive Summary -> Churn Analysis -> Segments ->
  Revenue Impact) to present the dashboard as a narrative during interviews.

## Dashboard Screenshots
*(Add exported PNG/JPG screenshots of each dashboard page here once built in Power BI
Desktop — placeholders below)*

- `screenshots/01_executive_summary.png`
- `screenshots/02_churn_analysis.png`
- `screenshots/03_customer_segmentation.png`
- `screenshots/04_revenue_impact.png`
