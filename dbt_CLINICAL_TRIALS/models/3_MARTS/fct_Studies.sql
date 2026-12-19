SELECT *
FROM {{ ref ('stg_studies') }}
JOIN {{ ref ('stg_studies_core') }} USING (NCT_ID)
-- Ich habe die INTERMEDIATE Stage auch absichtlich überspringen, da ich schon die notwengide Splaten mir bei Staging ausgewählt.
-- Hier habe ich absichtlich keine JOINS mit DIM VIEWS/Tabellen gamacht um eine One Big Table am Ende zu vermeiden. 



