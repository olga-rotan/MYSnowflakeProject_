SELECT *
FROM {{ ref ('fct_Studies')}}
JOIN {{ ref ('dim_study_sites')}} USING (NCT_ID)
JOIN {{ ref ('dim_study_sponsors')}} USING (NCT_ID)