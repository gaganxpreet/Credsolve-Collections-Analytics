-- =============================================================================
-- SQL REPOSITORY - PART 1: DATA CLEANING & STAGING
-- Project: Credsolve Collections Analytics & Forensics
-- Author: Data Analyst & Analytics Engineering Team
-- Engine: SQLite / ANSI SQL (Compatible with DuckDB / Postgres / Snowflake)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. STAGING & TIMEZONE NORMALIZATION FOR CALLS
-- Convert mixed timezones (UTC, Asia/Dubai, Asia/Kolkata) to IST (Asia/Kolkata)
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS stg_calls;
CREATE TABLE stg_calls AS
SELECT 
    call_id,
    account_id,
    borrower_id,
    event_at AS raw_event_at,
    timezone AS raw_timezone,
    agent_id,
    campaign_id,
    direction,
    vendor_id,
    call_status,
    duration_sec,
    -- Convert to IST (Asia/Kolkata)
    CASE 
        WHEN timezone = 'UTC' THEN datetime(event_at, '+5 hours', '+30 minutes')
        WHEN timezone = 'Asia/Dubai' THEN datetime(event_at, '+1 hours', '+30 minutes')
        ELSE datetime(event_at)
    END AS event_at_ist,
    CAST(strftime('%H', CASE 
        WHEN timezone = 'UTC' THEN datetime(event_at, '+5 hours', '+30 minutes')
        WHEN timezone = 'Asia/Dubai' THEN datetime(event_at, '+1 hours', '+30 minutes')
        ELSE datetime(event_at)
    END) AS INTEGER) AS call_hour_ist,
    CASE 
        WHEN CAST(strftime('%H', CASE 
            WHEN timezone = 'UTC' THEN datetime(event_at, '+5 hours', '+30 minutes')
            WHEN timezone = 'Asia/Dubai' THEN datetime(event_at, '+1 hours', '+30 minutes')
            ELSE datetime(event_at)
        END) AS INTEGER) < 8 OR CAST(strftime('%H', CASE 
            WHEN timezone = 'UTC' THEN datetime(event_at, '+5 hours', '+30 minutes')
            WHEN timezone = 'Asia/Dubai' THEN datetime(event_at, '+1 hours', '+30 minutes')
            ELSE datetime(event_at)
        END) AS INTEGER) > 20 THEN 1 ELSE 0 
    END AS is_off_hour
FROM calls;

-- -----------------------------------------------------------------------------
-- 2. DEDUPLICATION & ENTITY RESOLUTION FOR AGENTS
-- Resolve multiple agent_ids mapping to same employee_code by taking latest updated record
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS stg_agents;
CREATE TABLE stg_agents AS
WITH ranked_agents AS (
    SELECT 
        agent_id,
        employee_code,
        agent_name,
        vendor_id,
        team,
        status,
        joined_at,
        updated_at,
        ROW_NUMBER() OVER (PARTITION BY employee_code ORDER BY updated_at DESC, joined_at DESC) AS rn
    FROM agents
)
SELECT 
    agent_id,
    employee_code,
    agent_name,
    vendor_id,
    team,
    status,
    joined_at,
    updated_at
FROM ranked_agents
WHERE rn = 1;

-- -----------------------------------------------------------------------------
-- 3. PAYMENTS DEDUPLICATION & STATUS FILTERING
-- Reject non-SUCCESS, duplicate payment_id, and duplicate payment_reference
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS stg_payments;
CREATE TABLE stg_payments AS
WITH deduplicated_refs AS (
    SELECT 
        payment_id,
        account_id,
        borrower_id,
        event_at,
        payment_reference,
        amount,
        payment_status,
        payment_method,
        provider_id,
        ROW_NUMBER() OVER (
            PARTITION BY COALESCE(payment_reference, payment_id) 
            ORDER BY event_at ASC, payment_id ASC
        ) AS ref_rn
    FROM payments
    WHERE payment_status = 'SUCCESS'
)
SELECT 
    payment_id,
    account_id,
    borrower_id,
    event_at,
    payment_reference,
    amount,
    payment_status,
    payment_method,
    provider_id,
    strftime('%Y-%m', event_at) AS payment_month
FROM deduplicated_refs
WHERE ref_rn = 1;

-- -----------------------------------------------------------------------------
-- 4. VERIFIED PROMISES TO PAY (PTP)
-- Verify PTP against actual payment receipt within 7 days
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS stg_ptps;
CREATE TABLE stg_ptps AS
SELECT 
    p.ptp_id,
    p.account_id,
    p.borrower_id,
    p.event_at AS ptp_event_at,
    p.agent_id,
    p.promised_amount,
    p.promised_date,
    p.status AS reported_status,
    p.source,
    CASE 
        WHEN pay.payment_id IS NOT NULL THEN 1 
        ELSE 0 
    END AS is_verified_kept,
    CASE 
        WHEN pay.payment_id IS NOT NULL THEN 'KEPT_VERIFIED'
        ELSE 'UNKEPT_OR_FALSE'
    END AS clean_ptp_status
FROM promises_to_pay p
LEFT JOIN stg_payments pay 
    ON p.account_id = pay.account_id 
   AND datetime(pay.event_at) >= datetime(p.event_at)
   AND datetime(pay.event_at) <= datetime(p.event_at, '+7 days');
