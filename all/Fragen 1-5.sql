--FRAGE 1:  Welche Conditions haben am meisten Studien weltweit, in USA und Deutschland. Wie seiht es mit Top 10 Rare Diseases (Orphan Diseases) in USA, Deutschland und weltweit? 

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

-- FRAGE 2: Verteilung der Startjahre nach Jahrzehnt, i.e. Wie viele Studien wurde in jeweiligen Jahrzehnten gestartet algemein und wie viel für Rare Diseases.

WITH orphan_studies AS (
  SELECT DISTINCT
    MESH_TERM
  FROM CLINICAL_TRIALS_DB.ANALYTICS.DIM_ORPHAN
  WHERE MESH_TERM IS NOT NULL
)
SELECT
  FLOOR(YEAR(s.START_DATE) / 10) * 10 AS DECADE,
  COUNT(o.MESH_TERM) AS ORPHAN_COUNT,
  COUNT(*) - COUNT(o.MESH_TERM) AS NICHT_ORPHAN_COUNT,
  ROUND(COUNT(o.MESH_TERM) * 100.0 / NULLIF(COUNT(*), 0),2) AS ORPHAN_STUDIES_PERCENT
FROM CLINICAL_TRIALS_DB.ANALYTICS.INT_STUDY_CONDITIONS AS sc
LEFT JOIN orphan_studies AS o
  ON sc.MESH_TERM = o.MESH_TERM
  JOIN FCT_STUDIES as s USING (NCT_ID)
WHERE s.START_DATE IS NOT NULL
AND YEAR(s.START_DATE) >= 1950
AND YEAR(s.START_DATE) <= 2030
GROUP BY DECADE
ORDER BY DECADE;


-- FRAGE 3: Studienstatus nach Indikation: Wie viele klinische Studien laufen aktuell zu einer bestimmten Indikation (Anxiety Disorders, COVID-19, Obisity) – und wie verteilen sie sich auf Studientypen und Phasen?
WITH target_conditions AS (
  SELECT DISTINCT
    NCT_ID,
    CASE
     -- WHEN UPPER(MESH_TERM) LIKE '%COVID%' THEN 'COVID-19'
     -- WHEN UPPER(MESH_TERM) LIKE '%OBESITY%' THEN 'Obesity'
     -- WHEN UPPER(MESH_TERM) LIKE '%ANXIETY%' THEN 'Anxiety Disorders'
      WHEN UPPER(MESH_TERM) LIKE '%MALARIA%' THEN 'Malaria'
    END AS INDICATION
  FROM CLINICAL_TRIALS_DB.ANALYTICS.STUDY_CONDITIONS
  WHERE --UPPER(MESH_TERM) LIKE '%COVID%'
    -- OR UPPER(MESH_TERM) LIKE '%OBESITY%'
    -- OR UPPER(MESH_TERM) LIKE '%ANXIETY%'
      UPPER(MESH_TERM) LIKE '%MALARIA%'
)
SELECT
  tc.INDICATION,
  ss.COUNTRY,
  ss.SITE_NAME,
  COUNT(DISTINCT s.NCT_ID) AS STUDY_COUNT
FROM CLINICAL_TRIALS_DB.ANALYTICS.STUDIES_CORE AS s
INNER JOIN target_conditions AS tc
  ON s.NCT_ID = tc.NCT_ID
INNER JOIN CLINICAL_TRIALS_DB.ANALYTICS.STUDY_SITES AS ss
  ON s.NCT_ID = ss.NCT_ID
WHERE s.OVERALL_STATUS IN (
  'RECRUITING',
  'ACTIVE_NOT_RECRUITING',
  'ENROLLING_BY_INVITATION'
)
  AND ss.SITE_NAME IS NOT NULL
GROUP BY
  tc.INDICATION,
  ss.COUNTRY,
  ss.SITE_NAME
QUALIFY ROW_NUMBER() OVER (
  PARTITION BY tc.INDICATION
  ORDER BY COUNT(DISTINCT s.NCT_ID) DESC, ss.SITE_NAME ASC
) <= 5
ORDER BY
  tc.INDICATION,
  STUDY_COUNT DESC,
  ss.SITE_NAME ASC;

-- FRAGE 4: Zu welchen MESH_TERM sind am meisten Studien aktuell durchgeführt je nach Welt Region (Beispiele: Canada, Brazil, Deutschland, Australia, Taiwan)

