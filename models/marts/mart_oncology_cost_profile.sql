{{ config(materialized='table') }}

WITH cancer_claims AS (
    SELECT * FROM {{ ref('int_cancer_claim') }}
),

patients AS (
    SELECT * FROM {{ ref('int_cancer_patient') }}
),
claims_with_cancer_type AS (
    SELECT 
        cc.claim_id,
        cc.person_id,
        cc.care_setting_standard,
        cc.claim_type,
        cc.total_paid,
        p.cancer_type
    FROM cancer_claims cc
    LEFT JOIN patients p
        ON cc.person_id = p.person_id
),
overall_cost_summary AS (
    SELECT 
        'Overall' AS analysis_level,
        NULL AS cancer_type,
        care_setting_standard AS care_setting,
        COUNT(DISTINCT person_id) AS patient_count,
        COUNT(DISTINCT claim_id) AS claim_count,
        SUM(total_paid) AS total_paid,
        AVG(total_paid) AS avg_paid_per_claim,
        MIN(total_paid) AS min_paid,
        MAX(total_paid) AS max_paid,
        ROUND(
            SUM(total_paid) * 100.0 / SUM(SUM(total_paid)) OVER (),
            2
        ) AS pct_of_total_cost
        
    FROM claims_with_cancer_type
    GROUP BY care_setting_standard
),
cancer_type_cost_summary AS (
    SELECT 
        'By Cancer Type' AS analysis_level,
        cancer_type,
        care_setting_standard AS care_setting,
        COUNT(DISTINCT person_id) AS patient_count,
        COUNT(DISTINCT claim_id) AS claim_count,
        SUM(total_paid) AS total_paid,
        AVG(total_paid) AS avg_paid_per_claim,
        MIN(total_paid) AS min_paid,
        MAX(total_paid) AS max_paid,
        ROUND(
            SUM(total_paid) * 100.0 / SUM(SUM(total_paid)) OVER (PARTITION BY cancer_type),
            2
        ) AS pct_of_total_cost
        
    FROM claims_with_cancer_type
    WHERE cancer_type IS NOT NULL
    GROUP BY cancer_type, care_setting_standard
)
SELECT 
    analysis_level,
    cancer_type,
    care_setting,
    patient_count,
    claim_count,
    ROUND(total_paid, 2) AS total_paid,
    ROUND(avg_paid_per_claim, 2) AS avg_paid_per_claim,
    ROUND(min_paid, 2) AS min_paid,
    ROUND(max_paid, 2) AS max_paid,
    pct_of_total_cost
FROM overall_cost_summary

UNION ALL

SELECT 
    analysis_level,
    cancer_type,
    care_setting,
    patient_count,
    claim_count,
    ROUND(total_paid, 2) AS total_paid,
    ROUND(avg_paid_per_claim, 2) AS avg_paid_per_claim,
    ROUND(min_paid, 2) AS min_paid,
    ROUND(max_paid, 2) AS max_paid,
    pct_of_total_cost
FROM cancer_type_cost_summary
ORDER BY analysis_level, cancer_type, total_paid DESC