# National PM2.5 Trends, Monitoring-Site Intelligence & Spatial Hotspot Analysis (2020–2025)

**Project status:** Complete for the primary 2020–2025 period: BigQuery data preparation, Python spatial analysis, and the Power BI dashboard. The 2026 source file is incomplete and appears only in the raw-data inventory.

![Power BI executive overview](figure/09_powerbi_executive_overview.png)

## 1. Executive summary

This project analyzes U.S. Environmental Protection Agency (EPA) Air Quality System (AQS) fine particulate matter (PM2.5) monitoring data. Annual source files are combined in Google BigQuery, aggregated to physical monitoring sites, analyzed with spatial statistics in Python, and presented in Power BI.

| Headline | Value | Meaning |
|---|---:|---|
| Raw records | 505,769 | Combined AQS annual files, 2020–2026 |
| Physical monitoring sites | 336 | Each site is present in all six primary years |
| Global Moran's I | 0.335008 | Positive spatial autocorrelation under a 300 km distance band (permutation p = 0.0001) |
| Significant LISA sites | 79 | Local patterns after FDR correction, among 333 connected sites |

Interpretation boundary: this is an exploratory environmental data analysis. Site averages and spatial clusters are not EPA regulatory design values, individual exposure estimates, health-risk estimates, or evidence of pollution sources.

## 2. Research questions

1. How did annual PM2.5 concentrations vary from 2020 through 2025?
2. How did annual variability and observation coverage change?
3. How do state/jurisdiction averages compare within the selected monitoring network?
4. Do nearby sites tend to have similar long-term PM2.5 averages?
5. Which sites show significant local High-High, Low-Low, or spatial-outlier patterns after multiple-testing correction?
6. How can the results be communicated in an interactive Power BI report?

## 3. Scope and interpretation

- Primary period: 2020–2025 (six complete years).
- 2026 data: incomplete, kept in the raw inventory and total reconciliation only.
- Geographic scope: locations represented by the selected EPA monitoring sites.
- Summaries are equal-weighted by physical site, not population-, area-, or time-weighted.
- Descriptive and spatial-association research, not causal analysis.
- No source attribution is made for wildfire, traffic, industry, weather, or demographics.
- Annual arithmetic means are descriptive statistics, **not EPA regulatory design values**.

## 4. Data source

EPA Air Quality System (AQS) annual concentration-by-monitor files, 2020–2026.

- EPA AQS: https://www.epa.gov/aqs
- AQS Data Dictionary: https://aqs.epa.gov/aqsweb/documents/AQS_Data_Dictionary.html
- AQS Data Files and Formats: https://aqs.epa.gov/aqsweb/airdata/FileFormats.html
- Pollutant standards code table: https://aqs.epa.gov/aqsweb/documents/codetables/pollutant_standards.html

## 5. Technology stack

| Tool | Role |
|---|---|
| Google BigQuery | Raw annual tables, combined table, SQL filtering, aggregation, validation |
| Python / Google Colab | Data checks, spatial weights, Moran's I, LISA, FDR correction, export |
| pandas, NumPy, PySAL (`libpysal`, `esda`), GeoPandas, statsmodels | Tabular processing and spatial statistics |
| Power BI Desktop | KPI cards, trend charts, state comparison, LISA cluster map |
| Git / GitHub | Documentation, evidence figures, version control |

## 6. Repository layout

```text
pm25-research/
├── README.md
├── LICENSE
├── requirements.txt
├── .gitignore
├── figure/                 12 evidence screenshots + FIGURE_INDEX.md
├── sql/                    SQL templates (adapt project, dataset and column types)
├── python/                 spatial-analysis template
├── data/                   sample/README only (no raw EPA files)
├── power_bi/README.md
└── docs/
    ├── methodology.md
    └── results.md
```

The SQL and Python files are templates, not byte-for-byte copies of the executed queries and notebook (see Section 14).

