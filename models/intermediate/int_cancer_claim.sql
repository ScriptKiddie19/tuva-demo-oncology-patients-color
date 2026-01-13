{{ config(materialized='view') }}

WITH active_cancer_patients AS (
    SELECT DISTINCT person_id 
    FROM {{ ref('int_cancer_patient') }}
),
all_claims AS (
    SELECT * FROM {{ ref('stg_oncology_claim') }}
),
cancer_patient_claims AS (
    SELECT 
        c.claim_id,
        c.person_id,
        c.claim_date,
        c.claim_end_date,
        c.care_setting AS care_setting_raw,
        c.total_paid,
        c.claim_type,
        c.hcpcs_code,
        c.ndc_code,
        c.drug_name,
        CASE 
            WHEN UPPER(c.care_setting) LIKE '%INPATIENT%' OR UPPER(c.care_setting) = 'IP'
                THEN 'Inpatient'
            WHEN UPPER(c.care_setting) LIKE '%EMERGENCY%' OR UPPER(c.care_setting) LIKE '%ER%'
                THEN 'Emergency Room'
            WHEN UPPER(c.care_setting) LIKE '%OUTPATIENT%' OR UPPER(c.care_setting) = 'OP'
                THEN 'Outpatient'
            WHEN UPPER(c.care_setting) LIKE '%PHARMACY%' OR c.claim_type = 'Pharmacy'
                THEN 'Pharmacy'
            WHEN UPPER(c.care_setting) LIKE '%HOME%'
                THEN 'Home Health'
            WHEN UPPER(c.care_setting) LIKE '%SKILLED%' OR UPPER(c.care_setting) LIKE '%NURSING%'
                THEN 'Skilled Nursing'
            WHEN UPPER(c.care_setting) LIKE '%TELEHEALTH%' OR UPPER(c.care_setting) LIKE '%VIRTUAL%'
                THEN 'Telehealth'
            ELSE 'Other'
        END AS care_setting_standard   
    FROM all_claims c
    INNER JOIN active_cancer_patients acp
        ON c.person_id = acp.person_id
)
SELECT 
    claim_id,
    person_id,
    claim_date,
    claim_end_date,
    care_setting_raw,
    care_setting_standard,
    total_paid,
    claim_type,
    hcpcs_code,
    ndc_code,
    drug_name
FROM cancer_patient_claims