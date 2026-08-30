# Production Analytics System Architecture & Design
**Project:** Credsolve Collections Analytics  
**Author:** Analytics Engineering & Data Architecture Team  
**Target Architecture:** Modern Data Stack (Lakehouse -> dbt -> DuckDB / Snowflake -> Dashboard API)

---

## 1. System Architecture Overview

The production analytics pipeline is designed with a **Medallion (Raw -> Staging -> Clean -> Golden -> Feature -> Metrics)** data architecture.

```mermaid
flowchart TD
    subgraph Source_Systems["1. Multi-System Raw Data Ingestion"]
        S1["Telephony Gateways (Exotel, Airtel, ViciDial)"]
        S2["Core Banking & Payment Gateway Webhooks"]
        S3["Agent CRM & Mobile Apps"]
        S4["WhatsApp & SMS Engagement Logs"]
    end

    subgraph Landing_Layer["2. Raw Ingestion Layer (S3 / GCS)"]
        L1["Raw JSON / CSV Ingestion Bucket"]
        L2["Data Contract & Schema Validator"]
    end

    subgraph Medallion_Pipeline["3. Transformation Pipeline (dbt / DuckDB / Spark)"]
        M1["Staging Layer (Stg_*) <br/> Timestamp & TZ Normalization to IST"]
        M2["Clean Layer (Clean_*) <br/> Deduplication & Entity Resolution"]
        M3["Golden Layer (Golden_*) <br/> Payment Verification & Canonical Mapping"]
        M4["Feature & Metrics Layer <br/> Daily Cohorts, RPC, verified PTP"]
    end

    subgraph Serving_Layer["4. Analytical Serving & Monitoring"]
        D1["SQLite / DuckDB Golden Analytical Store"]
        D2["Executive Real-Time Dashboard"]
        D3["Great Expectations DQ & Anomaly Monitoring"]
    end

    Source_Systems --> Landing_Layer
    Landing_Layer --> Medallion_Pipeline
    Medallion_Pipeline --> Serving_Layer
```

---

## 2. Pipeline Layers & Data Contracts

### Layer 1: Staging Layer (`stg_*`)
- **Purpose:** Parse raw JSON/CSV, cast datatypes, and convert all event timestamps to `Asia/Kolkata` (IST).
- **Data Contract:** 
  - `event_at_ist` MUST be non-null timestamp in IST.
  - `timezone` MUST be mapped to canonical TZ string.

### Layer 2: Clean Layer (`clean_*`)
- **Purpose:** Execute entity resolution and deduplication.
- **Rules:**
  - **Agents:** Group by `employee_code`, resolve multiple `agent_id` aliases.
  - **Payments:** Deduplicate by `payment_id` and `payment_reference`, filter `payment_status = 'SUCCESS'`.
  - **Accounts:** Deduplicate by `account_id`. Primary key enforced.

### Layer 3: Golden Layer (`golden_*`)
- **Purpose:** Business logic, verified payment attribution, and metric calculation.
- **Rules:**
  - **Verified PTP:** Require payment event within `[0, 7]` days of PTP logging.
  - **Channel Attribution:** Last-touch attribution within 7-day window.

---

## 3. Data Contracts & Primary Key Specifications

| Table | Primary Key | Foreign Keys | Partition Key | SLA / Refresh |
| :--- | :--- | :--- | :--- | :--- |
| `golden_payments` | `payment_id` | `account_id`, `borrower_id` | `payment_month` | Hourly (Streaming) |
| `golden_calls` | `call_id` | `account_id`, `agent_id`, `campaign_id` | `call_date_ist` | Real-time |
| `golden_accounts` | `account_id` | `borrower_id` | `cohort_month` | Daily Batch |
| `golden_agents` | `employee_code` | `vendor_id` | `team` | Daily Batch |
| `verified_ptps` | `ptp_id` | `account_id`, `agent_id` | `promised_date` | Daily Batch |

---

## 4. Incremental Processing, Late-Arriving Data & Backfills

1. **Watermark Windowing:** Pipeline runs incremental batch models using a **3-day rolling lookback window** (`event_at >= CURRENT_DATE - INTERVAL 3 DAYS`) to handle late-arriving payment webhooks.
2. **Idempotent Merges:** All SQL transformations use `MERGE INTO` (SCD Type 1 for accounts/agents, Append-Only Deduplicated for payments/calls) based on primary keys to prevent duplicate insertion upon backfills.
3. **Historical Backfill Pipeline:** Backfill jobs reprocess monthly partitions using isolated staging schemas to maintain analytical stability.

---

## 5. Data Quality Checks & Anomaly Detection

Automated tests enforced via `dbt test` or `Great Expectations`:
- **Uniqueness Test:** `ASSERT_UNIQUE(payment_id)`, `ASSERT_UNIQUE(employee_code)`.
- **Referential Integrity:** `ASSERT_FK(clean_payments.account_id -> clean_accounts.account_id)`.
- **Value Bounds Check:** `ASSERT_BETWEEN(call_hour_ist, 0, 23)`, `ASSERT_GREATER_THAN(amount, 0)`.
- **Anomaly Detection:** Alert sent to Slack/PagerDuty if daily payment overstatement exceeds >5% or off-hour calls spike >10%.