WITH active_studies AS (
  SELECT DISTINCT
    s.NCT_ID,
    ss.COUNTRY,
    sc.MESH_TERM
  FROM CLINICAL_TRIALS_DB.ANALYTICS.FCT_STUDIES_CORE AS s
  INNER JOIN CLINICAL_TRIALS_DB.ANALYTICS.DIM_STUDY_SITES AS ss
    ON s.NCT_ID = ss.NCT_ID
  INNER JOIN CLINICAL_TRIALS_DB.ANALYTICS.INT_STUDY_CONDITIONS AS sc
    ON s.NCT_ID = sc.NCT_ID
  WHERE s.OVERALL_STATUS IN (
    'RECRUITING',
    'ACTIVE_NOT_RECRUITING',
    'ENROLLING_BY_INVITATION'
  )
    AND ss.COUNTRY IN (
      'Canada',
      'Brazil',
      'Germany',
      'Australia',
      'Taiwan'
    )
    AND sc.MESH_TERM IS NOT NULL
    And sc.IS_DIRECT = TRUE
    AND UPPER(sc.MESH_TERM) NOT LIKE '%NEOPLASM%'
    AND UPPER(sc.MESH_TERM) NOT LIKE '%CARCINOMA%'
    AND UPPER(sc.MESH_TERM) NOT LIKE '%RECURRENCE%'
)
        
SELECT
  COUNTRY,
  MESH_TERM,
  COUNT(DISTINCT NCT_ID) AS STUDY_COUNT
FROM active_studies
GROUP BY
  COUNTRY,
  MESH_TERM
QUALIFY ROW_NUMBER() OVER (
  PARTITION BY COUNTRY
  ORDER BY COUNT(DISTINCT NCT_ID) DESC, MESH_TERM ASC
) <= 3
ORDER BY
  COUNTRY ASC,
  STUDY_COUNT DESC;

--FRAGE 5: wer sind die Top 5 Spieler auf dem Market (top 5 Sponsoren), die durchführen die meisten Studien weltweit.
  
SELECT
  sp.SPONSOR_NAME,
  sp.AGENCY_CLASS,
  COUNT(DISTINCT s.NCT_ID) AS STUDY_COUNT
FROM CLINICAL_TRIALS_DB.ANALYTICS.STUDIES_CORE AS s
INNER JOIN CLINICAL_TRIALS_DB.ANALYTICS.STUDY_SPONSORS AS sp
  ON s.NCT_ID = sp.NCT_ID
WHERE sp.SPONSOR_NAME = s.LEAD_SPONSOR_NAME
  -- Optional: nur aktuell laufende Studien zählen:
  AND s.OVERALL_STATUS IN ('RECRUITING', 'ACTIVE_NOT_RECRUITING', 'ENROLLING_BY_INVITATION')
  AND sp.AGENCY_CLASS = 'INDUSTRY'
GROUP BY
  sp.SPONSOR_NAME,
  sp.AGENCY_CLASS
ORDER BY
  STUDY_COUNT DESC
LIMIT 10;

-- Frage 5.1
WITH active_industry_studies AS (
  SELECT DISTINCT
    s.NCT_ID,
    ss.COUNTRY,
    sp.SPONSOR_NAME
  FROM CLINICAL_TRIALS_DB.ANALYTICS.FCT_STUDIES_CORE AS s
  INNER JOIN CLINICAL_TRIALS_DB.ANALYTICS.DIM_STUDY_SITES AS ss
    ON s.NCT_ID = ss.NCT_ID
  INNER JOIN CLINICAL_TRIALS_DB.ANALYTICS.STUDY_SPONSORS AS sp
    ON s.NCT_ID = sp.NCT_ID
  WHERE s.OVERALL_STATUS IN (
    'RECRUITING',
    'ACTIVE_NOT_RECRUITING',
    'ENROLLING_BY_INVITATION'
  )
    AND ss.COUNTRY IN (
      'Canada',
      'Brazil',
      'Germany',
      'Australia',
      'Taiwan'
    )
    AND sp.SPONSOR_NAME =  s.LEAD_SPONSOR_NAME
    AND sp.AGENCY_CLASS = 'INDUSTRY'
),
top_5_sponsors AS (
  SELECT
    COUNTRY,
    SPONSOR_NAME,
    COUNT(DISTINCT NCT_ID) AS TOTAL_STUDY_COUNT
  FROM active_industry_studies
  GROUP BY
    COUNTRY,
    SPONSOR_NAME
  QUALIFY ROW_NUMBER() OVER (
    PARTITION BY COUNTRY
    ORDER BY COUNT(DISTINCT NCT_ID) DESC, SPONSOR_NAME ASC
  ) <= 3
),
top_3_mesh_per_sponsor AS (
  SELECT
    a.COUNTRY,
    a.SPONSOR_NAME,
    sc.MESH_TERM,
    COUNT(DISTINCT a.NCT_ID) AS MESH_STUDY_COUNT,
    ROW_NUMBER() OVER (
      PARTITION BY a.COUNTRY, a.SPONSOR_NAME
      ORDER BY COUNT(DISTINCT a.NCT_ID) DESC, sc.MESH_TERM ASC
    ) AS RN
  FROM active_industry_studies AS a
  INNER JOIN top_5_sponsors AS t
    ON a.COUNTRY = t.COUNTRY
    AND a.SPONSOR_NAME = t.SPONSOR_NAME
  INNER JOIN CLINICAL_TRIALS_DB.ANALYTICS.INT_STUDY_CONDITIONS AS sc
    ON a.NCT_ID = sc.NCT_ID
  WHERE sc.MESH_TERM IS NOT NULL
    AND sc.IS_DIRECT = TRUE
    AND UPPER(sc.MESH_TERM) NOT LIKE '%NEOPLASM%'
    AND UPPER(sc.MESH_TERM) NOT LIKE '%CARCINOMA%'
    AND UPPER(sc.MESH_TERM) NOT LIKE '%RECURRENCE%'
  GROUP BY
    a.COUNTRY,
    a.SPONSOR_NAME,
    sc.MESH_TERM
  QUALIFY RN <= 3
)
SELECT
  t.COUNTRY,
  t.SPONSOR_NAME,
  t.TOTAL_STUDY_COUNT,
  LISTAGG(m.MESH_TERM || ' (' || m.MESH_STUDY_COUNT || ')', ', ')
    WITHIN GROUP (ORDER BY m.RN) AS TOP_3_INDICATIONS
