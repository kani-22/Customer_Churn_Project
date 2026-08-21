"""
01_eda.py
Customer Churn Prediction & Analytics Dashboard
------------------------------------------------
Exploratory Data Analysis:
- Missing value analysis
- Duplicate handling
- Outlier detection (IQR method)
- Churn distribution
- Correlation analysis
- Feature-level analysis with professional visualizations

Run: python 01_eda.py
Outputs: PNG charts saved to ./outputs/
"""

import os
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns

sns.set_theme(style="whitegrid", palette="Set2")
plt.rcParams["figure.dpi"] = 120

DATA_PATH = "../Dataset/telecom_customer_churn.csv"
OUT_DIR = "outputs"
os.makedirs(OUT_DIR, exist_ok=True)

# ------------------------------------------------------------------
# 1. LOAD DATA
# ------------------------------------------------------------------
df = pd.read_csv(DATA_PATH)
print("Shape:", df.shape)
print(df.head())

# ------------------------------------------------------------------
# 2. DATA CLEANING (mirrors the SQL cleaning layer, in Python)
# ------------------------------------------------------------------
# 2a. Standardize text
df["Gender"] = df["Gender"].astype(str).str.strip().str.title()
df["ContractType"] = df["ContractType"].astype(str).str.strip().str.title()
df["ContractType"] = df["ContractType"].replace({"Month-To-Month": "Month-to-Month"})

# 2b. Fix negative charges (data entry errors)
df["MonthlyCharges"] = df["MonthlyCharges"].abs()

# 2c. Drop exact duplicates
before = len(df)
df = df.drop_duplicates(subset=["CustomerID"], keep="first")
print(f"Removed {before - len(df)} duplicate rows.")

# 2d. Missing value analysis
missing = df.isna().sum()
missing_pct = (missing / len(df) * 100).round(2)
missing_report = pd.DataFrame({"missing_count": missing, "missing_pct": missing_pct})
missing_report = missing_report[missing_report["missing_count"] > 0].sort_values("missing_count", ascending=False)
print("\nMissing value report:\n", missing_report)

fig, ax = plt.subplots(figsize=(7, 4))
sns.barplot(x=missing_report.index, y=missing_report["missing_pct"], ax=ax, color="#4C72B0")
ax.set_title("Missing Values by Column (%)", fontsize=13, fontweight="bold")
ax.set_ylabel("% Missing")
ax.set_xlabel("")
plt.xticks(rotation=30, ha="right")
plt.tight_layout()
plt.savefig(f"{OUT_DIR}/01_missing_values.png")
plt.close()

# 2e. Impute missing values
df["TotalCharges"] = df["TotalCharges"].fillna(df["MonthlyCharges"] * df["Tenure"].replace(0, 1))
df["Gender"] = df["Gender"].fillna(df["Gender"].mode()[0])
df["PaymentMethod"] = df["PaymentMethod"].fillna("Unknown")
df["SatisfactionScore"] = df["SatisfactionScore"].fillna(df["SatisfactionScore"].median())

assert df.isna().sum().sum() == 0, "Nulls remain after imputation!"
print("\nAll nulls handled. Final shape:", df.shape)

df.to_csv(f"{OUT_DIR}/clean_dataset.csv", index=False)

# ------------------------------------------------------------------
# 3. OUTLIER DETECTION (IQR method)
# ------------------------------------------------------------------
def iqr_outliers(series):
    q1, q3 = series.quantile([0.25, 0.75])
    iqr = q3 - q1
    lower, upper = q1 - 1.5 * iqr, q3 + 1.5 * iqr
    return series[(series < lower) | (series > upper)], lower, upper

num_cols = ["Age", "Tenure", "MonthlyCharges", "TotalCharges", "CustomerSupportCalls"]
outlier_summary = {}
for col in num_cols:
    outliers, lower, upper = iqr_outliers(df[col])
    outlier_summary[col] = {"count": len(outliers), "pct": round(len(outliers) / len(df) * 100, 2),
                             "lower_bound": round(lower, 2), "upper_bound": round(upper, 2)}

outlier_df = pd.DataFrame(outlier_summary).T
print("\nOutlier summary (IQR method):\n", outlier_df)

fig, axes = plt.subplots(1, len(num_cols), figsize=(4 * len(num_cols), 4))
for i, col in enumerate(num_cols):
    sns.boxplot(y=df[col], ax=axes[i], color="#55A868")
    axes[i].set_title(col, fontsize=10)
plt.suptitle("Outlier Detection — Boxplots (IQR Method)", fontsize=13, fontweight="bold")
plt.tight_layout()
plt.savefig(f"{OUT_DIR}/02_outlier_boxplots.png")
plt.close()

# ------------------------------------------------------------------
# 4. CHURN DISTRIBUTION
# ------------------------------------------------------------------
churn_counts = df["Churn"].value_counts()
churn_rate = round(churn_counts["Yes"] / len(df) * 100, 2)
print(f"\nOverall churn rate: {churn_rate}%")

