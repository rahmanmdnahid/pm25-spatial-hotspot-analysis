-- 1. Raw reconciliation: annual rows should sum to 505,769.
SELECT COUNT(*) AS total_rows
FROM `YOUR_PROJECT.YOUR_DATASET.combined_raw_2020_2026`;

-- 2. Rows in the filtered PM2.5 candidate cohort (record this number in the README).
SELECT COUNT(*) AS candidate_rows
FROM `YOUR_PROJECT.YOUR_DATASET.pm25_primary_candidate_2020_2025`;

-- 3. Site-year table: expect 336 sites per year and 2,016 rows, no duplicate keys, no nulls.
SELECT Year, COUNT(*) AS site_rows,
       COUNT(DISTINCT CONCAT(CAST(`State Code` AS STRING), '|', CAST(`County Code` AS STRING), '|', CAST(`Site Num` AS STRING))) AS distinct_sites,
       COUNTIF(site_average_pm25 IS NULL) AS missing_averages,
       COUNTIF(Latitude IS NULL OR Longitude IS NULL) AS missing_coordinates
FROM `YOUR_PROJECT.YOUR_DATASET.pm25_site_level_2020_2025`
GROUP BY Year ORDER BY Year;

-- 4. Six-year summary: expect 336 rows, all with years_present = 6.
SELECT COUNT(*) AS sites, COUNTIF(years_present = 6) AS six_year_sites
FROM `YOUR_PROJECT.YOUR_DATASET.pm25_site_6yr_summary`;

-- 5. State-name table: unmapped codes must be investigated.
SELECT COUNT(*) AS total_rows,
       COUNTIF(state_name = 'REVIEW_CODE') AS unmapped_rows,
       COUNTIF(state_name = 'Puerto Rico') AS puerto_rico_rows,
       COUNT(DISTINCT state_name) AS unique_names
FROM `YOUR_PROJECT.YOUR_DATASET.pm25_state_year_dashboard_summary_named`;

-- 6. LISA cluster distribution: expect 254 / 43 / 19 / 12 / 5 (333 total).
SELECT final_cluster, COUNT(*) AS site_count
FROM `YOUR_PROJECT.YOUR_DATASET.pm25_lisa_spatial_dashboard`
GROUP BY final_cluster ORDER BY site_count DESC;

-- 7. Column list of the six-year summary (compare with the Colab export to resolve 11 vs 10 columns).
SELECT ordinal_position, column_name, data_type
FROM `YOUR_PROJECT.YOUR_DATASET.INFORMATION_SCHEMA.COLUMNS`
WHERE table_name = 'pm25_site_6yr_summary'
ORDER BY ordinal_position;