## 7. End-to-end workflow

1. Download the EPA annual AQS files for 2020–2026.
2. Load each year into its own BigQuery raw table.
3. Compare schemas and data types, then union the annual tables.
4. Reconcile annual row counts to the combined total (505,769).
5. Filter the PM2.5 candidate cohort using the criteria in Section 9.
6. Aggregate parameter occurrence codes (POCs) to the physical-site/year grain.
7. Build annual, state-year, and six-year site summaries.
8. Validate BigQuery outputs against Colab.
9. Export the six-year site summary to Python; build spatial weights; calculate Global Moran's I and distance-threshold sensitivity.
10. Calculate LISA, adjust local p-values (Benjamini–Hochberg), and export results.
11. Join LISA output to site identifiers and coordinates.
12. Import summary tables into Power BI and reconcile visuals against validated outputs.

## 8. BigQuery project and tables

Original environment: project `chromatic-force-517016-f5`, dataset `epa_air_quality_analytics`. Use your own project and dataset when reproducing; do not hard-code credentials.

| Annual raw table | Rows |
|---|---:|
| raw_2020 | 77,770 |
| raw_2021 | 107,019 |
| raw_2022 | 75,534 |
| raw_2023 | 82,887 |
| raw_2024 | 68,956 |
| raw_2025 | 65,709 |
| raw_2026 (incomplete) | 27,894 |
| **Total** | **505,769** |

| Analytical table | Grain / purpose |
|---|---|
| `combined_raw_2020_2026` | Combined source records |
| `pm25_primary_candidate_2020_2025` | Filtered PM2.5 records |
| `pm25_site_level_2020_2025` | Physical site × year |
| `pm25_site_6yr_summary` | One row per physical site |
| `pm25_annual_dashboard_summary` | One row per year |
| `pm25_state_year_dashboard_summary` | One row per state/jurisdiction/year |
| `pm25_state_year_dashboard_summary_named` | State-year table with readable names |
| `pm25_lisa_spatial_dashboard` | Connected-site LISA results and coordinates |

Physical site key: State Code + County Code + Site Num. POCs are not treated as separate sites.

Evidence: `figure/02_bigquery_raw_and_analytic_tables.png`, `figure/07_bigquery_analytics_dataset_tables.png`, `figure/08_bigquery_project_recent_assets.png`.

## 9. PM2.5 cohort definition

| Field | Selected value |
|---|---|
| Parameter Code | 88101 |
| Sample Duration | 24 HOUR |
| Metric Used | Daily Mean |
| Pollutant Standard | PM25 24-hour 2024 |
| Event Type | No Events or Events Included |
| Year | 2020–2025 |

These are the project's operational filters. They are not a claim that the resulting arithmetic means are regulatory design values. Re-check the pollutant-standard and event-type choices if the research objective changes.

## 10. Data quality and validation

**Raw reconciliation.** The seven annual row counts sum to the combined raw-table count of 505,769.

**Missing values.** Initial inspection found 275 missing `Arithmetic Mean` values (about 0.0544%) across all parameters. Missingness was handled field by field rather than by dropping every row with a null. The PM2.5 site-level tables have no missing averages or coordinates.

**BigQuery vs. Colab (site level).**

| Validation | BigQuery | Colab | Result |
|---|---:|---:|---|
| Total physical sites | 336 | 336 | Match |
| Missing PM2.5 averages | 0 | 0 | Match |
| Missing coordinates | 0 | 0 | Match |
| Duplicate physical sites | 0 | 0 | Match |
| Six-year coverage | 336 | 336 | Match |
| Number of columns | 11 | 10 | Investigate |

Open item: the exports differ by one column (11 vs. 10). Site counts, missing values, duplicate sites, and six-year coverage all match, but the exports should not be described as schema-identical until the extra column is identified. Evidence: `figure/03_bigquery_colab_reconciliation_evidence.png`.

## 11. Descriptive results

