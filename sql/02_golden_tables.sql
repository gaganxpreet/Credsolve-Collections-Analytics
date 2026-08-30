-- =============================================================================
-- SQL REPOSITORY - PART 2: GOLDEN TABLES & ANALYTICAL VIEWS
-- Project: Credsolve Collections Analytics & Forensics
-- Author: Data Analyst & Analytics Engineering Team
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. GOLDEN ACCOUNTS VIEW
-- Master portfolio dataset enriched with risk segment, DPD, and active status
-- -----------------------------------------------------------------------------
DROP VIEW IF EXISTS v_golden_accounts;
CREATE VIEW v_golden_accounts AS
SELECT 
    a.account_id,
    a.borrower_id,
    b.name AS borrower_name,
    b.city,
    b.state,
    a.loan_type,
    a.principal_amount,
    a.outstanding_amount,
    a.dpd,
    CASE 
        WHEN a.dpd = 0 THEN '0_CURRENT'
        WHEN a.dpd BETWEEN 1 AND 30 THEN '1_DPD_1_30'
        WHEN a.dpd BETWEEN 31 AND 60 THEN '2_DPD_31_60'
        WHEN a.dpd BETWEEN 61 AND 90 THEN '3_DPD_61_90'
        ELSE '4_DPD_90_PLUS'
    END AS dpd_bucket,
    a.risk_segment,
    a.status AS account_status,
    a.opened_at,
    strftime('%Y-%m', a.opened_at) AS cohort_month
FROM accounts a
LEFT JOIN borrowers b ON a.borrower_id = b.borrower_id;

-- -----------------------------------------------------------------------------
-- 2. GOLDEN RECOVERY PAYMENTS VIEW
-- Deduplicated, status-verified payment transactions
-- -----------------------------------------------------------------------------
DROP VIEW IF EXISTS v_golden_payments;
CREATE VIEW v_golden_payments AS
SELECT 
    p.payment_id,
    p.account_id,
    p.borrower_id,
    p.event_at,
    p.payment_reference,
    p.amount,
    p.payment_method,
    p.provider_id,
    p.payment_month,
    a.loan_type,
    a.risk_segment,
    a.dpd
FROM stg_payments p
LEFT JOIN accounts a ON p.account_id = a.account_id;

-- -----------------------------------------------------------------------------
-- 3. GOLDEN CALLS & DISPOSITIONS VIEW
-- Timezone-corrected call events with mapped canonical disposition codes
-- -----------------------------------------------------------------------------
DROP VIEW IF EXISTS v_golden_calls;
CREATE VIEW v_golden_calls AS
SELECT 
    c.call_id,
    c.account_id,
    c.borrower_id,
    c.event_at_ist,
    c.call_hour_ist,
    c.is_off_hour,
    c.agent_id,
    ag.employee_code,
    ag.agent_name,
    c.campaign_id,
    c.direction,
    c.vendor_id,
    c.call_status,
    c.duration_sec,
    d.disposition_code AS raw_disposition_code,
    d.disposition_version,
    -- Map legacy disposition codes to canonical standards
    CASE 
        WHEN d.disposition_code IN ('PTP', 'PROMISE_TO_PAY') THEN 'PTP'
        WHEN d.disposition_code IN ('ANSWERED', 'RPC') THEN 'RPC'
        WHEN d.disposition_code IN ('NO_CONTACT', 'NO_ANSWER') THEN 'NO_CONTACT'
        WHEN d.disposition_code IS NULL THEN 'NO_DISPOSITION'
        ELSE d.disposition_code
    END AS canonical_disposition
FROM stg_calls c
LEFT JOIN call_dispositions d ON c.call_id = d.call_id
LEFT JOIN stg_agents ag ON c.agent_id = ag.agent_id;
