-- Physical site x year table. Physical site key = State Code + County Code + Site Num.
-- POC handling here: simple average of the POC-level annual means at each physical site.
-- DRAFT: confirm this matches the POC rule used in the validated run. Expected checks:
--   336 sites per year (2,016 rows total) and the annual averages in figure/05 (e.g. 2020 = 7.980).
CREATE OR REPLACE TABLE `YOUR_PROJECT.YOUR_DATASET.pm25_site_level_2020_2025` AS
SELECT
  `State Code`, `County Code`, `Site Num`,
  ANY_VALUE(Latitude)  AS Latitude,
  ANY_VALUE(Longitude) AS Longitude,
  `Year` AS Year,
  AVG(`Arithmetic Mean`)      AS site_average_pm25,
  AVG(`Observation Percent`)  AS observation_percent
FROM `YOUR_PROJECT.YOUR_DATASET.pm25_primary_candidate_2020_2025`
GROUP BY `State Code`, `County Code`, `Site Num`, `Year`;
