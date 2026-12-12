
-- =========================================================
-- PROJECT: Insurance Portfolio Intelligence & Quantitative
--          Risk Analytics
-- FILE: 02_Insurance_Portfolio_Analytics.sql
-- PURPOSE: Portfolio performance and quantitative risk analysis
-- =========================================================


-- 1. OVERALL PORTFOLIO SUMMARY

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT customer_id) AS unique_customers,
    COUNT(DISTINCT policy_number) AS unique_policy_numbers,
    ROUND(SUM(premium_amount), 2) AS total_recorded_premium,
    ROUND(SUM(coverage_amount), 2) AS total_coverage,
    ROUND(SUM(claim_amount), 2) AS total_recorded_claims,
    ROUND(AVG(premium_amount), 2) AS average_premium,
    ROUND(AVG(claim_amount), 2) AS average_recorded_claim
FROM insurance_claims;


-- 2. POLICY TYPE PERFORMANCE

SELECT
    policy_type,
    COUNT(*) AS total_records,
    ROUND(SUM(premium_amount), 2) AS total_premium,
    ROUND(AVG(premium_amount), 2) AS average_premium,
    ROUND(SUM(claim_amount), 2) AS total_recorded_claims,
    ROUND(AVG(claim_amount), 2) AS average_recorded_claim
FROM insurance_claims
GROUP BY policy_type
ORDER BY total_premium DESC;


-- 3. CLAIM STATUS DISTRIBUTION

SELECT
    claim_status,
    COUNT(*) AS total_claims,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage_of_records,
    ROUND(SUM(claim_amount), 2) AS total_claim_amount
FROM insurance_claims
GROUP BY claim_status
ORDER BY total_claims DESC;


-- 4. CLAIM CLASSIFICATION USING CASE WHEN

SELECT
    claim_number,
    policy_type,
    claim_amount,
    claim_status,
    CASE
        WHEN claim_status = 'Settled' THEN 'Resolved'
        WHEN claim_status = 'Pending' THEN 'Under Review'
        WHEN claim_status = 'Rejected' THEN 'Rejected'
        ELSE 'Unknown'
    END AS claim_category
FROM insurance_claims
LIMIT 20;


-- 5. RECORDED CLAIMS-TO-PREMIUM RATIO BY POLICY TYPE

SELECT
    policy_type,
    ROUND(SUM(premium_amount), 2) AS total_premium,
    ROUND(SUM(claim_amount), 2) AS total_recorded_claims,
    ROUND(
        SUM(claim_amount) * 100.0 /
        NULLIF(SUM(premium_amount), 0),
        2
    ) AS recorded_claims_ratio_pct
FROM insurance_claims
GROUP BY policy_type
ORDER BY recorded_claims_ratio_pct DESC;


-- 6. CLAIM SEVERITY ANALYSIS
-- Only positive claim amounts are included.

SELECT
    policy_type,
    COUNT(*) AS positive_claim_records,
    ROUND(SUM(claim_amount), 2) AS total_positive_claim_amount,
    ROUND(AVG(claim_amount), 2) AS average_claim_severity,
    ROUND(MAX(claim_amount), 2) AS maximum_claim,
    ROUND(MIN(claim_amount), 2) AS minimum_claim
FROM insurance_claims
WHERE claim_amount > 0
GROUP BY policy_type
ORDER BY average_claim_severity DESC;


-- 7. CTE: POLICY TYPES WITH ABOVE-AVERAGE CLAIM SEVERITY

WITH policy_risk AS (
    SELECT
        policy_type,
        AVG(claim_amount) AS average_severity
    FROM insurance_claims
    WHERE claim_amount > 0
    GROUP BY policy_type
),
portfolio_average AS (
    SELECT AVG(claim_amount) AS overall_average
    FROM insurance_claims
    WHERE claim_amount > 0
)
SELECT
    p.policy_type,
    ROUND(p.average_severity, 2) AS average_severity,
    ROUND(a.overall_average, 2) AS portfolio_average
FROM policy_risk p
CROSS JOIN portfolio_average a
WHERE p.average_severity > a.overall_average
ORDER BY p.average_severity DESC;


-- 8. WINDOW FUNCTION: RANK POLICY TYPES BY CLAIM AMOUNT

SELECT
    policy_type,
    ROUND(SUM(claim_amount), 2) AS total_claims,
    RANK() OVER (
        ORDER BY SUM(claim_amount) DESC
    ) AS claims_rank
FROM insurance_claims
GROUP BY policy_type;


-- 9. WINDOW FUNCTION: COMPARE POLICY TYPES
-- LAG retrieves the previous row in the sorted result.

WITH policy_summary AS (
    SELECT
        policy_type,
        SUM(claim_amount) AS total_claims
    FROM insurance_claims
    GROUP BY policy_type
),
ranked_summary AS (
    SELECT
        policy_type,
        total_claims,
        LAG(total_claims) OVER (
            ORDER BY total_claims DESC
        ) AS previous_ranked_claims
    FROM policy_summary
)
SELECT
    policy_type,
    ROUND(total_claims, 2) AS total_claims,
    ROUND(previous_ranked_claims, 2) AS previous_ranked_claims
FROM ranked_summary;


-- 10. MONTHLY CLAIM TRENDS

SELECT
    DATE_TRUNC('month', claim_date)::DATE AS claim_month,
    COUNT(*) AS claim_records,
    ROUND(SUM(claim_amount), 2) AS total_claim_amount,
    ROUND(AVG(claim_amount), 2) AS average_claim_amount
FROM insurance_claims
WHERE claim_date IS NOT NULL
GROUP BY DATE_TRUNC('month', claim_date)
ORDER BY claim_month;


-- 11. IDENTIFY ABOVE-AVERAGE CLAIMS

SELECT
    claim_number,
    policy_number,
    policy_type,
    claim_amount,
    claim_status
FROM insurance_claims
WHERE claim_amount > (
    SELECT AVG(claim_amount)
    FROM insurance_claims
    WHERE claim_amount > 0
)
ORDER BY claim_amount DESC;
