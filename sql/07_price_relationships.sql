-- Price relationships: measures pairwise Pearson correlation between commodities to see which prices move together.
-- Covers January 1960 to November 2026 in nominal US dollars. Correlation shows co-movement, not causation.
WITH wide AS (
  SELECT
    month,
    from_json(to_json(struct(*)), 'map<string,string>') AS prices
  FROM workspace.aidforanaysis.pink_sheet_clean
),
long AS (
  SELECT
    month,
    k AS commodity,
    try_cast(v AS DOUBLE) AS price
  FROM wide
  LATERAL VIEW explode(prices) AS k, v
  WHERE k <> 'month'
)
SELECT
  a.commodity AS commodity_1,
  b.commodity AS commodity_2,
  COUNT(*) AS overlapping_months,
  ROUND(CORR(a.price, b.price), 3) AS correlation
FROM long a
JOIN long b
  ON a.month = b.month
  AND a.commodity < b.commodity
WHERE a.price IS NOT NULL
  AND b.price IS NOT NULL
GROUP BY a.commodity, b.commodity
HAVING COUNT(*) >= 120
ORDER BY ABS(correlation) DESC;
