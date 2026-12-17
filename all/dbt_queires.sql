-- 1. FRAGE: Welche Conditions haben am meisten Studien weltweit, in USA und Deutschland 
SELECT fs.NCT_ID, fs.mesh_term, sss.country,  FROM FCT_STUDIES fs 
JOIN stg_study_sites sss USING (NCT_ID); 

--- Filtern

WITH study_all_countries AS (
    -- Alle Länder pro Studie (NCT_ID) sammeln
    SELECT
        NCT_ID,
        ARRAY_TO_STRING(
            ARRAY_AGG(DISTINCT TRIM(country)) WITHIN GROUP (ORDER BY TRIM(country)),
            ', '
        ) AS all_countries
    FROM stg_study_sites
    WHERE country IS NOT NULL
      AND TRIM(country) != ''
    GROUP BY NCT_ID
),

mesh_countries AS (
    SELECT
        fs.NCT_ID,
        TRIM(fs.mesh_term) AS mesh_term,
        UPPER(TRIM(sss.country)) AS country_clean,
        sac.all_countries
    FROM FCT_STUDIES AS fs
    JOIN stg_study_sites AS sss
        USING (NCT_ID)
    LEFT JOIN study_all_countries AS sac
        ON fs.NCT_ID = sac.NCT_ID
    WHERE fs.mesh_term IS NOT NULL
   AND IS_DIRECT = TRUE
      AND TRIM(fs.mesh_term) != ''
      AND sss.country IS NOT NULL
      AND TRIM(sss.country) != ''
)

SELECT
    mesh_term,
    COUNT(DISTINCT CASE
        WHEN country_clean IN ('UNITED STATES', 'USA', 'US') THEN NCT_ID
    END) AS usa_count,
    COUNT(DISTINCT CASE
        WHEN country_clean IN ('GERMANY', 'DEUTSCHLAND', 'DE') THEN NCT_ID
    END) AS germany_count,
    COUNT(DISTINCT CASE
        WHEN country_clean NOT IN ('UNITED STATES', 'USA', 'US', 'GERMANY', 'DEUTSCHLAND', 'DE') THEN NCT_ID
    END) AS all_other_countries_count,
FROM mesh_countries
GROUP BY mesh_term
ORDER BY all_other_countries_count DESC
LIMIT 10;



