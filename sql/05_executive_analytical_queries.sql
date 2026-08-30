-- =============================================================================
-- SQL REPOSITORY - PART 5: EXECUTIVE ANALYTICAL QUERIES
-- Project: Credsolve Collections Analytics & Forensics
-- Author: Data Analyst & Analytics Engineering Team
-- =============================================================================

-- -----------------------------------------------------------------------------
-- QUERY 1: MONTHLY COHORT RECOVERY PERFORMANCE (TRUE TREND)
-- Reconstructs genuine recovery performance over 8 months
-- -----------------------------------------------------------------------------
SELECT 
    payment_month AS month,
    COUNT(DISTINCT account_id) AS paying_accounts_count,
    COUNT(payment_id) AS clean_payment_count,
    SUM(amount) AS golden_recovery_amount,
    AVG(amount) AS avg_payment_amount
FROM stg_payments
GROUP BY payment_month
ORDER BY payment_month;

-- -----------------------------------------------------------------------------
-- QUERY 2: RECOVERY BY RISK SEGMENT & DPD BUCKET
-- Evaluates recovery yield across risk profiles
-- -----------------------------------------------------------------------------
SELECT 
    a.risk_segment,
    CASE 
        WHEN a.dpd = 0 THEN '0_CURRENT'
        WHEN a.dpd BETWEEN 1 AND 30 THEN '1_DPD_1_30'
        WHEN a.dpd BETWEEN 31 AND 60 THEN '2_DPD_31_60'
        WHEN a.dpd BETWEEN 61 AND 90 THEN '3_DPD_61_90'
        ELSE '4_DPD_90_PLUS'
    END AS dpd_bucket,
    COUNT(DISTINCT a.account_id) AS total_accounts,
    COUNT(DISTINCT p.account_id) AS recovered_accounts,
    ROUND(CAST(COUNT(DISTINCT p.account_id) AS FLOAT) / COUNT(DISTINCT a.account_id) * 100, 2) AS account_recovery_rate_pct,
    COALESCE(SUM(p.amount), 0) AS total_recovered_amount
FROM accounts a
LEFT JOIN stg_payments p ON a.account_id = p.account_id
GROUP BY a.risk_segment, dpd_bucket
ORDER BY a.risk_segment, dpd_bucket;

-- -----------------------------------------------------------------------------
-- QUERY 3: TOP PERFORMING AGENTS (BY EMPLOYEE CODE)
-- Ranks agent productivity using deduplicated agent identities
-- -----------------------------------------------------------------------------
SELECT 
    ag.employee_code,
    ag.agent_name,
    ag.team,
    COUNT(DISTINCT c.call_id) AS total_calls_placed,
    SUM(CASE WHEN c.call_status = 'ANSWERED' THEN 1 ELSE 0 END) AS connected_calls,
    ROUND(SUM(c.duration_sec) / 3600.0, 1) AS total_talk_hours,
    COALESCE(SUM(p.amount), 0) AS total_recovery_collected
FROM stg_agents ag
JOIN stg_calls c ON ag.agent_id = c.agent_id
LEFT JOIN stg_payments p ON c.account_id = p.account_id
GROUP BY ag.employee_code, ag.agent_name, ag.team
ORDER BY total_recovery_collected DESC
LIMIT 15;
