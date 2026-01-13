{{ config(materialized='view') }}

WITH medical AS (
    SELECT 
        claim_id,
        person_id,
        claim_line_start_date AS claim_date,
        claim_line_end_date AS claim_end_date,
        encounter_type AS care_setting,
        paid_amount AS total_paid,
        'Medical' AS claim_type,
        hcpcs_code,
        NULL::VARCHAR AS ndc_code,
        NULL::VARCHAR AS drug_name
    FROM {{ ref('stg_oncology_medical_claim') }}
    WHERE claim_line_start_date IS NOT NULL
      AND paid_amount >= 0
),
pharmacy AS (
    SELECT 
        claim_id,
        person_id,
        dispensing_date AS claim_date,
        CASE 
            WHEN days_supply IS NOT NULL AND days_supply > 0
            THEN dispensing_date + CAST(days_supply AS INTEGER)
            ELSE dispensing_date 
        END AS claim_end_date,
        'Retail Pharmacy' AS care_setting,
        paid_amount AS total_paid,
        'Pharmacy' AS claim_type,
        NULL::VARCHAR AS hcpcs_code,
        ndc_code::VARCHAR AS ndc_code,
        ndc_description::VARCHAR AS drug_name
    FROM {{ ref('stg_oncology_pharmacy_claim') }}
    WHERE dispensing_date IS NOT NULL
      AND paid_amount >= 0
)

SELECT 
claim_id,
person_id,
claim_date,
claim_end_date,
care_setting,
total_paid,
claim_type,
hcpcs_code,
ndc_code,
drug_name
FROM medical

UNION ALL

SELECT 
claim_id,
person_id,
claim_date,
claim_end_date,
care_setting,
total_paid,
claim_type,
hcpcs_code,
ndc_code,
drug_name
FROM pharmacy