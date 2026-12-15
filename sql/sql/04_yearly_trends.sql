-- Average price of each commodity per year (long format, ready for a line chart).
-- 2026 covers January to November only.
WITH wide AS (
  SELECT
    month,
    from_json(to_json(struct(*)), 'map<string,string>') AS prices
  FROM workspace.aidforanaysis.pink_sheet_clean
),
long AS (
  SELECT
    YEAR(month) AS year,
    k AS commodity,
    try_cast(v AS DOUBLE) AS price
  FROM wide
  LATERAL VIEW explode(prices) AS k, v
  WHERE k <> 'month'
)
SELECT
  year,
  commodity,
  ROUND(AVG(price), 2) AS avg_price
FROM long
WHERE price IS NOT NULL
GROUP BY year, commodity
ORDER BY commodity, year;

