"""
02_churn_prediction_model.py
Customer Churn Prediction & Analytics Dashboard
------------------------------------------------
Builds and compares two churn prediction models:
  1. Logistic Regression (baseline, interpretable)
  2. Random Forest (higher performance, feature importance)

Steps: Feature Encoding -> Train/Test Split -> Feature Scaling ->
       Model Training -> Evaluation -> Model Comparison -> Save best model

Run: python 02_churn_prediction_model.py
"""

import os
import joblib
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns

from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler, LabelEncoder
from sklearn.linear_model import LogisticRegression
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import (
    accuracy_score, precision_score, recall_score, f1_score,
    roc_auc_score, roc_curve, confusion_matrix, classification_report
)

sns.set_theme(style="whitegrid")
OUT_DIR = "outputs"
os.makedirs(OUT_DIR, exist_ok=True)

# ------------------------------------------------------------------
# 1. LOAD CLEANED DATA
# ------------------------------------------------------------------
df = pd.read_csv(f"{OUT_DIR}/clean_dataset.csv")

# ------------------------------------------------------------------
# 2. FEATURE ENGINEERING & ENCODING
# ------------------------------------------------------------------
model_df = df.drop(columns=["CustomerID"]).copy()

# Target
model_df["Churn"] = model_df["Churn"].map({"Yes": 1, "No": 0})

# Label-encode binary/ordinal-ish categorical, one-hot the rest
binary_cols = ["Gender"]
nominal_cols = ["ContractType", "InternetService", "PaymentMethod"]

le = LabelEncoder()
for col in binary_cols:
    model_df[col] = le.fit_transform(model_df[col])

model_df = pd.get_dummies(model_df, columns=nominal_cols, drop_first=True)

X = model_df.drop(columns=["Churn"])
y = model_df["Churn"]

print("Feature matrix shape:", X.shape)
print("Features:", list(X.columns))

# ------------------------------------------------------------------
# 3. TRAIN / TEST SPLIT
# ------------------------------------------------------------------
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2, random_state=42, stratify=y
)
print(f"\nTrain size: {X_train.shape[0]}, Test size: {X_test.shape[0]}")

# ------------------------------------------------------------------
# 4. FEATURE SCALING (needed for Logistic Regression)
# ------------------------------------------------------------------
scaler = StandardScaler()
X_train_scaled = scaler.fit_transform(X_train)
X_test_scaled = scaler.transform(X_test)

# ------------------------------------------------------------------
# 5. MODEL TRAINING
# ------------------------------------------------------------------
log_reg = LogisticRegression(max_iter=1000, class_weight="balanced", random_state=42)
log_reg.fit(X_train_scaled, y_train)

rf = RandomForestClassifier(
    n_estimators=300, max_depth=8, min_samples_leaf=15,
    class_weight="balanced", random_state=42, n_jobs=-1
)
rf.fit(X_train, y_train)

# ------------------------------------------------------------------
# 6. EVALUATION
# ------------------------------------------------------------------
def evaluate(model, X_te, y_te, name):
    preds = model.predict(X_te)
    proba = model.predict_proba(X_te)[:, 1]
    metrics = {
        "Model": name,
        "Accuracy": accuracy_score(y_te, preds),
        "Precision": precision_score(y_te, preds),
        "Recall": recall_score(y_te, preds),
        "F1 Score": f1_score(y_te, preds),
        "ROC-AUC": roc_auc_score(y_te, proba),
    }
    print(f"\n--- {name} ---")
    print(classification_report(y_te, preds, target_names=["No Churn", "Churn"]))
    return metrics, preds, proba

log_metrics, log_preds, log_proba = evaluate(log_reg, X_test_scaled, y_test, "Logistic Regression")
rf_metrics, rf_preds, rf_proba = evaluate(rf, X_test, y_test, "Random Forest")

results_df = pd.DataFrame([log_metrics, rf_metrics]).set_index("Model").round(4)
print("\n=== MODEL COMPARISON ===")
print(results_df)
results_df.to_csv(f"{OUT_DIR}/model_comparison.csv")

best_model_name = results_df["ROC-AUC"].idxmax()
print(f"\nBest model by ROC-AUC: {best_model_name}")

# ------------------------------------------------------------------
# 7. CONFUSION MATRICES
# ------------------------------------------------------------------
fig, axes = plt.subplots(1, 2, figsize=(11, 4.5))
for ax, preds, name in zip(axes, [log_preds, rf_preds], ["Logistic Regression", "Random Forest"]):
    cm = confusion_matrix(y_test, preds)
    sns.heatmap(cm, annot=True, fmt="d", cmap="Blues", ax=ax,
                xticklabels=["No Churn", "Churn"], yticklabels=["No Churn", "Churn"])
    ax.set_title(name, fontweight="bold")
    ax.set_xlabel("Predicted")
    ax.set_ylabel("Actual")
plt.suptitle("Confusion Matrices", fontsize=14, fontweight="bold")
plt.tight_layout()
plt.savefig(f"{OUT_DIR}/07_confusion_matrices.png")
plt.close()

# ------------------------------------------------------------------
# 8. ROC CURVE COMPARISON
# ------------------------------------------------------------------
fig, ax = plt.subplots(figsize=(7, 6))
for proba, name in zip([log_proba, rf_proba], ["Logistic Regression", "Random Forest"]):
    fpr, tpr, _ = roc_curve(y_test, proba)
    auc = roc_auc_score(y_test, proba)
    ax.plot(fpr, tpr, label=f"{name} (AUC = {auc:.3f})", linewidth=2)
ax.plot([0, 1], [0, 1], linestyle="--", color="gray")
ax.set_xlabel("False Positive Rate")
ax.set_ylabel("True Positive Rate")
ax.set_title("ROC Curve — Model Comparison", fontweight="bold")
ax.legend()
plt.tight_layout()
plt.savefig(f"{OUT_DIR}/08_roc_curve.png")
plt.close()

# ------------------------------------------------------------------
# 9. FEATURE IMPORTANCE (Random Forest)
# ------------------------------------------------------------------
importances = pd.Series(rf.feature_importances_, index=X.columns).sort_values(ascending=False)
fig, ax = plt.subplots(figsize=(8, 6))
sns.barplot(x=importances.values[:10], y=importances.index[:10], ax=ax, color="#4C72B0")
ax.set_title("Top 10 Feature Importances — Random Forest", fontweight="bold")
ax.set_xlabel("Importance")
plt.tight_layout()
plt.savefig(f"{OUT_DIR}/09_feature_importance.png")
plt.close()

print("\nTop features driving churn:\n", importances.head(10))

# ------------------------------------------------------------------
# 10. SAVE BEST MODEL + SCORE FULL CUSTOMER BASE (for Power BI)
# ------------------------------------------------------------------
joblib.dump(rf, f"{OUT_DIR}/random_forest_churn_model.pkl")
joblib.dump(scaler, f"{OUT_DIR}/scaler.pkl")

df["ChurnProbability"] = rf.predict_proba(X)[:, 1]
df["PredictedRiskSegment"] = pd.cut(
    df["ChurnProbability"], bins=[-0.01, 0.3, 0.6, 1.0],
    labels=["Low Risk", "Medium Risk", "High Risk"]
)
df.to_csv(f"{OUT_DIR}/customers_scored.csv", index=False)

print("\nModel artifacts and scored customer file saved to:", OUT_DIR)
print(df["PredictedRiskSegment"].value_counts())
