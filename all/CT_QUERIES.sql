--kontext
USE ROLE ACCOUNTADMIN;
USE WAREHOUSE CLINICAL_TRIALS;

CREATE DATABASE IF NOT EXISTS CLINICAL_TRIALS_DB;
CREATE SCHEMA IF NOT EXISTS CLINICAL_TRIALS_DB.RAW;
CREATE SCHEMA IF NOT EXISTS CLINICAL_TRIALS_DB.ANALYTICS;


--CREATE Tabellen aus dem View from Shared DB
CREATE OR REPLACE TABLE CLINICAL_TRIALS_DB.RAW.STUDIES AS
SELECT * FROM CLINICAL_TRIALS_RESEARCH_DATABASE.SHARE.STUDIES;

CREATE OR REPLACE TABLE CLINICAL_TRIALS_DB.RAW.STUDY_CONDITIONS AS
SELECT * FROM CLINICAL_TRIALS_RESEARCH_DATABASE.SHARE.STUDY_CONDITIONS;

CREATE OR REPLACE TABLE CLINICAL_TRIALS_DB.RAW.STUDY_PAYLOAD AS
SELECT * FROM CLINICAL_TRIALS_RESEARCH_DATABASE.SHARE.STUDY_PAYLOAD;

CREATE OR REPLACE TABLE CLINICAL_TRIALS_DB.RAW.STUDY_SITES AS
SELECT * FROM CLINICAL_TRIALS_RESEARCH_DATABASE.SHARE.STUDY_SITES;

CREATE OR REPLACE TABLE CLINICAL_TRIALS_DB.RAW.STUDY_SPONSORS AS
SELECT * FROM CLINICAL_TRIALS_RESEARCH_DATABASE.SHARE.STUDY_SPONSORS;


--TABELLE STUDY_PAYLOAD FLATTEN
CREATE OR REPLACE TABLE CLINICAL_TRIALS_DB.ANALYTICS.STUDIES_CORE AS
SELECT
  PAYLOAD:protocolSection:identificationModule:nctId::STRING                       AS NCT_ID,
  PAYLOAD:protocolSection:identificationModule:briefTitle::STRING                  AS BRIEF_TITLE,
  PAYLOAD:protocolSection:identificationModule:officialTitle::STRING               AS OFFICIAL_TITLE,
  PAYLOAD:protocolSection:identificationModule:organization:fullName::STRING       AS ORGANIZATION_NAME,
  PAYLOAD:protocolSection:sponsorCollaboratorsModule:leadSponsor:name::STRING      AS LEAD_SPONSOR_NAME,
  PAYLOAD:protocolSection:statusModule:overallStatus::STRING                       AS OVERALL_STATUS,
  TRY_TO_DATE(PAYLOAD:protocolSection:statusModule:startDateStruct:date::STRING)   AS START_DATE,
  TRY_TO_DATE(PAYLOAD:protocolSection:statusModule:completionDateStruct:date::STRING) AS COMPLETION_DATE,
  PAYLOAD:protocolSection:designModule:studyType::STRING                         AS STUDY_TYPE,
  PAYLOAD:protocolSection:designModule:designInfo:interventionModel::STRING        AS INTERVENTION_MODEL,
  PAYLOAD:protocolSection:designModule:designInfo:primaryPurpose::STRING           AS PRIMARY_PURPOSE,
  PAYLOAD:protocolSection:designModule:enrollmentInfo:count::INTEGER               AS ENROLLMENT_COUNT,
  PAYLOAD:protocolSection:eligibilityModule:minimumAge::STRING                     AS MINIMUM_AGE,
  PAYLOAD:protocolSection:eligibilityModule:healthyVolunteers::BOOLEAN               AS HEALTHY_VOLUNTEERS,
  PAYLOAD:protocolSection:eligibilityModule:eligibilityCriteria::STRING            AS ELIGIBILITY_CRITERIA,
  PAYLOAD:protocolSection:descriptionModule:briefSummary::STRING                   AS BRIEF_SUMMARY,
  PAYLOAD:hasResults::BOOLEAN                                                    AS HAS_RESULTS,
  TRY_TO_DATE(PAYLOAD:derivedSection:miscInfoModule:versionHolder::STRING)         AS VERSION_HOLDER
