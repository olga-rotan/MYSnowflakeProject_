SELECT isc.nct_ID, o.MESH_TERM, dss.country
FROM int_study_conditions isc
INNER JOIN orphan o USING (MESH_TERM) -- filtern die orphan diseases, die in Study conditins sind
JOIN dim_study_sites dss Using (NCT_ID)
WHERE NCT_ID is not null;



WITH study_all_countries AS (
    SELECT
        nct_id,
        ARRAY_TO_STRING(
            ARRAY_AGG(DISTINCT TRIM(country)) WITHIN GROUP (ORDER BY TRIM(country)),
            ', '
        ) AS all_countries
    FROM dim_study_sites
    WHERE nct_id IS NOT NULL
      AND country IS NOT NULL
      AND TRIM(country) != ''
    GROUP BY nct_id
),

orphan_mesh_countries AS (
    SELECT
        isc.nct_id,
        TRIM(o.mesh_term) AS mesh_term,
        UPPER(TRIM(dss.country)) AS country_clean,
        sac.all_countries
    FROM int_study_conditions AS isc
    INNER JOIN orphan AS o
        ON UPPER(TRIM(isc.mesh_term)) = UPPER(TRIM(o.mesh_term))
    INNER JOIN dim_study_sites AS dss
        ON isc.nct_id = dss.nct_id
    LEFT JOIN study_all_countries AS sac
        ON isc.nct_id = sac.nct_id
    WHERE isc.nct_id IS NOT NULL
      AND o.mesh_term IS NOT NULL
      AND TRIM(o.mesh_term) != ''
      AND dss.country IS NOT NULL
      AND TRIM(dss.country) != ''
)

SELECT
    mesh_term,
    COUNT(DISTINCT CASE
        WHEN country_clean IN ('UNITED STATES', 'USA', 'US') THEN nct_id
    END) AS usa_count,
    COUNT(DISTINCT CASE
        WHEN country_clean IN ('GERMANY', 'DEUTSCHLAND', 'DE') THEN nct_id
    END) AS germany_count,
    COUNT(DISTINCT CASE
        WHEN country_clean NOT IN ('UNITED STATES', 'USA', 'US', 'GERMANY', 'DEUTSCHLAND', 'DE') THEN nct_id
    END) AS other_world_count   
FROM orphan_mesh_countries
GROUP BY mesh_term
ORDER BY other_world_count DESC;


-- Für orphan diesease < 10 Studien

WITH orphan_mesh_countries AS (
    SELECT
        isc.nct_id,
        TRIM(o.mesh_term) AS mesh_term,
        UPPER(TRIM(dss.country)) AS country_clean
    FROM int_study_conditions AS isc
    INNER JOIN orphan AS o
        ON UPPER(TRIM(isc.mesh_term)) = UPPER(TRIM(o.mesh_term))
    INNER JOIN dim_study_sites AS dss
        ON isc.nct_id = dss.nct_id
    WHERE isc.nct_id IS NOT NULL
      AND o.mesh_term IS NOT NULL
      AND TRIM(o.mesh_term) != ''
      AND dss.country IS NOT NULL
      AND TRIM(dss.country) != ''
)
SELECT
    mesh_term,
    COUNT(DISTINCT CASE
        WHEN country_clean IN ('UNITED STATES', 'USA', 'US') THEN nct_id
    END) AS usa_count,
    COUNT(DISTINCT CASE
        WHEN country_clean IN ('GERMANY', 'DEUTSCHLAND', 'DE') THEN nct_id
    END) AS germany_count,
    COUNT(DISTINCT CASE
        WHEN country_clean NOT IN ('UNITED STATES', 'USA', 'US', 'GERMANY', 'DEUTSCHLAND', 'DE') THEN nct_id
    END) AS other_world_count   
FROM orphan_mesh_countries
GROUP BY mesh_term
HAVING usa_count < 10 
    OR germany_count < 10
    OR other_world_count < 10
ORDER BY other_world_count DESC;

