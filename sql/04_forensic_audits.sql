-- =============================================================================
-- SQL REPOSITORY - PART 4: FORENSIC AUDIT QUERIES
-- Project: Credsolve Collections Analytics & Forensics
-- Author: Data Analyst & Analytics Engineering Team
-- =============================================================================

-- -----------------------------------------------------------------------------
-- AUDIT 1: DUPLICATE & FAILED PAYMENT INFLATION DETECTOR
-- Detects retries, duplicate payment references, and non-success statuses
-- -----------------------------------------------------------------------------
SELECT 
    payment_status,
    COUNT(*) AS record_count,
    SUM(amount) AS total_amount,
    COUNT(DISTINCT payment_id) AS unique_payment_ids,
    COUNT(DISTINCT payment_reference) AS unique_payment_references
FROM payments
GROUP BY payment_status;

-- -----------------------------------------------------------------------------
-- AUDIT 2: TIMEZONE MISALIGNMENT AUDIT
-- Quantifies calls made during off-hours (8 PM to 8 AM local time)
-- -----------------------------------------------------------------------------
SELECT 
    timezone AS raw_timezone,
    COUNT(*) AS total_calls,
    SUM(CASE WHEN CAST(strftime('%H', event_at) AS INT) < 8 OR CAST(strftime('%H', event_at) AS INT) > 20 THEN 1 ELSE 0 END) AS naive_off_hour_calls,
    SUM(CASE 
        WHEN timezone = 'UTC' AND (CAST(strftime('%H', datetime(event_at, '+5 hours', '+30 minutes')) AS INT) < 8 OR CAST(strftime('%H', datetime(event_at, '+5 hours', '+30 minutes')) AS INT) > 20) THEN 1
        WHEN timezone = 'Asia/Dubai' AND (CAST(strftime('%H', datetime(event_at, '+1 hours', '+30 minutes')) AS INT) < 8 OR CAST(strftime('%H', datetime(event_at, '+1 hours', '+30 minutes')) AS INT) > 20) THEN 1
        WHEN timezone = 'Asia/Kolkata' AND (CAST(strftime('%H', event_at) AS INT) < 8 OR CAST(strftime('%H', event_at) AS INT) > 20) THEN 1
        ELSE 0
    END) AS ist_off_hour_calls
FROM calls
GROUP BY timezone;

-- -----------------------------------------------------------------------------
-- AUDIT 3: AGENT IDENTITY DUPLICATION AUDIT
-- Detects multiple agent_id entries per employee_code
-- -----------------------------------------------------------------------------
SELECT 
    employee_code,
    agent_name,
    COUNT(DISTINCT agent_id) AS mapped_agent_ids_count,
    GROUP_CONCAT(agent_id, ', ') AS agent_id_list
FROM agents
GROUP BY employee_code, agent_name
HAVING COUNT(DISTINCT agent_id) > 1
LIMIT 10;

-- -----------------------------------------------------------------------------
-- AUDIT 4: DISPOSITION INCONSISTENCY AUDIT
-- Shows impossible combinations (e.g. FAILED / BUSY calls tagged as PAID / PTP)
-- -----------------------------------------------------------------------------
SELECT 
    c.call_status,
    d.disposition_code,
    COUNT(*) AS occurrence_count
FROM calls c
JOIN call_dispositions d ON c.call_id = d.call_id
WHERE c.call_status IN ('FAILED', 'BUSY', 'NO_ANSWER')
  AND d.disposition_code IN ('PAID', 'PTP', 'PROMISE_TO_PAY')
GROUP BY c.call_status, d.disposition_code;