Annual summaries are based on 336 physical-site annual averages per year (µg/m³). They are not population-weighted national exposure estimates. The median is computed with BigQuery `APPROX_QUANTILES` (approximate) and the standard deviation is the population SD (`STDDEV_POP`). Evidence: `figure/05_bigquery_annual_summary_results.png`.

| Year | Sites | Mean | Approx. median | Population SD | Min | Max | Mean coverage |
|---|---:|---:|---:|---:|---:|---:|---:|
| 2020 | 336 | 7.980 | 7.594 | 2.359 | 2.974 | 21.739 | 88.64% |
| 2021 | 336 | 8.482 | 8.295 | 1.981 | 3.063 | 20.496 | 92.67% |
| 2022 | 336 | 7.618 | 7.423 | 1.798 | 2.590 | 16.610 | 93.59% |
| 2023 | 336 | 8.664 | 8.815 | 1.689 | 2.693 | 13.478 | 93.81% |
| 2024 | 336 | 7.478 | 7.218 | 1.877 | 2.696 | 15.670 | 92.82% |
| 2025 | 336 | 7.719 | 7.551 | 1.814 | 1.662 | 15.327 | 90.86% |

- The highest annual mean was 8.664 in 2023 and the lowest was 7.478 in 2024; the six-year average is 7.99.
- The 2025 mean rose from 7.478 to 7.719 relative to 2024.
- Between-site standard deviation fell from 2.359 (2020) to 1.689 (2023), then rose to 1.877 (2024) and eased to 1.814 (2025).
- Mean observation coverage ranged from 88.64% (2020) to 93.81% (2023).

These are descriptive comparisons. They do not explain why concentrations changed.

### State and jurisdiction comparison (2025)

Each physical site has equal weight within its state/jurisdiction. Highest 2025 averages, as shown on the Power BI State Comparison page (one decimal):

| State / jurisdiction | Average PM2.5 (µg/m³) |
|---|---:|
| California | 10.0 |
| Michigan | 9.8 |
| Alaska | 9.6 |
| Texas | 9.5 |
| New Jersey | 9.4 |

Site counts differ widely: California contributes 30 sites and Texas 7, while Michigan rests on a single site and Alaska on three. State averages are not population- or area-weighted, and small-site-count jurisdictions should not be over-interpreted. Evidence: `figure/11_powerbi_state_comparison_dashboard.png`.

## 12. Spatial analysis

### Global Moran's I

Computed on the six-year average PM2.5 of each physical site, with a 300 km distance band, row-standardized weights, and 9,999 permutations.

| Statistic | Result |
|---|---:|
| Connected sites tested | 333 |
| Isolated sites | 3 (Hawaii, North Dakota, Texas) |
| Distance threshold | 300 km |
| Global Moran's I | 0.335008 |
| Expected I | -0.003012 |
| Z-score | 13.446736 |
| Permutation p-value | 0.0001 |

Similar six-year site averages tend to occur near one another under this weights specification. This is evidence of spatial autocorrelation, not of a cause or source.

### Weights diagnostics (300 km)

- 336 total sites: 333 connected, 3 isolated.
- 7,298 directed neighbor links; mean 21.72 neighbors per site, computed across all 336 sites including the isolated ones (7,298 / 336); median 20; maximum 63.
- 16 components in the full weights graph; isolated sites count as single-site components.
- K-nearest-neighbor weights were not adopted because they can force implausibly long-distance neighbors.

### Distance-threshold sensitivity (varying sample)

| Threshold | Sites analyzed | Isolated | Components | Mean neighbors | Moran's I | Permutation p |
|---:|---:|---:|---:|---:|---:|---:|
| 200 km | 326 | 10 | 27 | 12.38 | 0.358466 | 0.0001 |
| 250 km | 329 | 7 | 22 | 16.95 | 0.357404 | 0.0001 |
| 300 km | 333 | 3 | 16 | 21.72 | 0.335008 | 0.0001 |
| 350 km | 333 | 3 | 10 | 28.11 | 0.347271 | 0.0001 |
| 400 km | 334 | 2 | 8 | 34.65 | 0.302796 | 0.0001 |