FROM CLINICAL_TRIALS_RESEARCH_DATABASE.SHARE.STUDY_PAYLOAD;

SELECT *
FROM CLINICAL_TRIALS_DB.ANALYTICS.STUDIES_CORE;


-- TOP 20 Krankheiten mit meisten studien 
SELECT MESH_TERM,COUNT(DISTINCT NCT_ID) AS STUDY_COUNT,
  FROM CLINICAL_TRIALS_DB.RAW.STUDY_CONDITIONS
WHERE MESH_TERM IS NOT NULL
and IS_DIRECT = TRUE -- um Oberbegrufligkeit wie "Pathological Conditions, Signs and Symptoms" oder "signs and Symptoms" rauszufiltrieren
GROUP BY MESH_TERM, MESH_ID
ORDER BY STUDY_COUNT DESC
limit 50;

-- TOP 20 von UNTEN 
SELECT MESH_TERM,COUNT(DISTINCT NCT_ID) AS STUDY_COUNT,
  FROM CLINICAL_TRIALS_DB.RAW.STUDY_CONDITIONS
WHERE MESH_TERM IS NOT NULL
and IS_DIRECT = TRUE -- um Oberbegrufligkeit wie "Pathological Conditions, Signs and Symptoms" oder "signs and Symptoms" rauszufiltrieren
GROUP BY MESH_TERM, MESH_ID
ORDER BY STUDY_COUNT ASC
limit 50;


-- Anzahl conditions where Studienanzahl ist 1, 2, 3, 4, 5 bis 10
WITH study_counts_per_condition AS (
  SELECT MESH_TERM, COUNT(DISTINCT NCT_ID) AS STUDY_COUNT
  FROM CLINICAL_TRIALS_DB.RAW.STUDY_CONDITIONS
  WHERE MESH_TERM IS NOT NULL
  AND IS_DIRECT = TRUE
  GROUP BY MESH_TERM
),
bucketed AS (
  SELECT MESH_TERM, STUDY_COUNT,
    CASE
      WHEN STUDY_COUNT = 1 THEN '1 Studie'
      WHEN STUDY_COUNT = 2 THEN '2 Studien'
      WHEN STUDY_COUNT = 3 THEN '3 Studien'
      WHEN STUDY_COUNT = 4 THEN '4 Studien'
      WHEN STUDY_COUNT BETWEEN 5 AND 10 THEN '5 bis 10 Studien'
    END AS BUCKET,
    CASE
      WHEN STUDY_COUNT = 1 THEN 1
      WHEN STUDY_COUNT = 2 THEN 2
      WHEN STUDY_COUNT = 3 THEN 3
      WHEN STUDY_COUNT = 4 THEN 4
      WHEN STUDY_COUNT BETWEEN 5 AND 10 THEN 5
    END AS SORT_ORDER
  FROM study_counts_per_condition
  WHERE STUDY_COUNT BETWEEN 1 AND 10
)
SELECT BUCKET AS STUDIENANZAHL_BEREICH,
  COUNT(*) AS ANZAHL_CONDITIONS
FROM bucketed
GROUP BY BUCKET, SORT_ORDER
ORDER BY SORT_ORDER;

-- CONDITIONS with <= 10 Studien
SELECT
  MESH_TERM,
  COUNT(DISTINCT NCT_ID) AS STUDY_COUNT
FROM CLINICAL_TRIALS_DB.RAW.STUDY_CONDITIONS
WHERE MESH_TERM IS NOT NULL
  AND IS_DIRECT = TRUE
GROUP BY MESH_TERM
HAVING COUNT(DISTINCT NCT_ID) <= 10
ORDER BY STUDY_COUNT ASC
LIMIT 25;

