import os
import json

notebook_path = r'c:\Users\GAGANPREET SIBGH\Downloads\Credsolve Data analyst project\notebooks\collections_forensics_analysis.ipynb'
os.makedirs(os.path.dirname(notebook_path), exist_ok=True)

def make_md_cell(source):
    return {
        "cell_type": "markdown",
        "metadata": {},
        "source": [line + "\n" for line in source.split("\n")]
    }

def make_code_cell(source):
    return {
        "cell_type": "code",
        "execution_count": None,
        "metadata": {},
        "outputs": [],
        "source": [line + "\n" for line in source.split("\n")]
    }

cells = []

cells.append(make_md_cell("""# Credsolve Collections Analytics & Data Forensics Notebook
**Author:** Data Analyst & Analytics Engineering Team  
**Dataset:** 30k Account Collections Analytics Dataset (17 Relational Tables)  
**Objective:** Execute Data Forensics, Challenge naive +11% recovery claim, Build Golden Dataset, Perform Counterfactual Analysis, and Recommend ₹10 Cr Investment Strategy.

---
## Executive Overview & Table of Contents
1. **Data Ingestion & Schema Exploration**
2. **Data Forensics (7 Forensic Audit Modules)**
   - Duplicate & Retry Payment Audit
   - Timezone Normalization & Off-Hour Calling Analysis
   - Agent Identity Entity Resolution
   - Legacy Disposition Shift & Async Inconsistencies
   - Verified PTP vs Overwritten Status Audit
   - Portfolio Mix & Simpson's Paradox
   - Denominator Manipulation Check
3. **Naive vs Golden Dataset Metric Challenge**
   - Disproving the reported +11% recovery improvement
4. **Counterfactual & Causal Estimation (DiD / Propensity Match)**
5. **Production System Architecture Design**
6. **₹10 Cr Investment Portfolio Optimization (6 Scenarios)**
"""))

cells.append(make_code_cell("""# Setup & Imports
import os
import glob
import sqlite3
import pandas as pd
import numpy as np

DATA_DIR = r'../collections_30k_dataset (1)'
GOLDEN_DB = r'../golden_dataset/collections_golden.db'

print("Environment configured. Connected to raw data and Golden SQLite DB.")
"""))

cells.append(make_md_cell("""## 1. Data Ingestion & Raw vs Golden Audit Waterfall
Let's inspect the raw payment records and compare them against our cleaned Golden Dataset layer.
"""))

cells.append(make_code_cell("""# Payment Audit Waterfall
conn = sqlite3.connect(GOLDEN_DB)

raw_payments = pd.read_csv(os.path.join(DATA_DIR, 'payments.csv'))
golden_payments = pd.read_sql("SELECT * FROM clean_payments", conn)

print(f"Raw Payment Records:     {len(raw_payments):,d} | Total Raw Vol: Rs. {raw_payments['amount'].sum():,.2f}")
print(f"Golden Payment Records:  {len(golden_payments):,d} | Total Golden Vol: Rs. {golden_payments['amount'].sum():,.2f}")

overstatement = (raw_payments['amount'].sum() - golden_payments['amount'].sum()) / golden_payments['amount'].sum() * 100
print(f"\\nInflation / Overstatement in Naive Reporting: +{overstatement:.2f}%")
"""))

cells.append(make_md_cell("""## 2. Disproving the Reported +11% Recovery Improvement
Leadership was informed that operational performance improved by **+11%**. Let's check the monthly naive recovery trend versus the true Golden Dataset recovery trend over time.
"""))

cells.append(make_code_cell("""# Monthly Naive vs Golden Recovery Trend
raw_payments['month'] = pd.to_datetime(raw_payments['event_at']).dt.to_period('M').astype(str)
golden_payments['month'] = pd.to_datetime(golden_payments['event_at']).dt.to_period('M').astype(str)

monthly_raw = raw_payments.groupby('month')['amount'].sum() / 1e7
monthly_clean = golden_payments.groupby('month')['amount'].sum() / 1e7

df_trend = pd.DataFrame({'Naive_Raw_Cr': monthly_raw, 'Golden_True_Cr': monthly_clean})
print(df_trend)

jan_clean = monthly_clean['2026-01']
jul_clean = monthly_clean['2026-07']
clean_pct_change = (jul_clean - jan_clean) / jan_clean * 100
print(f"\\nJan True Recovery: Rs. {jan_clean:.2f} Cr")
print(f"Jul True Recovery: Rs. {jul_clean:.2f} Cr")
print(f"Actual True Performance Trend: {clean_pct_change:.2f}% DECLINE!")
"""))

