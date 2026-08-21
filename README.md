# 📊 Customer Churn Prediction & Analytics Dashboard

An end-to-end data analytics portfolio project: SQL data cleaning → Python EDA →
Machine Learning churn prediction → Power BI dashboard, built on a realistic
6,500-record telecom customer dataset.

> Built for Data Analyst / Junior Data Scientist campus placements. Every SQL query
> and Python script in this repo is production-tested and runnable — this is not
> pseudocode.

---

## 🎯 Project Overview

Telecom companies typically lose 20-35% of subscribers annually. This project answers
three business questions:
1. **Where** is churn concentrated (which customer segments, contract types, services)?
2. **Why** are customers churning (which factors actually drive it)?
3. **Who** is likely to churn next, so retention teams can act *before* cancellation?

**Key result:** Identified a 1,649-customer high-risk segment (25% of the base)
carrying **₹1,33,806/month** in at-risk recurring revenue, with a Logistic Regression
model achieving **0.79 ROC-AUC** and **73% recall** on the churn class.

---

## 🏗️ Architecture

```
Raw CSV Data
     │
     ▼
┌─────────────────────┐
│   SQL (PostgreSQL)   │  Cleaning → Dedup → Validation → Feature Views (CTEs, Window Fns)
└─────────┬────────────┘
          ▼
┌─────────────────────┐
│  Python (Pandas/NumPy)│  EDA → Missing/Outlier Analysis → Correlation → Visualization
└─────────┬────────────┘
          ▼
┌─────────────────────┐
│ Python (scikit-learn) │  Logistic Regression + Random Forest → Evaluation → Scoring
└─────────┬────────────┘
          ▼
┌─────────────────────┐
│      Power BI         │  Executive Summary / Churn Analysis / Segmentation / Revenue
└─────────────────────┘
```

---

## 🛠️ Tools Used
| Layer | Tools |
|---|---|
| Data Storage / Cleaning | SQL (PostgreSQL syntax — CTEs, window functions, views, joins) |
| Data Analysis | Python, Pandas, NumPy |
| Visualization (EDA) | Matplotlib, Seaborn |
| Machine Learning | scikit-learn (Logistic Regression, Random Forest) |
| BI Dashboard | Power BI, DAX |
| Version Control | Git / GitHub |

---

## 📂 Project Structure
```
Customer_Churn_Project/
│
├── Dataset/
│   └── telecom_customer_churn.csv          # 6,500-record raw dataset (with realistic dirty data)
│
├── SQL/
│   ├── 01_data_cleaning.sql                # Null handling, dedup, standardization, validation
│   ├── 02_data_transformation.sql          # Feature engineering, risk scores, window functions, views
│   └── 03_business_insight_queries.sql     # CTE/JOIN-driven analytical queries
│
├── Python/
│   ├── 01_eda.py                           # Missing values, outliers, distributions, correlation
│   ├── 02_churn_prediction_model.py        # Model training, evaluation, scoring
│   └── outputs/                            # Generated charts, cleaned data, model artifacts
│
├── PowerBI/
│   ├── PowerBI_Dashboard_Design_and_DAX.md # 4-page dashboard design + 25 DAX measures
│   └── screenshots/                        # Dashboard screenshots (add after building in Power BI Desktop)
│
├── Documentation/
│   ├── 01_Business_Problem.md
│   ├── 02_Business_Insights.md
│   ├── 03_Retention_Strategy.md
│   ├── 04_Resume_Content.md
│   └── 05_Model_Results_Summary.md
│
└── README.md
```

---

## 🚀 How to Run

**1. SQL layer** (PostgreSQL, or adapt syntax for MySQL/SQL Server)
```bash
psql -d your_db -f SQL/01_data_cleaning.sql
psql -d your_db -f SQL/02_data_transformation.sql
psql -d your_db -f SQL/03_business_insight_queries.sql
```

**2. Python layer**
```bash
cd Python
pip install pandas numpy matplotlib seaborn scikit-learn joblib
python 01_eda.py
python 02_churn_prediction_model.py
```
Outputs (charts, cleaned CSV, scored CSV, trained model) land in `Python/outputs/`.

**3. Power BI layer**
- Open Power BI Desktop → Get Data → `Python/outputs/customers_scored.csv`
- Follow `PowerBI/PowerBI_Dashboard_Design_and_DAX.md` to build the 4 pages and add
  the DAX measures provided.

---

## 🔑 Key Insights
- **Contract type is the #1 churn driver:** Month-to-Month customers churn at 39.9%
  vs 14.2% for Two-Year contracts.
- **Satisfaction score is the strongest predictive feature** in the ML model (24%
  feature importance) — low-satisfaction customers should be routed to a save desk.
- **New customers are highest-risk:** churn is concentrated in the first 6 months of
  tenure — the highest-leverage window for onboarding intervention.
- **₹1.3L+/month revenue is tied to churned accounts** (33% of total MRR) —
  quantifying the business cost of inaction.
- **1,649 customers (25% of the base) are model-flagged High Risk**, giving the
  retention team a prioritized, actionable target list instead of guessing.

Full list of 12 insights and the retention strategy roadmap: see
`Documentation/02_Business_Insights.md` and `Documentation/03_Retention_Strategy.md`.

---

## 📸 Dashboard Screenshots
*(Placeholders — replace with actual exported PNGs after building the dashboard in
Power BI Desktop)*

| Executive Summary | Churn Analysis |
|---|---|
| `PowerBI/screenshots/01_executive_summary.png` | `PowerBI/screenshots/02_churn_analysis.png` |

| Customer Segmentation | Revenue Impact |
|---|---|
| `PowerBI/screenshots/03_customer_segmentation.png` | `PowerBI/screenshots/04_revenue_impact.png` |

---

## 🔮 Future Improvements
- Deploy the model as a lightweight API (FastAPI/Flask) for real-time scoring
- Add XGBoost/LightGBM and hyperparameter tuning for a further accuracy/recall lift
- Incorporate SHAP explainability for per-customer "why is this customer at risk"
- Build a true time-series component (monthly cohort tracking) once longitudinal data
  is available
- Automate the SQL → Python → Power BI refresh pipeline with a scheduler (Airflow /
  Power BI dataflow refresh)
- A/B test the retention interventions proposed in `03_Retention_Strategy.md` and
  feed actual save-rate results back into future model iterations

---

## 📄 License
This is a portfolio/educational project using a synthetically generated dataset
modeled on realistic telecom churn patterns. Free to reuse and adapt for learning
and resume purposes.
