# World Commodity Price Pipeline

Loads 65 years of World Bank monthly commodity prices into Databricks and cleans them with SQL.

**Question:** How have commodity prices changed from 1960 to 2026?

**Data:** World Bank Commodity Markets, "Pink Sheet" monthly prices in nominal US dollars. January 1960 to November 2026, 803 months, 71 commodities. Licensed under CC BY 4.0.

## Pipeline

1. The raw CSV is stored in a Google Drive folder (`pink_sheet_raw`).
2. It's loaded into Databricks two ways: a Python notebook (`ingestion/load_raw_pink_sheet.py`) and a Lakeflow pipeline connected to Google Drive.
3. SQL cleaning (`sql/01_clean_pink_sheet.sql`) removes the title and units rows, converts missing-value markers to NULL, turns month codes into dates, and renames the columns.
4. A summary query (`sql/02_decade_averages.sql`) averages prices by decade.

## Data issues handled

- Four title rows and a units row above the data
- Missing values marked `…`, `...`, and `#VALUE!`
- Column names with spaces, commas, and `**` footnote markers

## Notes

Prices are nominal US dollars and aren't adjusted for inflation.

## Tools

Databricks (SQL Warehouse, Unity Catalog, Lakeflow), SQL, Python, Google Drive
