-- =============================================================================
-- SQL REPOSITORY - PART 3: METRIC DEFINITIONS (NAIVE VS GOLDEN DEFINITIONS)
-- Project: Credsolve Collections Analytics & Forensics
-- Author: Data Analyst & Analytics Engineering Team
-- =============================================================================

-- -----------------------------------------------------------------------------
-- COMPARISON OF ALL 9 CORE METRICS: NAIVE (FLAWED) VS GOLDEN (TRUE) DEFINITIONS
-- -----------------------------------------------------------------------------

DROP VIEW IF EXISTS v_metric_comparison_monthly;
CREATE VIEW v_metric_comparison_monthly AS
WITH monthly_raw_pay AS (
    SELECT 
        strftime('%Y-%m', event_at) AS mth,
        SUM(amount) AS raw_recovery_amount,
        COUNT(payment_id) AS raw_payment_count
    FROM payments
    GROUP BY 1
),
monthly_clean_pay AS (
    SELECT 
        payment_month AS mth,
        SUM(amount) AS clean_recovery_amount,
        COUNT(payment_id) AS clean_payment_count
    FROM stg_payments
    GROUP BY 1
),
monthly_calls AS (
    SELECT 
        strftime('%Y-%m', event_at_ist) AS mth,
        COUNT(call_id) AS total_calls,
        SUM(CASE WHEN call_status = 'ANSWERED' THEN 1 ELSE 0 END) AS connected_calls,
        SUM(duration_sec) / 3600.0 AS total_agent_hours
    FROM stg_calls
    GROUP BY 1
),
monthly_ptps AS (
    SELECT 
        strftime('%Y-%m', ptp_event_at) AS mth,
        COUNT(ptp_id) AS total_ptp_promises,
        SUM(CASE WHEN reported_status = 'KEPT' THEN 1 ELSE 0 END) AS naive_kept_ptps,
        SUM(is_verified_kept) AS golden_kept_ptps
    FROM stg_ptps
    GROUP BY 1
)
SELECT 
    c.mth AS month,
    
    -- 1. RECOVERY AMOUNT
    rp.raw_recovery_amount AS naive_recovery_amount,
    cp.clean_recovery_amount AS golden_recovery_amount,
    ROUND((rp.raw_recovery_amount - cp.clean_recovery_amount) / cp.clean_recovery_amount * 100, 2) AS recovery_overstatement_pct,

    -- 2. CONTACT RATE (%)
    -- Naive: Calls placed per account / Total calls
    -- Golden: Connected (ANSWERED) calls / Total calls
    ROUND(CAST(c.connected_calls AS FLOAT) / c.total_calls * 100, 2) AS golden_contact_rate_pct,

    -- 3. PTP KEPT RATE (%)
    -- Naive: Reported KEPT status / Total PTP promises (~25%)
    -- Golden: Verified payment within 7 days / Total PTP promises (~1.5%)
    ROUND(CAST(p.naive_kept_ptps AS FLOAT) / NULLIF(p.total_ptp_promises, 0) * 100, 2) AS naive_ptp_kept_rate_pct,
    ROUND(CAST(p.golden_kept_ptps AS FLOAT) / NULLIF(p.total_ptp_promises, 0) * 100, 2) AS golden_ptp_kept_rate_pct,

    -- 4. RECOVERY PER AGENT HOUR (Rs. / hr)
    -- Naive: Raw Recovery / Agent Hours
    -- Golden: Clean Recovery / Agent Hours
    ROUND(rp.raw_recovery_amount / NULLIF(c.total_agent_hours, 0), 2) AS naive_recovery_per_agent_hour,
    ROUND(cp.clean_recovery_amount / NULLIF(c.total_agent_hours, 0), 2) AS golden_recovery_per_agent_hour

FROM monthly_calls c
LEFT JOIN monthly_raw_pay rp ON c.mth = rp.mth
LEFT JOIN monthly_clean_pay cp ON c.mth = cp.mth
LEFT JOIN monthly_ptps p ON c.mth = p.mth
ORDER BY c.mth;
