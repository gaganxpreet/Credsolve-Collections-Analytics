# 🏦 Credsolve Collections Analytics Dashboard

> **Forensic Data Engineering + Executive Decision Intelligence**  
> A production-grade analytics assignment exposing a ₹76.7 Cr data quality crisis and modeling a ₹10 Cr capital allocation strategy.

[![Live Demo](https://img.shields.io/badge/Live%20Demo-Vercel-black?style=for-the-badge&logo=vercel)](https://credsolve-collections-dashboard.vercel.app)
[![Dataset](https://img.shields.io/badge/Dataset-30K%20Records-blue?style=for-the-badge)](./collections_30k_dataset%20(1)/README.md)
[![SQL](https://img.shields.io/badge/SQL-5%20Scripts-orange?style=for-the-badge)](./sql/)

---

## 🎯 Executive Summary

A company claimed **+11% improvement** in collections recovery. This project **disproves that claim** using forensic data engineering:

| Metric | Raw (Naive) | Golden (Verified) |
|---|---|---|
| Total Recovery | ₹191.73 Cr | ₹114.97 Cr |
| Month-on-Month Trend | +11% (claimed) | **-18.6% (real)** |
| PTP Kept Rate | 4,489 status claims | **273 verified payments (1.51%)** |
| Data Overstated By | — | **+66.76% (₹76.7 Cr inflation)** |

---

## 🗂️ Project Structure

```
📁 Credsolve Data analyst project/
│
├── 📊 dashboard/              ← Live Vercel dashboard (HTML/CSS/JS)
│   ├── index.html             ← Main executive dashboard
│   ├── styles.css             ← Dark glassmorphism UI
│   └── app.js                 ← Chart.js charts + ROI simulator
│
├── 📓 notebooks/
│   └── collections_forensics_analysis.ipynb  ← Forensic deep-dive
│
├── 🗃️ golden_dataset/         ← Cleaned analytical outputs
│   ├── clean_accounts.csv     ← Deduplicated accounts
│   ├── clean_agents.csv       ← Agent performance data
│   ├── clean_borrowers.csv    ← Verified borrower profiles
│   ├── clean_calls.csv        ← Deduplicated call logs
│   ├── clean_payments.csv     ← SUCCESS-only, deduped payments
│   ├── verified_ptps.csv      ← Cross-verified PTP records
│   └── collections_golden.db ← SQLite analytical database
│
├── 🔍 sql/
│   ├── 01_data_cleaning_staging.sql    ← Cleaning & dedup logic
│   ├── 02_golden_tables.sql            ← Golden table creation
│   ├── 03_metric_definitions.sql       ← KPI calculations
│   ├── 04_forensic_audits.sql          ← Anomaly detection queries
│   └── 05_executive_analytical_queries.sql ← CEO-level insights
│
├── 📁 src/
│   ├── build_golden_dataset.py         ← ETL pipeline script
│   └── build_notebook.py               ← Notebook builder
│
├── 📋 reports/
│   ├── executive_memo.md               ← CEO investment recommendation
│   └── data_quality_report.md          ← Forensic audit findings
│
├── 🏛️ architecture/
│   └── production_analytics_design.md  ← System design blueprint
│
├── 📚 assignment_execution_docs/
│   ├── ASSIGNMENT_EXECUTION_AND_FILE_MAPPING.md
│   └── VISUAL_PROJECT_FLOW_AND_ARCH.html
│
├── vercel.json                ← Vercel deployment config
└── .gitignore
```

---

## 🔍 Key Findings

### 1. Data Quality Crisis (Forensic Engineering)
- **7,620 failed payment records** included in raw recovery totals
- **2,532 duplicate payment entries** inflated revenue by ₹19.2 Cr
- **Status overwrites** created phantom "KEPT" PTP records
- Net result: **₹76.7 Cr overstatement** across 7 months

### 2. True Performance Trend
- January 2026 baseline: ₹18.4 Cr/month recovery
- August 2026 actual: ₹15.0 Cr/month recovery
- **Real trajectory: -18.6% decline**, not the claimed +11% growth

### 3. Channel Unit Economics (ROI by Channel)
| Channel | Cost/Recovery | Attributed Volume |
|---|---|---|
| AI Voice | ₹0.19/₹ | ₹41.2 Cr |
| WhatsApp | ₹0.24/₹ | ₹28.7 Cr |
| Field Visit | ₹0.67/₹ | ₹22.1 Cr |
| Human Agent | ₹0.82/₹ | ₹18.4 Cr |
| SMS | ₹0.09/₹ | ₹4.6 Cr |

### 4. ₹10 Cr Investment Recommendation
**Top Pick: AI Voice Automation**
- Projected Recovery Uplift: **+₹52 Cr**
- Return on Investment: **5.2x**
- Payback Period: **2.3 months**

---

## 🏗️ Technical Architecture

```
Raw CSV Logs (30K records)
        │
        ▼
[ETL Pipeline – src/build_golden_dataset.py]
  • Reject non-SUCCESS payments
  • Deduplicate by payment_id
  • Deduplicate by transaction_ref
  • Cross-validate PTP → Payment matches
        │
        ▼
[Golden Dataset – SQLite + Clean CSVs]
  ├── 5 clean entity tables
  ├── 1 verified_ptps mapping
  └── collections_golden.db
        │
        ▼
[SQL Analytics Layer – sql/]
  ├── Metric definitions
  ├── Forensic audit queries
  └── Executive insight queries
        │
        ▼
[Executive Dashboard – dashboard/]
  ├── Real-time mode toggle (Golden ↔ Naive)
  ├── Interactive ROI simulator
  └── Channel economics visualization
```

---

## 🚀 Running Locally

The dashboard is a **static HTML site** — no build step needed.

```bash
# Option 1: Open directly
open dashboard/index.html

# Option 2: Serve locally with Python
python -m http.server 8080 --directory dashboard
# Then visit: http://localhost:8080

# Option 3: Run ETL to regenerate golden dataset
cd src
python build_golden_dataset.py
```

### SQL Analysis (requires SQLite)
```bash
sqlite3 golden_dataset/collections_golden.db < sql/03_metric_definitions.sql
```

---

## 📊 Dashboard Features

- **🔄 Data Mode Toggle** — Switch between Raw Naive and Golden Clean datasets
- **📈 Trend Chart** — Monthly recovery comparison (Chart.js)
- **🎛️ ROI Simulator** — Model ₹10 Cr allocation across 6 strategies
- **🍩 Channel Chart** — Unit economics by collection channel
- **📋 Audit Waterfall** — Pipeline stage record/volume breakdown
- **⚠️ Forensic Alert** — Prominent display of data quality finding

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| Dashboard UI | HTML5, CSS3 (Glassmorphism), Vanilla JS |
| Charts | Chart.js |
| Icons | Lucide Icons |
| Fonts | Google Fonts (Outfit, Plus Jakarta Sans) |
| Data Engineering | Python (pandas, sqlite3) |
| Analytics | SQL (SQLite) |
| Deployment | Vercel (Static) |

---

## 📄 Assignment Docs

Full file-to-requirement mapping: [`assignment_execution_docs/ASSIGNMENT_EXECUTION_AND_FILE_MAPPING.md`](./assignment_execution_docs/ASSIGNMENT_EXECUTION_AND_FILE_MAPPING.md)

Visual project flow: [`assignment_execution_docs/VISUAL_PROJECT_FLOW_AND_ARCH.html`](./assignment_execution_docs/VISUAL_PROJECT_FLOW_AND_ARCH.html)

---

## 👤 Author

**Gaganpreet Singh**  
Data Analyst | Collections Analytics | Forensic Data Engineering

---

*All analysis performed with Seed = 42 for reproducibility. Golden dataset verified via 3-stage deduplication pipeline.*
