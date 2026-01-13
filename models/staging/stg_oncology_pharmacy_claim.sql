{{ config(materialized='view') }}

SELECT 
	claim_id,
	person_id,
	dispensing_date, --claim date
	quantity,
	days_supply, --calculate prescription end date
	ndc_code,
	ndc_description,
	paid_amount
FROM {{source('raw', 'pharmacy_claim') }}
WHERE person_id IN (
	SELECT person_id 
	FROM {{source('raw','condition') }}
	WHERE UPPER(normalized_code) LIKE '%C%'
)