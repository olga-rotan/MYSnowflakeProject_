SELECT *
FROM {{ ref ('int_studies') }}
JOIN {{ ref ('int_studies_core') }} USING (NCT_ID)
JOIN {{ ref ('int_study_conditions') }} USING (NCT_ID)