fig, ax = plt.subplots(1, 2, figsize=(11, 4.5))
sns.countplot(x="Churn", data=df, ax=ax[0], palette=["#4C72B0", "#C44E52"])
ax[0].set_title("Churn Count", fontweight="bold")
for p in ax[0].patches:
    ax[0].annotate(f"{int(p.get_height())}", (p.get_x() + p.get_width()/2, p.get_height()),
                    ha="center", va="bottom", fontsize=10)

ax[1].pie(churn_counts, labels=churn_counts.index, autopct="%1.1f%%",
          colors=["#4C72B0", "#C44E52"], startangle=90, explode=[0, 0.05])
ax[1].set_title("Churn Distribution", fontweight="bold")
plt.suptitle(f"Customer Churn Overview — Overall Churn Rate: {churn_rate}%", fontsize=13, fontweight="bold")
plt.tight_layout()
plt.savefig(f"{OUT_DIR}/03_churn_distribution.png")
plt.close()

# ------------------------------------------------------------------
# 5. CHURN BY CONTRACT TYPE, TENURE, SATISFACTION, SUPPORT CALLS
# ------------------------------------------------------------------
fig, axes = plt.subplots(2, 2, figsize=(13, 10))

sns.barplot(
    data=df.groupby("ContractType")["Churn"].apply(lambda s: (s == "Yes").mean() * 100).reset_index(),
    x="ContractType", y="Churn", ax=axes[0, 0], color="#DD8452"
)
axes[0, 0].set_title("Churn Rate by Contract Type", fontweight="bold")
axes[0, 0].set_ylabel("Churn Rate (%)")

sns.histplot(data=df, x="Tenure", hue="Churn", multiple="stack", bins=24, ax=axes[0, 1],
             palette=["#4C72B0", "#C44E52"])
axes[0, 1].set_title("Tenure Distribution by Churn", fontweight="bold")

sns.barplot(
    data=df.groupby("SatisfactionScore")["Churn"].apply(lambda s: (s == "Yes").mean() * 100).reset_index(),
    x="SatisfactionScore", y="Churn", ax=axes[1, 0], color="#8172B2"
)
axes[1, 0].set_title("Churn Rate by Satisfaction Score", fontweight="bold")
axes[1, 0].set_ylabel("Churn Rate (%)")

sns.barplot(
    data=df.groupby("CustomerSupportCalls")["Churn"].apply(lambda s: (s == "Yes").mean() * 100).reset_index(),
    x="CustomerSupportCalls", y="Churn", ax=axes[1, 1], color="#937860"
)
axes[1, 1].set_title("Churn Rate by Support Calls", fontweight="bold")
axes[1, 1].set_ylabel("Churn Rate (%)")

plt.suptitle("Feature Analysis vs Churn", fontsize=15, fontweight="bold")
plt.tight_layout()
plt.savefig(f"{OUT_DIR}/04_feature_vs_churn.png")
plt.close()

# ------------------------------------------------------------------
# 6. CORRELATION ANALYSIS
# ------------------------------------------------------------------
corr_df = df.copy()
corr_df["ChurnFlag"] = (corr_df["Churn"] == "Yes").astype(int)
corr_cols = ["Age", "Tenure", "MonthlyCharges", "TotalCharges",
             "CustomerSupportCalls", "SatisfactionScore", "ChurnFlag"]
corr_matrix = corr_df[corr_cols].corr()

fig, ax = plt.subplots(figsize=(8, 6))
sns.heatmap(corr_matrix, annot=True, fmt=".2f", cmap="coolwarm", center=0, ax=ax)
ax.set_title("Correlation Matrix (Numeric Features vs Churn)", fontweight="bold")
plt.tight_layout()
plt.savefig(f"{OUT_DIR}/05_correlation_heatmap.png")
plt.close()

print("\nCorrelation with churn:\n", corr_matrix["ChurnFlag"].sort_values(ascending=False))

# ------------------------------------------------------------------
# 7. MONTHLY CHARGES DISTRIBUTION BY CHURN
# ------------------------------------------------------------------
fig, ax = plt.subplots(figsize=(8, 5))
sns.kdeplot(data=df, x="MonthlyCharges", hue="Churn", fill=True, common_norm=False,
            palette=["#4C72B0", "#C44E52"], alpha=0.4, ax=ax)
ax.set_title("Monthly Charges Distribution by Churn Status", fontweight="bold")
plt.tight_layout()
plt.savefig(f"{OUT_DIR}/06_monthly_charges_kde.png")
plt.close()

print("\nEDA complete. Charts saved to:", OUT_DIR)
missing_report.to_csv(f"{OUT_DIR}/missing_value_report.csv")
outlier_df.to_csv(f"{OUT_DIR}/outlier_report.csv")
