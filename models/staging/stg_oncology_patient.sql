{{ config(materialized='view') }}

SELECT
	a.person_id,
	a.condition_id,
	a.normalized_code,
	a.normalized_description,
	a.normalized_code_type,
	b.birth_date,
	b.death_date,
	b.sex,
FROM
	{{ source('raw', 'condition') }} a
LEFT JOIN {{ source('raw', 'patient') }} b
ON
	a.person_id = b.person_id
WHERE
	UPPER(normalized_code) LIKE '%C%'
	