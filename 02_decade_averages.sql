-- Average monthly price for five key commodities, by decade.
-- The 2020 row covers only 2020 to 2026. Prices are nominal US dollars.

SELECT
  FLOOR(YEAR(month) / 10) * 10 AS decade,
  ROUND(AVG(crude_oil_brent), 2) AS crude_oil_brent_usd_per_bbl,
  ROUND(AVG(gold), 2) AS gold_usd_per_troy_oz,
  ROUND(AVG(copper), 2) AS copper_usd_per_mt,
  ROUND(AVG(maize), 2) AS maize_usd_per_mt,
  ROUND(AVG(rice_thai_5), 2) AS rice_thai_5_usd_per_mt
FROM workspace.aidforanaysis.pink_sheet_clean
GROUP BY decade
ORDER BY decade;
