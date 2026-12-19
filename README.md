# MYSnowflakeProject
Project for ClinicalTrials

# 🧬 Clinical Trials Database – Snowflake & dbt Projekt

![Snowflake](https://img.shields.io/badge/Snowflake-29B5E8?style=for-the-badge&logo=snowflake&logoColor=white) ![dbt](https://img.shields.io/badge/dbt-FF694B?style=for-the-badge&logo=dbt&logoColor=white) ![SQL](https://img.shields.io/badge/SQL-4479A1?style=for-the-badge&logo=postgresql&logoColor=white) ![Status](https://img.shields.io/badge/Status-Abgeschlossen-success?style=for-the-badge)

Dieses Repository dokumentiert ein End-to-End-Datenanalyse- und Data-Engineering-Projekt auf Basis der **Clinical Trials Research Database** (`ClinicalTrials.gov`) in **Snowflake** mit Datenmodellierung über **dbt** (Star Schema). Ziel des Projekts ist es, globale Trends in der klinischen Forschung – insbesondere im Vergleich zwischen allgemeinen Erkrankungen und **seltenen Krankheiten (Orphan / Rare Diseases)** – zu untersuchen.

---

## 📑 Inhaltsverzeichnis

1. [Projektdefinition & Datenquelle](#-1-projektdefinition--datenquelle)
2. [Fragestellungen](#-2-fragestellungen)
3. [Hintergrund: Was sind Orphan / Rare Diseases?](#-7-hintergrund-was-sind-orphan--rare-diseases)
4. [ERD & Tabellenübersicht](#-3-erd--tabellen%C3%BCbersicht)
5. [Explorative Datenanalyse & Datenqualität](#-4-explorative-datenanalyse--datenqualit%C3%A4t)
6. [dbt-Grundstruktur & Star Schema](#-5-dbt-grundstruktur--star-schema)
7. [Ergebnisse & Antworten auf die Fragestellungen](#-6-ergebnisse--antworten-auf-die-fragestellungen)

8. [Technologie-Stack](#-8-technologie-stack)

---

## 🎯 1. Projektdefinition & Datenquelle

* **Datenquelle:** *Snowflake Marketplace* → Kategorie **Health and Life Sciences** → **Clinical Trials Research Database** (kostenloser, unbegrenzter Zugriff; bereitgestellt auf Basis von [ClinicalTrials.gov](https://clinicaltrials.gov/), U.S. National Library of Medicine / NIH/NLM).
* **Umfang:** **615.845 geladene Datensätze** (Tabellen `STUDIES` und `STUDY_PAYLOAD` → aufbereitet als `STUDIES_CORE`) aus allen 50 US-Bundesstaaten und über 220 Ländern weltweit.
* **Geladene Basistabellen / Views:**
  * `STUDIES`: Studienstatus, Phasen, Demografie, Teilnehmerzahlen (`ENROLLMENT`), Start- und Enddaten.
  * `STUDIES_CORE` (aus `STUDY_PAYLOAD` geflattet): Studienbeschreibungen, Einschlusskriterien (`ELIGIBILITY_CRITERIA`), Kurzfassungen (`BRIEF_SUMMARY`).
  * `STUDY_CONDITIONS`: Indikations- und Krankheitsinformationen inkl. MeSH-Terms (`MESH_TERM`).
  * `STUDY_SITES`: Studienstandorte (`SITE_NAME`), Stadt, Bundesstaat, Land und Rekrutierungsstatus.
  * `STUDY_SPONSORS`: Sponsorenname, Rolle und `AGENCY_CLASS` (z. B. Industrie, Akademia, Staat).

---

## ❓ 2. Fragestellungen

1. **Top 10 Conditions/Diseases** vs. **Rare Diseases** in den USA, Deutschland und weltweit.
2. Wie viele Studien wurden in den **jeweiligen Jahrzehnten** gestartet – allgemein und speziell für Rare Diseases?
3. **Wo in der Welt** und bei welchem Study Site laufen aktuell die meisten Studien zu ausgewählten Indikationen (*Obesity, COVID-19, Anxiety Disorders, Malaria*)?
4. Zu welchen Conditions (`MESH_TERM`) werden aktuell die **meisten Studien je nach Weltregion** (*Australia, Brazil, Canada, Germany, Taiwan*) und **bei welchen Sponsoren** durchgeführt?
5. Wer sind die **Top 5 Sponsoren** (Marktführer), die weltweit die meisten Studien durchführen?
6. Welche Unternehmen haben ihre Studienanzahl in den **letzten 5 Jahren (2021–2026)** am stärksten gesteigert?
7. Wer treibt die Forschung zu seltenen Krankheiten voran – die **Pharmaindustrie** oder **akademische/staatliche Einrichtungen**?

---
## ℹ️ 3. Hintergrund: Was sind Orphan / Rare Diseases?

* **Orphan Diseases** („Waisenkrankheiten“) sind synonym mit **seltene Erkrankungen** bzw. **rare diseases** – medizinisch bedeutsame, meist chronische oder lebensbedrohliche Krankheiten, die nur wenige Menschen betreffen, aber in Summe Millionen von Patienten weltweit berühren.
**„Orphan Disease“** wird in der englischen Fachsprache genutzt, oft im Kontext der Arzneimittelentwicklung – „orphans“ als „Waisen“ der Medizin, weil es für diese Erkrankungen oft wenig Forschungsförderung gibt.

* In der Europäischen Union gilt: Maximal **5 von 10.000 Einwohner betroffen** (entspricht < 0,05 %). In Deutschland und anderen Ländern gelten ähnliche, teils leicht abweichende Schwellenwerte (z. B. USA: < 200.000 Betroffene; Japan: < 50.000).
Die WHO definiert rare diseases als Erkrankungen, die **weniger als 65 von 100.000 Menschen** betreffen. 

* **Häufigkeit**: Jeder Fall ist selten, aber insgesamt betreffen seltene Erkrankungen weltweit über 300 Mio. Menschen 
* **Ursache**: Etwa **80 % sind genetisch bedingt**.
* **Verlauf**: Meist chronisch, oft lebenslang, teilweise schwer einschränkend; häufiger Beginn im Kindesalter.
* **Diagnose**: Langsame oder schwierige Diagnosestellung, oft wegen unzureichender Versorgung und fehlender Therapien.
* **Therapie**: In vielen Fällen existieren noch keine wirksamen Behandlungen; „Orphan Drugs“ sind Medikamente, die gezielt für solche Erkrankungen entwickelt werden.

* **Beispiele**:
 <br> Stoffwechselkrankheiten: Mukoviszidose, Morbis Gaucher, Mukopolysaccharidose VII.
<br> Blut- und Krebserkrankungen: akute lymphatische Leukämie (ALL). 
<br> Nervensystem: Lennox-Gastaut-Syndrom, Schwannomatose. 
<br> Weitere: Morbus Fabry, Morbus Wilson. 

---


## 🗂️ 4. ERD & Tabellenübersicht
<details> <summary><b>ER Diagram </b></summary>

  <img width="954" height="881" alt="ERD" src="https://github.com/user-attachments/assets/bcd50e02-f8cb-43e1-8c04-22e89a417efe" />

</details>

### Granularität & Schlüsselbeziehungen

| Tabelle | Granularität (1 Zeile = …) | Primärschlüssel (PK) | Wichtige Fremdschlüssel (FK) |
| :--- | :--- | :--- | :--- |
| **`STUDIES`** | 1 klinische Studie | `NCT_ID` | `LEAD_SPONSOR_NAME`, `COUNTRIES`, `CONDITIONS`, `STUDY_TYPE` |
| **`STUDIES_CORE`** *(aus `STUDY_PAYLOAD`)* | 1 klinische Studie (1:1 zu `NCT_ID`) | `NCT_ID` | `ORGANIZATION_NAME`, `LEAD_SPONSOR_NAME`, `STUDY_TYPE` |
| **`STUDY_CONDITIONS`** | 1 Condition-/MeSH-Eintrag pro Studie | `MESH_TERM` | `NCT_ID` (M:N zu `STUDIES`) |
| **`STUDY_SITES`** | 1 Standort | `SITE_NAME` | `NCT_ID` (M:N zu `STUDIES`) |
| **`STUDY_SPONSORS`** | 1 Sponsor/Kollaborator pro Studie | `SPONSOR_NAME` | `NCT_ID` (M:N zu `STUDIES_CORE`) |

**Verwendete Datentypen:** `VARIANT`, `VARCHAR`, `TIMESTAMP_NTZ`, `ARRAY`, `FLOAT`, `NUMBER`, `BOOLEAN`, `DATE`.

---

## 🔍 5. Explorative Datenanalyse & Datenqualität

* **Geschäftsvorgänge:** Enthalten in den Tabellen `STUDIES` und `STUDIES_CORE`.
* **Abgedeckter Zeitraum (`STUDY_PAYLOAD`):**
  * `MIN_START_DATE`: `1916-09-05` | `MAX_START_DATE`: `2099-01-01`
  * `MIN_COMPLETION_DATE`: `1918-01-22` | `MAX_COMPLETION_DATE`: `2100-12-31`
  * `LATEST_UPDATE_DATE`: `2026-12-11`
  * *(Hinweis: Moderne ethische Richtlinien für klinische Studien begannen mit der Deklaration von Helsinki im 1964.)*

### Identifizierte Datenqualitätsprobleme

| Kategorie | Befund |
| :--- | :--- |
| **Fehlende Werte** | `START_DATE`: 224.059 fehlend · `COMPLETION_DATE`: 252.008 fehlend · `ENROLLMENT`: 7.157 fehlend |
| **Doppelte Datensätze** | 0 |
| **Nicht eindeutige Schlüssel** | 0 |
| **Ungültige Beziehungen** | 3 Studien (16 Zeilen insgesamt) in `STUDY_CONDITIONS` |
| **Datentypen / Constraints** | `NCT_ID`, `BRIEF_TITLE`, `LEAD_SPONSOR_NAME`, `OFFICIAL_TITLE`, `VERSION_HOLDER` auf `NOT NULLABLE` angepasst |
| **Unplausible Daten** | Einzelne Startdaten vor 1964 (z. B. `1916-09-05`, `1917-01-23`, `1963-01-01`), negative Teilnehmerzahlen & extreme Startjahre geprüft |
| **Ausreißer** | Studie *„Effectiveness of the Oxford-AstraZeneca COVID-19 Vaccine as a 2nd Booster, the REFORCO-Brazil Study“* mit **188.814.085** (\~188 Mio.) Enrollmentzahl since 2022-07-22. Weil es ist eine retrospektive, beobachtende Registerstudie mit zugrunde gelegte Datenpopulation sollte es nicht als Teilnehmeranzahl berücksichtigt werden. |


---

## ⭐ 6. dbt-Grundstruktur, Data Tests & Star Schema

* **Faktentabelle:** `FCT_STUDIES`
 * **(Granularität):** 1 Zeile repräsentiert **1 klinische Studie** (`PK = NCT_ID`).
 * **Zentrale Kennzahlen / Attribute:** `NCT_ID`, `ACRONYM`, `PHASE`, `ENROLLMENT`, `ENROLLMENT_TYPE`, `START_DATE`, `START_YEAR`, `COMPLETION_DATE`,`BRIEF_TITLE`, `OFFICIAL_TITLE`, `ORGANIZATION_NAME`,  `LEAD_SPONSOR_NAME`, `OVERALL_STATUS`, `STUDY_TYPE`, `ENROLLMENT_COUNT`, `MESH_TERM`, `IS_DIRECT`.
* **Dimensionstabellen:**
  1. `DIM_STUDY_CONDITIONS` (Identifikation über `MESH_TERM`)
  2. `DIM_STUDY_SITES`
  3. `DIM_STUDY_SPONSORS`
* **Seed**:
   Tabelle **DIM_ORPHAN**: Namensregister für Orphan/seltene Krankheiten.
* **Begründung der Granularität:** Durch die Ebene *„1 Zeile = 1 Studie“* lassen sich Studien konsistent zählen, mit Dimensionen verknüpfen und kategorisieren.
* **dbt-Tests**: die Datenqualität und Referenzintegrität prüfen:
  1. **`fct_Studies` (`NCT_ID`)**: Muss vorhanden sein (`not_null`) und auf `stg_Studies_core` referenzieren (`relationships`).
  2. **`dim_study_sites` & `dim_study_sponsors` (`NCT_ID`)**: Prüfen `not_null` als Fehler und die Referenz auf `fct_Studies` nur als **Warnung** (`severity: warn`), da Dimensionen und Faktentabelle fachlich nicht strikt gekoppelt sind (NCT_IDs können bei diesen Tabellen mehrfach vorkommen, da eine Studie mehrere Study Sites sowie mehrere Sponsoren haben darf).
  3. **`dim_orphan` (`MESH_TERM`)**: Erzwingt Eindeutigkeit (`unique`) und Vollständigkeit (`not_null`).

---

## 📊 7. Ergebnisse & Antworten auf die Fragestellungen

### 1️⃣ Top 10 Conditions vs. Rare Diseases (USA, Deutschland & Rest der Welt)

<details> <summary><b>USA – Top 10 Conditions & Rare Diseases</b></summary>

| Rang | Top 10 Conditions (MeSH Term) | Studien | Top 10 Rare Diseases | Studien |
| :--- | :--- | :---: | :--- | :---: |
| 1 | Breast Neoplasms | 5.817 | Lymphoma | 4.495 |
| 2 | Neoplasms | 4.956 | Multiple myeloma | 2.141 |
| 3 | Obesity | 4.813 | Astrocytoma | 1.459 |
| 4 | Diabetes Mellitus, Type 2 | 3.255 | Glioblastoma | 1.283 |
| 5 | Diabetes Mellitus | 3.016 | Squamous cell carcinoma of head and neck | 1.079 |
| 6 | Motor Activity | 2.870 | Burkitt lymphoma | 725 |
| 7 | Pain | 2.673 | Cystic fibrosis | 700 |
| 8 | Anxiety Disorders | 2.283 | Motor neuron disease | 597 |
| 9 | Stroke | 1.939 | Neuroblastoma | 524 |
| 10 | COVID-19 | 1.796 | Primary myelofibrosis | 452 |

</details>

<details> <summary><b>Deutschland – Top 10 Conditions & Rare Diseases</b></summary>

| Rang | Top 10 Conditions (MeSH Term) | Studien | Top 10 Rare Diseases | Studien |
| :--- | :--- | :---: | :--- | :---: |
| 1 | Diabetes Mellitus, Type 2 | 751 | Lymphoma | 513 |
| 2 | Breast Neoplasms | 635 | Multiple myeloma | 291 |
| 3 | Neoplasms | 581 | Cystic fibrosis | 145 |
| 4 | Diabetes Mellitus | 508 | Astrocytoma | 139 |
| 5 | Obesity | 339 | Hemophilia A | 134 |
| 6 | Stroke | 336 | Glioblastoma | 126 |
| 7 | Motor Activity | 223 | Pulmonary arterial hypertension | 119 |
| 8 | COVID-19 | 218 | Motor neuron disease | 117 |
| 9 | Pain | 190 | Squamous cell carcinoma of head and neck | 111 |
| 10 | Anxiety Disorders | 133 | Bronchiolitis obliterans | 80 |

</details>

<details> <summary><b>🌍 Rest der Welt – Top 10 Conditions & Rare Diseases</b></summary>

| Rang | Top 10 Conditions (MeSH Term) | Studien | Top 10 Rare Diseases | Studien |
| :--- | :--- | :---: | :--- | :---: |
| 1 | Breast Neoplasms | 7.341 | Lymphoma | 4.085 |
| 2 | Diabetes Mellitus, Type 2 | 6.245 | Multiple myeloma | 1.626 |
| 3 | Motor Activity | 6.073 | Tuberculosis | 1.295 |
| 4 | Neoplasms | 5.876 | Malaria | 1.181 |
| 5 | Pain | 5.752 | Squamous cell carcinoma of head and neck | 1.024 |
| 6 | Obesity | 5.735 | Cystic fibrosis | 885 |
| 7 | COVID-19 | 5.428 | Astrocytoma | 840 |
| 8 | Stroke | 5.322 | Motor neuron disease | 787 |
| 9 | Diabetes Mellitus | 4.495 | Glioblastoma | 759 |
| 10 | Anxiety Disorders | 4.394 | Vasculitis | 612 |

</details>

---

### 2️⃣ Studien nach Jahrzehnten (Gesamt vs. Orphan-Anteil)
<details> <summary><b>(Gesamt vs. Orphan-Anteil) </b></summary>
<img width="4400" height="1805" alt="ORPHAN2" src="https://github.com/user-attachments/assets/3c1ca8c9-47de-4a95-a0f9-7a1864c5301f" />

</details>

| Jahrzehnt | Orphan-Studien | Nicht-Orphan-Studien | Orphan-Anteil (%) |
| :---: | :---: | :---: | :---: |
| 1950er | 0 | 710 | 0,00 % |
| 1960er | 9 | 3.048 | 0,29 % |
| 1970er | 401 | 21.046 | 1,87 % |
| 1980er | 624 | 74.817 | 0,83 % |
| **1990er** | **36.262** | **1.696.195** | **2,09 % (Höchstwert)** |
| 2000er | 153.599 | 11.174.510 | 1,36 % |
| 2010er | 206.258 | 21.600.349 | 0,95 % |
| 2020er | 178.168 | 24.506.897 | 0,72 % |
| 2030er\* | 0 | 417 | 0,00 % |

*\*Hinweis: Die 2030er enthalten erst 417 geplante Einträge.*

---

### 3️⃣ Führende Study Sites nach Indikation

#### Anxiety Disorders

| Rang | Land | Study Site | Anzahl Studien |
| :---: | :--- | :--- | :---: |
| 1 | United States | Massachusetts General Hospital | 14 |
| 2 | United States | Baylor College of Medicine | 13 |
| 3 | China | Shanghai Mental Health Center | 11 |
| 4 | United States | Stanford University | 9 |
| 5 | United States | Brown University | 6 |

#### COVID-19

| Rang | Land | Study Site | Anzahl Studien |
| :---: | :--- | :--- | :---: |
| 1 | United States | National Institutes of Health Clinical Center | 11 |
| 2 | United States | M D Anderson Cancer Center | 10 |
| 3 | United States | Brigham and Women's Hospital | 8 |
| 4 | France | Chu Amiens | 8 |
| 5 | United States | Massachusetts General Hospital | 6 |

#### Obesity

| Rang | Land | Study Site | Anzahl Studien |
| :---: | :--- | :--- | :---: |
| 1 | China | The Second Affiliated Hospital of Nanjing Medical University | 23 |
| 2 | United States | Pennington Biomedical Research Center | 21 |
| 3 | Norway | St. Olavs University Hospital | 21 |
| 4 | United States | Consano Clinical Research, LLC | 20 |
| 5 | United States | Diablo Clinical Research, Inc. | 20 |

#### Malaria

| Rang | Land | Study Site | Anzahl Studien |
| :---: | :--- | :--- | :---: |
| 1 | United States | National Institutes of Health Clinical Center | 4 |
| 2 | Ethiopia | Arba Minch General Hospital | 2 |
| 3 | United Kingdom | CCVTM, University of Oxford, Churchill Hospital | 2 |
| 4 | Malawi | College of Medicine, University of Malawi | 2 |
| 5 | Brazil | Dr Marcus Lacerda | 2 |
---

### 4️⃣ Top-Conditions nach Weltregion

| Land | Top 1 | Top 2 | Top 3 |
| :--- | :--- | :--- | :--- |
| **Australia** | Multiple Myeloma (86) | Melanoma (79) | Lymphoma, Non-Hodgkin (59) |
| **Brazil** | Obesity (45) | Multiple Myeloma (44) | Diabetes Mellitus, Type 2 (39) |
| **Canada** | Obesity (127) | Motor Activity (117) | Diabetes Mellitus, Type 2 (95) |
| **Germany** | Heart Failure (103) | Obesity (101) | Multiple Myeloma (95) |
| **Taiwan** | Stroke (53) | Obesity (43) | Renal Insufficiency, Chronic (32) |

---
#### Top-Sponsoren und ihre Top 3 Indikationen je Weltregion
<details> <summary><b> Top-Sponsoren  </b></summary>
  
| **Land** | **Sponsor** | **Top 3 Indikationen (Anzahl Studien)** |
| :--- | :--- | :--- |
| **Australia** | **AstraZeneca** | Multiple Myeloma (5), Lymphoma, B-Cell (4), Lymphoma, Follicular (4) |
| **Australia** | **Merck Sharp & Dohme LLC** | Parkinson Disease 4, Autosomal Dominant Lewy Body (23), Lymphoma, Large B-Cell, Diffuse (4), Melanoma (4) |
| **Australia** | **Novartis Pharmaceuticals** | Glomerulonephritis, IGA (7), Multiple Sclerosis (5), Glomerulonephritis (4) |
| **Brazil** | **AstraZeneca** | Diabetes Mellitus, Type 2 (5), Renal Insufficiency, Chronic (5), Heart Failure (4) |
| **Brazil** | **Merck Sharp & Dohme LLC** | Parkinson Disease 4, Autosomal Dominant Lewy Body (20), Leukemia, Lymphocytic, Chronic, B-Cell (4), Lymphoma, Large B-Cell, Diffuse (4) |
| **Brazil** | **Novartis Pharmaceuticals** | Glomerulonephritis, IGA (5), Anemia, Sickle Cell (4), Glomerulonephritis (4) |
| **Canada** | **AstraZeneca** | Diabetes Mellitus, Type 2 (5), Lupus Erythematosus, Systemic (5), Renal Insufficiency, Chronic (5) |
| **Canada** | **Merck Sharp & Dohme LLC** | Parkinson Disease 4, Autosomal Dominant Lewy Body (29), Lymphoma, Large B-Cell, Diffuse (4), Leukemia, Lymphocytic, Chronic, B-Cell (3) |
| **Canada** | **Novartis Pharmaceuticals** | Multiple Sclerosis (5), Chronic Urticaria (4), Glomerulonephritis (4) |
| **Germany** | **AstraZeneca** | Lupus Erythematosus, Systemic (9), Heart Failure (7), Diabetes Mellitus, Type 2 (6) |
| **Germany** | **Novartis Pharmaceuticals** | Chronic Urticaria (6), Leukemia, Myelogenous, Chronic, BCR-ABL Positive (6), Multiple Sclerosis (6) |
| **Germany** | **Eli Lilly and Company** | Obesity (18), Overweight (16), Diabetes Mellitus, Type 2 (8) |
| **Taiwan** | **AstraZeneca** | Diabetes Mellitus, Type 2 (6), Renal Insufficiency, Chronic (6), Lupus Erythematosus, Systemic (5) |
| **Taiwan** | **Merck Sharp & Dohme LLC** | Parkinson Disease 4, Autosomal Dominant Lewy Body (22), Leukemia, Lymphocytic, Chronic, B-Cell (3), Hypercholesterolemia (2) |
| **Taiwan** | **AbbVie** | Colitis, Ulcerative (7), Crohn Disease (7), Leukemia, Lymphocytic, Chronic, B-Cell (4) |
</details>
  
---
  
### 5️⃣ Top 10 Sponsoren weltweit (nach Anzahl Studien)
<details> <summary>Top Sponsoren<b> </b></summary>
<img width="836" height="701" alt="Sponsoren" src="https://github.com/user-attachments/assets/aba0408c-5d37-4d63-8fd3-c0baae2fd962" />

</details>

| Rang | Sponsor | Studien |
| :---: | :--- | :---: |
| 1 | **AstraZeneca** | **485** |
| 2 | **Novartis Pharmaceuticals** | **334** |
| 3 | **Pfizer** | **225** |
| 4 | **AbbVie** | **224** |
| 5 | **Merck Sharp & Dohme LLC** | **217** |
| 6 | Eli Lilly and Company | 215 |
| 7 | Hoffmann-La Roche | 195 |
| 8 | Bristol-Myers Squibb | 180 |
| 9 | Janssen Research & Development, LLC | 160 |
| 10 | GlaxoSmithKline | 148 |

---

### 6️⃣ Stärkstes Wachstum der letzten 5 Jahre (2021 vs. 2026)


| Rang | Sponsor | Studien 2021 | Studien 2026 | Absolutes Wachstum | Wachstum (%) |
| :---: | :--- | :---: | :---: | :---: | :---: |
| 1 | Eli Lilly and Company | 39 | 80 | +41 | +105,1 % |
| 2 | Novo Nordisk A/S | 53 | 82 | +29 | +54,7 % |
| 3 | Sichuan Baili Pharmaceutical Co., Ltd. | 8 | 31 | +23 | +287,5 % |
| 4 | Regeneron Pharmaceuticals | 20 | 39 | +19 | +95,0 % |
| 5 | Bristol-Myers Squibb | 37 | 47 | +10 | +27,0 % |
| 6 | Innovent Biologics (Suzhou) Co. Ltd. | 11 | 21 | +10 | +90,9 % |
| 7 | Colgate Palmolive | 5 | 14 | +9 | +180,0 % |
| 8 | Haisco Pharmaceutical Group Co., Ltd. | 5 | 14 | +9 | +180,0 % |
| 9 | GlaxoSmithKline | 54 | 63 | +9 | +16,7 % |
| 10 | Sinovac Biotech Co., Ltd | 7 | 14 | +7 | +100,0 % |

**Key Takeaways:**

* **Größter Treiber im Pharma-Sektor (Metabolik / Obesity):** *Eli Lilly* (Mounjaro/Zepbound) und *Novo Nordisk* (Ozempic).
* **Stärkstes regionales Wachstum:** *China-Biotech* (Plätze 3, 6, 8 und 10 im Gesamt-Ranking).

---

### 7️⃣ Wer treibt die Forschung zu seltenen Krankheiten voran?
<details> <summary>Top Sponsoren<b> </b></summary>
<img width="2101" height="1616" alt="ORPHAN" src="https://github.com/user-attachments/assets/e221343e-24e1-4050-80d9-ed24d3bf4069" />

</details>

| `AGENCY_CLASS` | Bedeutung | Anteil (%) |
| :--- | :--- | :---: |
| **`OTHER`** | Universitäten, akademische Zentren, Stiftungen, Non-Profits | **37,5 %** |
| **`INDUSTRY`** | Pharmaindustrie, Biotech, Medizintechnik | **19,6 %** |
| **`NIH`** | National Institutes of Health (USA) | **17,9 %** |
| **`OTHER_GOV`** | Nicht-US-amerikanische staatliche Einrichtungen | **11,9 %** |
| **`NETWORK`** | Kooperative Forschungsnetzwerke | **7,9 %** |
| **`FED`** | Weitere US-Bundesbehörden (z. B. VA, CDC, DoD) | **3,1 %** |
| **`INDIV`** | Einzelne Forschende | **1,6 %** |
| **`UNKNOWN`** | Nicht zugeordnet | **0,4 %** |

> **Fazit:** Akademische und staatliche Einrichtungen (`OTHER`, `NIH`, `NETWORK`, `OTHER_GOV`, `FED`) machen zusammen **78,8 %** der Rare-Disease-Studien aus – rund **4-mal mehr** als die Pharmaindustrie allein (`INDUSTRY`: 19,6 %).

---

## 🛠️ 8. Technologie-Stack

* **Data Warehouse & Marketplace:** Snowflake (`CLINICAL_TRIALS_RESEARCH_DATABASE`)
* **Transformation & Modellierung:** dbt (Star Schema), mermaid.live (ERD)
* **Abfragesprache:** SQL
* **Visualisierung & Präsentation:** Snowsight Charts & PowerPoint 

---

