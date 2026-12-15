-- Biggest gainers and losers: ranks each commodity by how many times
-- its average price changed from 1960-1969 to 2020-2026.
-- Prices are nominal US dollars, so inflation is not removed.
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
period_avg AS (
  SELECT
    commodity,
    AVG(CASE WHEN YEAR(month) BETWEEN 1960 AND 1969 THEN price END) AS avg_1960s,
    AVG(CASE WHEN YEAR(month) >= 2020 THEN price END) AS avg_2020_2026
  FROM long
  GROUP BY commodity
)
SELECT
  commodity,
  ROUND(avg_1960s, 2) AS avg_1960s,
  ROUND(avg_2020_2026, 2) AS avg_2020_2026,
  ROUND(avg_2020_2026 / avg_1960s, 2) AS times_change,
  ROUND((avg_2020_2026 - avg_1960s) / avg_1960s * 100, 1) AS pct_change
FROM period_avg
WHERE avg_1960s > 0 AND avg_2020_2026 IS NOT NULL
ORDER BY times_change DESC;
