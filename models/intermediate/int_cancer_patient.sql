{{ config(materialized='view') }}

WITH conditions AS (
    SELECT * FROM {{ ref('stg_oncology_patient') }}
),
claims AS (
    SELECT * FROM {{ ref('stg_oncology_claim') }}
),
cancer_codes AS (
    SELECT * FROM {{ ref('cancer_icd10_codes') }}
),
conditions_with_cancer_type AS (
    SELECT 
        c.person_id,
        c.normalized_code,
        c.birth_date,
        c.sex,
        c.death_date,
        CASE WHEN c.death_date IS NOT NULL THEN 1
        ELSE 0 END AS is_deceased,
        cc.cancer_type    
    FROM conditions c
    LEFT JOIN cancer_codes cc
        ON c.normalized_code >= cc.code_start 
        AND c.normalized_code <= cc.code_end
),
patient_primary_cancer AS (
    SELECT 
        person_id,
        cancer_type,
        birth_date,
        sex,
        death_date,
        is_deceased,
        COUNT(*) AS diagnosis_count,
        ROW_NUMBER() OVER (
            PARTITION BY person_id 
            ORDER BY COUNT(*) DESC, cancer_type
        ) AS row_num
    FROM conditions_with_cancer_type
    WHERE cancer_type IS NOT NULL
    GROUP BY person_id, cancer_type, birth_date, sex, death_date, is_deceased
),
patient_claim_activity AS (
    SELECT 
        person_id,
        MIN(claim_date) AS first_claim_date,
        MAX(claim_end_date) AS last_claim_end_date,
        COUNT(DISTINCT claim_id) AS total_claims,
        SUM(total_paid) AS total_spend,
        SUM(CASE WHEN claim_type = 'Medical' THEN total_paid ELSE 0 END) AS medical_spend,
        SUM(CASE WHEN claim_type = 'Pharmacy' THEN total_paid ELSE 0 END) AS pharmacy_spend,
        COUNT(DISTINCT CASE WHEN claim_type = 'Medical' THEN claim_id END) AS medical_claims,
        COUNT(DISTINCT CASE WHEN claim_type = 'Pharmacy' THEN claim_id END) AS pharmacy_claims    
    FROM claims
    GROUP BY person_id
),
cancer_cohort_with_segmentation AS (
    SELECT 
        ppc.person_id,
        ppc.cancer_type,
        ppc.birth_date,
        ppc.sex,
        ppc.death_date,
        ppc.is_deceased,
        pca.first_claim_date,
        pca.last_claim_end_date,
        pca.total_claims,
        pca.total_spend,
        pca.medical_spend,
        pca.pharmacy_spend,
        pca.medical_claims,
        pca.pharmacy_claims,
        DATEDIFF('year', ppc.birth_date, CURRENT_DATE) AS age,
        CASE 
            WHEN DATEDIFF('year', ppc.birth_date, CURRENT_DATE) < 18 
                THEN 'Pediatric (<18)'
            WHEN DATEDIFF('year', ppc.birth_date, CURRENT_DATE) < 40 
                THEN 'Young Adult (18-39)'
            WHEN DATEDIFF('year', ppc.birth_date, CURRENT_DATE) < 65 
                THEN 'Adult (40-64)'
            ELSE 'Senior (65+)'
        END AS age_group,
        CASE 
            WHEN pca.total_spend < 10000 
                THEN 'Low (<$10k)'
            WHEN pca.total_spend >= 10000 AND pca.total_spend < 50000 
                THEN 'Medium ($10k-$50k)'
            WHEN pca.total_spend >= 50000 AND pca.total_spend < 100000 
                THEN 'High ($50k-$100k)'
            ELSE 'Very High (>$100k)'
        END AS spend_bucket,
        CASE 
            WHEN pca.last_claim_end_date >= CURRENT_DATE - INTERVAL '12 months'
            THEN TRUE 
            ELSE FALSE 
        END AS is_active_treatment,
        DATEDIFF('day', pca.last_claim_end_date, CURRENT_DATE) AS days_since_last_claim,
        DATEDIFF('day', pca.first_claim_date, pca.last_claim_end_date) AS treatment_duration_days,
        ROUND(pca.total_spend / NULLIF(pca.total_claims, 0), 2) AS avg_spend_per_claim   
    FROM patient_primary_cancer ppc
    INNER JOIN patient_claim_activity pca
        ON ppc.person_id = pca.person_id
    WHERE ppc.row_num = 1 
)
SELECT 
    person_id,
    birth_date,
    sex,
    age,
    age_group,
    death_date,
    is_deceased,
    cancer_type,
    first_claim_date,
    last_claim_end_date,
    is_active_treatment,
    days_since_last_claim,
    treatment_duration_days,
    total_spend,
    medical_spend,
    pharmacy_spend,
    spend_bucket,
    avg_spend_per_claim,
    total_claims,
    medical_claims,
    pharmacy_claims
FROM cancer_cohort_with_segmentation