### Distance-threshold sensitivity (fixed sample of 326 sites)

| Threshold | Sites analyzed | Isolated | Components | Mean neighbors | Moran's I | Permutation p |
|---:|---:|---:|---:|---:|---:|---:|
| 200 km | 326 | 0 | 17 | 12.76 | 0.358466 | 0.0001 |
| 250 km | 326 | 0 | 14 | 17.45 | 0.357378 | 0.0001 |
| 300 km | 326 | 0 | 12 | 22.31 | 0.312478 | 0.0001 |
| 350 km | 326 | 0 | 8 | 28.82 | 0.326465 | 0.0001 |
| 400 km | 326 | 0 | 7 | 35.45 | 0.303834 | 0.0001 |

Moran's I stays positive and significant across 200–400 km in both versions (roughly 0.30–0.36). The headline 0.335008 comes from the varying-sample run at 300 km; the fixed-sample value at 300 km is 0.312478. The 300 km band is a practical working choice that connects 333 of 336 sites while limiting long-distance neighbors; it is not a uniquely optimal distance. Evidence: `figure/06_moran_distance_sensitivity_results.png`.

### Local spatial clusters (LISA)

Local Moran's I on 333 connected sites, 9,999 permutations, Benjamini–Hochberg FDR correction across the 333 local tests.

| Final classification | Sites |
|---|---:|
| Not Significant | 254 |
| Low-Low | 43 |
| High-High | 19 |
| Low-High | 12 |
| High-Low | 5 |
| **Total** | **333** |

79 sites are significant after FDR correction (43 + 19 + 12 + 5).

- High-High: high-valued site surrounded by high-valued neighbors.
- Low-Low: low-valued site surrounded by low-valued neighbors.
- High-Low / Low-High: spatial outliers.
- Not Significant: no significant local pattern after correction.

The 19 High-High sites include 18 in California and one in Indiana; they do not form a single continuous cluster. LISA identifies statistical patterns, not pollution sources. Site map: `figure/04_monitoring_site_spatial_distribution.png`.

## 13. Power BI dashboard

Summary tables from BigQuery are imported into Power BI; the raw EPA data are not loaded into the report.

![Annual trends](figure/10_powerbi_annual_trend_dashboard.png)
![State comparison](figure/11_powerbi_state_comparison_dashboard.png)
![LISA cluster map](figure/12_powerbi_lisa_cluster_map.png)

| Page | Contents |
|---|---|
| Executive overview | KPI cards (336 monitoring sites, 7.99 overall average, 8.66 highest and 7.48 lowest annual average), annual trend, state averages, cluster map, cluster distribution |
| Annual trends | Mean/median, minimum/maximum range, standard deviation, observation coverage |
| State comparison | Average PM2.5 by state (2025) and monitoring sites by state |
| Spatial hotspot analysis | LISA cluster map and cluster-distribution donut for the 333 connected sites |

The map and donut show the 333 connected sites; the three isolated sites are not part of the LISA test. The `.pbix` file is not included.

A `Site Key` joins the site summary and LISA tables (one-to-one, single direction):

```dax
Site Key =
COMBINEVALUES(
    "|",
    FORMAT([State Code], "0"),
    FORMAT([County Code], "0"),
    FORMAT([Site Num], "0")
)
```

```dax
Overall Average PM25 = AVERAGE(pm25_site_6yr_summary[six_year_average_pm25])
Total Monitoring Sites = COUNTROWS(pm25_site_6yr_summary)
Highest Annual Average = MAX(pm25_annual_dashboard_summary[average_pm25])
Lowest Annual Average = MIN(pm25_annual_dashboard_summary[average_pm25])
```