FROM top_5_sponsors AS t
LEFT JOIN top_3_mesh_per_sponsor AS m
  ON t.COUNTRY = m.COUNTRY
  AND t.SPONSOR_NAME = m.SPONSOR_NAME
GROUP BY
  t.COUNTRY,
  t.SPONSOR_NAME,
  t.TOTAL_STUDY_COUNT
ORDER BY
  t.COUNTRY ASC,
  t.TOTAL_STUDY_COUNT DESC;


-- FRAGE 5.2: Wachsende Player: Welche Unternehmen haben ihre Studienanzahl in den letzten 5 Jahren am stärksten gesteigert?

WITH yearly_starts AS (
  SELECT
    sp.SPONSOR_NAME,
    EXTRACT(YEAR FROM s.START_DATE) AS START_YEAR,
    COUNT(DISTINCT s.NCT_ID) AS STUDY_COUNT
  FROM CLINICAL_TRIALS_DB.ANALYTICS.FCT_STUDIES_CORE AS s
  INNER JOIN CLINICAL_TRIALS_DB.ANALYTICS.STUDY_SPONSORS AS sp
    ON s.NCT_ID = sp.NCT_ID
  WHERE sp.SPONSOR_NAME =  s.LEAD_SPONSOR_NAME
    AND sp.AGENCY_CLASS = 'INDUSTRY'
    AND EXTRACT(YEAR FROM s.START_DATE) IN (2021, 2026)
  GROUP BY
    sp.SPONSOR_NAME,
    EXTRACT(YEAR FROM s.START_DATE)
),
pivoted AS (
  SELECT
    SPONSOR_NAME,
    COALESCE(SUM(CASE WHEN START_YEAR = 2021 THEN STUDY_COUNT END), 0) AS STUDIES_2021,
    COALESCE(SUM(CASE WHEN START_YEAR = 2026 THEN STUDY_COUNT END), 0) AS STUDIES_2026
  FROM yearly_starts
  GROUP BY
    SPONSOR_NAME
)
SELECT
  SPONSOR_NAME,
  STUDIES_2021,
  STUDIES_2026,
  (STUDIES_2026 - STUDIES_2021) AS ABSOLUTE_GROWTH,
  ROUND(
    ((STUDIES_2026 - STUDIES_2021) / NULLIF(STUDIES_2021, 0)) * 100,
    1
  ) AS GROWTH_PCT
FROM pivoted
WHERE STUDIES_2021 >= 5 -- Verhindert, dass kleine Firmen, die von 1 auf 3 Studien gewachsen sind (+200 %), das prozentuale Ranking verzerren.
ORDER BY
  ABSOLUTE_GROWTH DESC
LIMIT 10;


-- FRAGE 5.3: Wer treibt die Forschung zu seltenen Krankheiten (ORPHAN-Tabelle) voran – eher die Pharmaindustrie (INDUSTRY) oder akademische/staatliche Einrichtungen?

SELECT
  sp.AGENCY_CLASS,
  COUNT(DISTINCT s.NCT_ID) AS ORPHAN_STUDY_COUNT,
  ROUND(COUNT(DISTINCT o.MESH_TERM) * 100.0 / SUM(COUNT(DISTINCT o.MESH_TERM)) OVER (),1) 
  AS SHARE_PCT
FROM CLINICAL_TRIALS_DB.ANALYTICS.ORPHAN AS o
INNER JOIN CLINICAL_TRIALS_DB.ANALYTICS.FCT_STUDIES as s
ON o.MESH_TERM = s.MESH_TERM
INNER JOIN CLINICAL_TRIALS_DB.ANALYTICS.STUDY_SPONSORS AS sp
  ON s.NCT_ID = sp.NCT_ID
WHERE sp.SPONSOR_NAME = s.LEAD_SPONSOR_NAME
GROUP BY
  sp.AGENCY_CLASS
ORDER BY
  ORPHAN_STUDY_COUNT DESC;
