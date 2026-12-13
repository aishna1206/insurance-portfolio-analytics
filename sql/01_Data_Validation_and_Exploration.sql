
-- =========================================================
-- PROJECT: Insurance Portfolio Intelligence & Quantitative
--          Risk Analytics
-- FILE: 01_Data_Validation_and_Exploration.sql
-- PURPOSE: Validate imported data and explore the portfolio
-- =========================================================


-- 1. CHECK TOTAL NUMBER OF RECORDS

SELECT COUNT(*) AS total_records
FROM insurance_claims;


-- 2. PREVIEW THE DATA

SELECT *
FROM insurance_claims
LIMIT 10;


-- 3. CHECK MISSING VALUES

SELECT
    COUNT(*) FILTER (
        WHERE claim_date IS NULL
    ) AS missing_claim_dates,

    COUNT(*) FILTER (
        WHERE claim_amount IS NULL
    ) AS missing_claim_amounts,

    COUNT(*) FILTER (
        WHERE premium_amount IS NULL
    ) AS missing_premiums,

    COUNT(*) FILTER (
        WHERE customer_id IS NULL
    ) AS missing_customer_ids
FROM insurance_claims;


-- 4. CHECK DUPLICATE CLAIM NUMBERS

SELECT
    claim_number,
    COUNT(*) AS occurrences
FROM insurance_claims
GROUP BY claim_number
HAVING COUNT(*) > 1;


-- 5. CHECK POLICY TYPE DISTRIBUTION

SELECT
    policy_type,
    COUNT(*) AS total_records,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM insurance_claims),
        2
    ) AS percentage
FROM insurance_claims
GROUP BY policy_type
ORDER BY total_records DESC;


-- 6. CLAIM STATUS DISTRIBUTION

SELECT
    claim_status,
    COUNT(*) AS total_records,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM insurance_claims),
        2
    ) AS percentage,
    ROUND(SUM(claim_amount), 2) AS total_claim_amount
FROM insurance_claims
GROUP BY claim_status
ORDER BY total_records DESC;


-- 7. OVERALL NUMERIC SUMMARY

SELECT
    ROUND(AVG(age), 2) AS average_customer_age,
    ROUND(AVG(premium_amount), 2) AS average_premium,
    ROUND(AVG(coverage_amount), 2) AS average_coverage,
    ROUND(AVG(claim_amount), 2) AS average_recorded_claim,
    ROUND(MAX(claim_amount), 2) AS maximum_claim
FROM insurance_claims;


-- 8. CHECK INVALID OR NEGATIVE FINANCIAL VALUES

SELECT
    COUNT(*) FILTER (
        WHERE premium_amount < 0
    ) AS negative_premiums,

    COUNT(*) FILTER (
        WHERE coverage_amount < 0
    ) AS negative_coverage,

    COUNT(*) FILTER (
        WHERE claim_amount < 0
    ) AS negative_claim_amounts
FROM insurance_claims;


-- 9. CHECK INVALID POLICY DATE RANGES

SELECT COUNT(*) AS invalid_policy_dates
FROM insurance_claims
WHERE policy_end_date < policy_start_date;


-- 10. CHECK CLAIM STATUS AND CLAIM AMOUNT PATTERNS

SELECT
    claim_status,
    COUNT(*) AS total_records,
    COUNT(*) FILTER (
        WHERE claim_amount = 0
    ) AS zero_amount_records,
    COUNT(*) FILTER (
        WHERE claim_amount > 0
    ) AS positive_amount_records,
    COUNT(*) FILTER (
        WHERE claim_date IS NULL
    ) AS missing_claim_dates
FROM insurance_claims
GROUP BY claim_status
ORDER BY claim_status;