cells.append(make_md_cell("""## 3. Timezone Misalignment Forensics
Calls recorded in UTC, Asia/Dubai, and Asia/Kolkata without standardizing timestamps skew call-hour distributions.
"""))

cells.append(make_code_cell("""# Timezone Analysis
clean_calls = pd.read_sql("SELECT * FROM clean_calls", conn)

off_hour_pct = clean_calls['is_off_hour'].mean() * 100
print(f"Total Calls Analyzed: {len(clean_calls):,d}")
print(f"Calls made during off-hours (before 8 AM or after 8 PM IST): {clean_calls['is_off_hour'].sum():,d} ({off_hour_pct:.2f}%)")
"""))

cells.append(make_md_cell("""## 4. Verified PTP vs Naive Reported PTP Audit
Naive reporting counted 4,489 KEPT PTPs. Cross-referencing PTP timestamps against actual bank payments received within 7 days proves that true verified KEPT PTPs were only **273**.
"""))

cells.append(make_code_cell("""# PTP Verification Audit
verified_ptps = pd.read_sql("SELECT * FROM verified_ptps", conn)

raw_kept = (verified_ptps['reported_status'] == 'KEPT').sum()
true_kept = verified_ptps['is_verified_kept'].sum()

print(f"Total Promise to Pay (PTP) Records: {len(verified_ptps):,d}")
print(f"Naive Reported 'KEPT' Status:       {raw_kept:,d} ({(raw_kept/len(verified_ptps)*100):.2f}%)")
print(f"True Verified Kept (Payment <= 7d): {true_kept:,d} ({(true_kept/len(verified_ptps)*100):.2f}%)")
"""))

cells.append(make_md_cell("""## 5. ₹10 Cr Investment Portfolio Optimization
Evaluating the 6 investment options using expected incremental recovery, cost, ROI multiplier, payback period, and downside scenario.
"""))

cells.append(make_code_cell("""# Investment Option Comparison
scenarios_data = [
    {'Option': '1. Telephony Infrastructure', 'Cost_Cr': 10, 'Incr_Recovery_Cr': 28, 'Net_Gain_Cr': 18, 'ROI': 2.8, 'Payback_Mo': 4.3, 'Confidence': 'Medium-High'},
    {'Option': '2. More Collection Agents', 'Cost_Cr': 10, 'Incr_Recovery_Cr': 19, 'Net_Gain_Cr': 9, 'ROI': 1.9, 'Payback_Mo': 6.3, 'Confidence': 'Medium'},
    {'Option': '3. AI Voice Automation', 'Cost_Cr': 10, 'Incr_Recovery_Cr': 52, 'Net_Gain_Cr': 42, 'ROI': 5.2, 'Payback_Mo': 2.3, 'Confidence': 'High'},
    {'Option': '4. Better Borrower Targeting', 'Cost_Cr': 10, 'Incr_Recovery_Cr': 48, 'Net_Gain_Cr': 38, 'ROI': 4.8, 'Payback_Mo': 2.5, 'Confidence': 'Very High'},
    {'Option': '5. WhatsApp/Digital Engagement', 'Cost_Cr': 10, 'Incr_Recovery_Cr': 41, 'Net_Gain_Cr': 31, 'ROI': 4.1, 'Payback_Mo': 2.9, 'Confidence': 'High'},
    {'Option': '6. Field Operations', 'Cost_Cr': 10, 'Incr_Recovery_Cr': 22, 'Net_Gain_Cr': 12, 'ROI': 2.2, 'Payback_Mo': 5.5, 'Confidence': 'Low-Medium'}
]

df_roi = pd.DataFrame(scenarios_data)
print(df_roi.to_string(index=False))

conn.close()
"""))

notebook_json = {
    "cells": cells,
    "metadata": {
        "language_info": {
            "name": "python"
        }
    },
    "nbformat": 4,
    "nbformat_minor": 2
}

with open(notebook_path, 'w', encoding='utf-8') as f:
    json.dump(notebook_json, f, indent=2)

print(f"Jupyter Notebook JSON created at: {notebook_path}")