## 14. Reproducibility and evidence status

The evidence in this repository is the 12 screenshots in `figure/` plus the workflow diagram. The SQL and Python files are templates; they are not claimed to be copies of the original executed queries and notebook, so validate date parsing, column names, POC aggregation logic, and the projection/distance method against the validated outputs.

To rerun the full workflow, an analyst would also need the original Colab notebook, the exact SQL, the raw EPA files, the exported analytical CSVs, and the Power BI file. The BigQuery project is not publicly accessible. EPA source data may be revised, which can affect exact reproducibility.

Reproduction outline: download the AQS files and record the download date; load them into `raw_YYYY` tables; validate schemas and row counts; run the SQL after adapting project, dataset and column types; export the site summary; run the spatial workflow; reconcile connected/isolated counts, Moran's I, LISA categories and join keys; import summary tables into Power BI.

## 15. Data dictionary (key fields)

| Field | Meaning |
|---|---|
| State Code / County Code / Site Num | Physical-site identifier components |
| Latitude / Longitude | Monitoring-site coordinates |
| Arithmetic Mean | Source arithmetic mean |
| six_year_average_pm25 | Average of annual site averages across 2020–2025 |
| average_pm25 | Annual or state-year average in dashboard tables |
| median_pm25, annual_std_deviation | Approximate median (`APPROX_QUANTILES`) and population standard deviation (`STDDEV_POP`) of annual site averages |
| minimum_annual_pm25 / maximum_annual_pm25 | Minimum / maximum annual site average |
| monitoring_sites | Physical sites contributing |
| observation_coverage | Mean observation coverage (%) |
| local_morans_i | Local Moran statistic |
| p_value / p_value_fdr | Raw / FDR-adjusted local p-value |
| quadrant, final_cluster, significant | Local Moran quadrant, reported cluster label, significance after correction |

## 16. Limitations

1. The 336 sites are a selected cohort, not a census of all places or people.
2. Monitor counts and geographic coverage differ substantially across states.
3. Results are equal-site weighted, not population-, area-, or time-weighted.
4. 2026 is incomplete and excluded from the primary analysis.
5. Spatial results depend on the 300 km weights specification.
6. Three sites were isolated and excluded from the connected-site tests.
7. LISA involves many local tests; Benjamini–Hochberg FDR correction was applied.
8. Pollutant-standard and event-type filters are operational choices.
9. Annual arithmetic means are not regulatory design values.
10. No causal attribution or health-impact claims.
11. The 11-vs-10 column difference between BigQuery and Colab exports is unresolved.

## 17. Future work

- Resolve the BigQuery/Colab column discrepancy.
- Commit the executed notebook and exact SQL; record source-file dates, checksums, and package versions.
- Add automated data-quality tests.
- If needed, implement official regulatory design-value calculations separately.
- Add emissions, weather, population, or health data only if the research question is expanded and the limitations are addressed.

## 18. References

- Anselin, L. (1995). Local Indicators of Spatial Association—LISA. *Geographical Analysis*, 27(2), 93–115.
- Moran, P. A. P. (1950). Notes on continuous stochastic phenomena. *Biometrika*, 37(1/2), 17–23.
- Benjamini, Y. & Hochberg, Y. (1995). Controlling the false discovery rate. *Journal of the Royal Statistical Society B*, 57(1), 289–300.
- EPA AQS resources listed in Section 4.

## 19. Citation and author

National PM2.5 Trends, Monitoring-Site Intelligence & Spatial Hotspot Analysis (2020–2025). EPA AQS data analysis using Google BigQuery, Python/Google Colab, and Microsoft Power BI.

Author: Md Nahid Rahman · [Portfolio](https://mdnahidrahman.com) · [LinkedIn](https://www.linkedin.com/in/md-nahid-rahman)
Data source: U.S. Environmental Protection Agency, Air Quality System (AQS)
