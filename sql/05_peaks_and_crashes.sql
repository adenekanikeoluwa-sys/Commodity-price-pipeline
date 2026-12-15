-- Peaks and crashes: finds the highest and lowest monthly price and date for each commodity.
-- Covers January 1960 to November 2026 in nominal US dollars, so inflation is not removed.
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
),
ranked AS (
  SELECT
    commodity,
    month,
    price,
    ROW_NUMBER() OVER (PARTITION BY commodity ORDER BY price DESC, month ASC) AS peak_rank,
    ROW_NUMBER() OVER (PARTITION BY commodity ORDER BY price ASC, month ASC) AS crash_rank
  FROM long
  WHERE price IS NOT NULL
)
SELECT
  commodity,
  MAX(CASE WHEN peak_rank = 1 THEN price END) AS peak_price,
  MAX(CASE WHEN peak_rank = 1 THEN month END) AS peak_month,
  MAX(CASE WHEN crash_rank = 1 THEN price END) AS lowest_price,
  MAX(CASE WHEN crash_rank = 1 THEN month END) AS lowest_month,
  ROUND(
    MAX(CASE WHEN peak_rank = 1 THEN price END) /
    NULLIF(MAX(CASE WHEN crash_rank = 1 THEN price END), 0),
    2
  ) AS peak_to_trough_ratio
FROM ranked
WHERE peak_rank = 1 OR crash_rank = 1
GROUP BY commodity
ORDER BY peak_to_trough_ratio DESC;
