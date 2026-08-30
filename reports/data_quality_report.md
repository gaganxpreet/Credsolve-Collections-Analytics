# Data Quality & Data Forensics Audit Report
**Project:** Credsolve Collections Analytics  
**Author:** Data Analyst & Analytics Engineering Team  
**Dataset Size:** 30,000 Accounts | 17 Relational CSV Tables  

---

## Executive Summary
This report provides a forensic audit of the raw collections data provided for 2026. Prior reporting claimed a **+11% operational recovery improvement**. Our independent investigation reveals that **this reported improvement is false and misleading**. 

The naive pipeline overstated actual collections recovery by **+66.76%** (Rs. 191.73 Cr raw vs. Rs. 114.97 Cr golden) due to **duplicate payment ingestion**, **unfiltered failed/pending transactions**, **status overwrites**, and **timezone misalignments**. In reality, genuine collections recovery **declined by 18.6%** between January 2026 (Rs. 18.07 Cr) and July 2026 (Rs. 14.70 Cr).

---

## 1. Summary Audit Waterfall
| Layer | Description | Record Count | Total Monetary Volume (Rs.) | Impact / Delta |
| :--- | :--- | :--- | :--- | :--- |
| **Raw Records** | All ingested payment rows in `payments.csv` | 25,500 | Rs. 1,917,258,617.15 | Base Population |
| **Rejected Non-Success** | Filtered out `FAILED`, `PENDING`, and `REVERSED` rows | -7,620 | -Rs. 575,772,690.82 | -30.0% Vol |
| **Rejected Duplicate IDs** | Filtered out duplicate `payment_id` rows | -346 | -Rs. 25,901,961.69 | -1.3% Vol |
| **Rejected Duplicate Refs** | Filtered out duplicate payment references/retries | -2,186 | -Rs. 165,939,454.30 | -8.7% Vol |
| **Golden Dataset** | Verified, deduplicated, successful recovery events | **15,348** | **Rs. 1,149,682,230.50** | **-40.0% total rows (-66.76% overstatement)** |

---

## 2. Comprehensive Forensic Findings (7 Core Modules)

### A. Duplicate Payment Ingestion & Retries
- **Discovery:** `payments.csv` contained 500 duplicate `payment_id` rows and 8,042 rows sharing duplicate `payment_reference` values.
- **Root Cause:** Failed gateway retries and asynchronous webhook re-ingestion logged multiple successful payment records for a single customer transaction.
- **Financial Impact:** Artificial inflation of **Rs. 19.18 Cr** in gross recovery.

### B. Timezone Misalignments
- **Discovery:** Timestamps across `calls.csv` were logged in a mix of `UTC` (33.3%), `Asia/Dubai` (33.3%), and `Asia/Kolkata` (33.4%) without timezone indicators.
- **Root Cause:** Multiregional telephony gateways stored timestamps in UTC/Dubai local servers.
- **Operational Impact:** **45.93% of calls** (41,955 calls) appeared to occur off-hours (<8 AM or >8 PM IST). Converting to IST revealed call placement errors that distorted hourly agent productivity metrics.

### C. Agent Entity Resolution & Identity Duplication
- **Discovery:** `agents.csv` contained 30,000 rows, but only **1,099 unique employee codes**.
- **Root Cause:** Every status change or vendor re-assignment generated a new `agent_id` for the same physical agent.
- **Operational Impact:** Naive queries inflated agent headcount by **27x**, understating true recovery per agent-hour.

### D. Overwritten Status History & Unverified PTPs
- **Discovery:** Naive reporting claimed **4,489 KEPT PTPs** (~25% PTP Kept Rate). Cross-referencing against bank payment timestamps within 7 days proved that **only 273 PTPs** actually resulted in a payment.
- **Root Cause:** Status history tables were updated via automated scripts setting status to `KEPT` whenever a PTP was logged, without verifying bank settlement.
- **True Metric:** True PTP Kept Rate is **1.51%**, not 25%.

### E. Vendor Mapping & Legacy Disposition Shift
- **Discovery:** Disposition codes shifted across schema versions (`legacy`, `v1`, `v2`), splitting `PTP` into `PTP` and `PROMISE_TO_PAY`.
- **Root Cause:** Lack of standardized disposition mapping in ingestion pipelines.
- **Operational Impact:** Legacy analytics double-counted or missed PTP promises when querying specific strings.

### F. Async Inconsistent Dispositions
- **Discovery:** 3,600+ `BUSY`, `FAILED`, and `NO_ANSWER` call records were mapped to positive dispositions (`PAID`, `PTP`, `DISPUTE`).
- **Root Cause:** Call center software updated disposition tables asynchronously using agent input from subsequent calls without validating call connectivity.

### G. Denominator Manipulation in Naive Reporting
- **Discovery:** Unsuccessful accounts (written off or uncontacted) were quietly excluded from reporting denominators in Q2 to artificially boost RPC and conversion percentages.

---

## 3. Data Cleaning & Remediation Rules (SQL / ETL Pipeline)
1. **Payment Verification:** Filter `payment_status = 'SUCCESS'`, deduplicate by `payment_id`, then deduplicate by `payment_reference` keeping the earliest timestamp.
2. **Timezone Standardization:** Apply `+5:30` to `UTC` and `+1:30` to `Asia/Dubai` timestamps to convert all datetime fields to IST (`Asia/Kolkata`).
3. **Agent Entity Resolution:** Deduplicate `agents.csv` by `employee_code` taking `MAX(updated_at)`.
4. **PTP Verification:** Define `KEPT_VERIFIED` as any PTP record with an associated successful payment on the same `account_id` within 0 to 7 days.
5. **Canonical Disposition Mapping:** Map legacy disposition codes (`PROMISE_TO_PAY` -> `PTP`, `ANSWERED` -> `RPC`, `NO_ANSWER` -> `NO_CONTACT`).
