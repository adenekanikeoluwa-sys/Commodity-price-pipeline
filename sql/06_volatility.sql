-- Volatility: measures month-to-month percentage price swings to identify the riskiest commodities.
-- Covers January 1960 to November 2026 in nominal US dollars.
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
monthly_returns AS (
  SELECT
    commodity,
    month,
    price,
    LAG(price) OVER (PARTITION BY commodity ORDER BY month ASC) AS prev_price,
    ((price - LAG(price) OVER (PARTITION BY commodity ORDER BY month ASC)) /
      NULLIF(LAG(price) OVER (PARTITION BY commodity ORDER BY month ASC), 0)) * 100 AS mom_pct_change
  FROM long
  WHERE price IS NOT NULL
)
SELECT
  commodity,
  COUNT(mom_pct_change) AS total_months,
  ROUND(STDDEV(mom_pct_change), 2) AS volatility_stddev_pct,
  ROUND(AVG(ABS(mom_pct_change)), 2) AS avg_monthly_swing_pct,
  ROUND(MAX(ABS(mom_pct_change)), 2) AS max_single_month_shock_pct
FROM monthly_returns
WHERE mom_pct_change IS NOT NULL
GROUP BY commodity
ORDER BY volatility_stddev_pct DESC;