-- Welchen ZEITRAUM decken die Daten ab?
SELECT
  COUNT(*) AS TOTAL_STUDIES,
  MIN(TRY_TO_DATE(PAYLOAD:protocolSection:statusModule:startDateStruct:date::STRING))      AS MIN_START_DATE,
  MAX(TRY_TO_DATE(PAYLOAD:protocolSection:statusModule:startDateStruct:date::STRING))      AS MAX_START_DATE,
  MIN(TRY_TO_DATE(PAYLOAD:protocolSection:statusModule:completionDateStruct:date::STRING)) AS MIN_COMPLETION_DATE,
  MAX(TRY_TO_DATE(PAYLOAD:protocolSection:statusModule:completionDateStruct:date::STRING)) AS MAX_COMPLETION_DATE,
  MAX(TRY_TO_DATE(PAYLOAD:protocolSection:statusModule:lastUpdatePostDateStruct:date::STRING)) AS LATEST_UPDATE_DATE
FROM CLINICAL_TRIALS_RESEARCH_DATABASE.SHARE.STUDY_PAYLOAD;

SELECT *
FROM CLINICAL_TRIALS_DB.ANALYTICS.STUDIES_CORE
WHERE START_DATE = (SELECT MIN(START_DATE)
  FROM CLINICAL_TRIALS_DB.ANALYTICS.STUDIES_CORE
);

--Filter Studies with random Startdate before 1965 year
SELECT
  NCT_ID,
  BRIEF_TITLE,
  LEAD_SPONSOR_NAME,
  OVERALL_STATUS,
  START_DATE,
  COMPLETION_DATE
FROM CLINICAL_TRIALS_DB.ANALYTICS.STUDIES_CORE
WHERE START_DATE < '1975-01-01'
ORDER BY START_DATE ASC;

-- (Declaration of Helsinki 1964 – year the true clinical Trials where born.  Delcaration provided ethical principles for medical research involving human participants, including informed consent, protection from unnecessary risks, scientific justification, and independent ethics review)


DELETE FROM CLINICAL_TRIALS_DB.ANALYTICS.STUDIES_CORE
WHERE START_DATE < '1964-01-01'; -- number of row deleted: 3

SELECT
  COUNT(*) AS TOTAL_STUDIES,
  MIN(TRY_TO_DATE(PAYLOAD:protocolSection:statusModule:startDateStruct:date::STRING))      AS MIN_START_DATE,
  MAX(TRY_TO_DATE(PAYLOAD:protocolSection:statusModule:startDateStruct:date::STRING))      AS MAX_START_DATE,
  MIN(TRY_TO_DATE(PAYLOAD:protocolSection:statusModule:completionDateStruct:date::STRING)) AS MIN_COMPLETION_DATE,
  MAX(TRY_TO_DATE(PAYLOAD:protocolSection:statusModule:completionDateStruct:date::STRING)) AS MAX_COMPLETION_DATE,
  MAX(TRY_TO_DATE(PAYLOAD:protocolSection:statusModule:lastUpdatePostDateStruct:date::STRING)) AS LATEST_UPDATE_DATE
FROM CLINICAL_TRIALS_DB;


-- Nach Fragestellung Überlegen
/*
1. Studienstatus nach Indikation: Wie viele klinische Studien laufen aktuell zu einer bestimmten Indikation – und wie verteilen sie sich auf Studientypen und Phasen?
2. Geografische Verteilung & Studienzentren: In welchen Ländern oder Kliniken finden die meisten Studien zu einem Thema statt?
3. Sponsoren- & Kooperationsnetzwerk: Welche Sponsoren und Kooperationspartner treiben Studien zu bestimmten Krankheitsbildern voran, und wie hoch ist ihr Studienvolumen über die Zeit?
4. Rekrutierungsgröße, Laufzeiten & Ergebnisberichte: Wie unterscheiden sich geplante/tatsächliche Teilnehmerzahlen, sowie der Anteil abgeschlossener Studien mit hinterlegten Ergebnissen je nach Status oder Studienart?
5. Ein-/Ausschlusskriterien, Interventionen & Endpunkte: Welche Altersgruppen, Geschlechter oder Interventionsarten (BEHAVIORAL, DRUG, DEVICE usw.) sowie primären Endpunkte tauchen in Studien zu einer Zielgruppe besonders häufig auf?
*/

