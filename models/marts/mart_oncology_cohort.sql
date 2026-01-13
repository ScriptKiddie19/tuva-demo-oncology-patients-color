{{ config(materialized='table') }}

WITH active_patients AS (
    SELECT * FROM {{ ref('int_cancer_patient') }}
)
SELECT 
    person_id,
    age,
    age_group,
    sex,
    death_date,
    is_deceased,
    cancer_type,
    spend_bucket,
    first_claim_date,
    last_claim_end_date,
    days_since_last_claim,
    treatment_duration_days,
    total_spend,
    medical_spend,
    pharmacy_spend,
    avg_spend_per_claim,
    total_claims,
    medical_claims,
    pharmacy_claims,
    ROUND(medical_spend * 100.0 / NULLIF(total_spend, 0), 1) AS pct_medical_spend,
    ROUND(pharmacy_spend * 100.0 / NULLIF(total_spend, 0), 1) AS pct_pharmacy_spend
FROM active_patients