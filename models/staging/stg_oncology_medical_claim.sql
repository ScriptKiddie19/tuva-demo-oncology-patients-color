{{ config(materialized='view') }}

SELECT
	claim_id,
	person_id,
	claim_line_start_date,
	claim_line_end_date,
	hcpcs_code,
	encounter_type,
	place_of_service_description,
	paid_amount
FROM
    {{ source('raw', 'medical_claim') }}
WHERE
	person_id IN (
	SELECT
		person_id
	FROM
		{{ source ('raw', 'condition') }}
	WHERE
		UPPER(normalized_code) LIKE '%C%' 
	)