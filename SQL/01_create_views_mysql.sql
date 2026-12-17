-- ============================================================
-- MySQL 8.0+ (Workbench). Creates the 4 views Power BI will read.
-- BEFORE RUNNING: change YOUR_DATABASE and YOUR_TABLE below (2 places only, see step 1 and 2).
-- ============================================================

-- STEP 1: select your database (the schema where you imported the CSV)
USE YOUR_DATABASE;

-- STEP 2: In the SQL below, replace  YOUR_TABLE  with the name of the table you imported
--         (use Find/Replace: Ctrl+F in Workbench). Example: crypto_combined

-- Your table must have these columns (names as in the CSV): Date, Close, Adj Close, High, Low, Open, Volume, Crypto
-- (If Workbench renamed them, e.g. adj_close, change the names inside the `base` block only.)

CREATE OR REPLACE VIEW prices AS
WITH base AS (
  SELECT CAST(`Date` AS DATE) AS `date`,
         `Crypto`             AS crypto,
         `Open`               AS `open`,
         `High`               AS `high`,
         `Low`                AS `low`,
         `Close`              AS `close`,
         `Adj Close`          AS adj_close,
         `Volume`             AS volume
  FROM YOUR_TABLE
),
s1 AS (
  SELECT b.*,
         (`close` / LAG(`close`) OVER w - 1) * 100       AS daily_return,
         LN(`close` / LAG(`close`) OVER w) * 100         AS log_return,
         AVG(`close`) OVER (PARTITION BY crypto ORDER BY `date` ROWS BETWEEN 6 PRECEDING AND CURRENT ROW)  AS ma7_raw,
         COUNT(`close`) OVER (PARTITION BY crypto ORDER BY `date` ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) AS n7,
         AVG(`close`) OVER (PARTITION BY crypto ORDER BY `date` ROWS BETWEEN 29 PRECEDING AND CURRENT ROW)  AS ma30_raw,
         COUNT(`close`) OVER (PARTITION BY crypto ORDER BY `date` ROWS BETWEEN 29 PRECEDING AND CURRENT ROW) AS n30,
         `close` / FIRST_VALUE(`close`) OVER w * 100     AS price_index,
         (`close` / MAX(`close`) OVER (PARTITION BY crypto ORDER BY `date` ROWS UNBOUNDED PRECEDING) - 1) * 100 AS drawdown_pct
  FROM base b
  WINDOW w AS (PARTITION BY crypto ORDER BY `date`)
),
s2 AS (
  SELECT s1.*,
         CASE WHEN n7  = 7  THEN ma7_raw  END AS ma_7,
         CASE WHEN n30 = 30 THEN ma30_raw END AS ma_30,
         STDDEV_SAMP(daily_return) OVER (PARTITION BY crypto ORDER BY `date` ROWS BETWEEN 29 PRECEDING AND CURRENT ROW) AS vol30_raw,
         COUNT(daily_return)       OVER (PARTITION BY crypto ORDER BY `date` ROWS BETWEEN 29 PRECEDING AND CURRENT ROW) AS nr30
  FROM s1
)
SELECT `date`, crypto, `open`, `high`, `low`, `close`, adj_close, volume,
       daily_return, log_return, ma_7, ma_30,
       price_index, price_index - 100 AS cum_return_pct,
       CASE WHEN nr30 = 30 THEN vol30_raw END AS rolling_vol_30,
       drawdown_pct,
       CASE WHEN ma_7 > ma_30 THEN 'Bullish' WHEN ma_7 < ma_30 THEN 'Bearish' END AS ma_signal,
       YEAR(`date`) AS `year`, MONTH(`date`) AS `month`, DATE_FORMAT(`date`, '%Y-%m') AS `year_month`
FROM s2;

CREATE OR REPLACE VIEW vw_monthly AS
WITH m AS (
  SELECT crypto, `year_month`, AVG(`close`) AS avg_close, SUM(volume) / 1e9 AS volume_billions
  FROM prices GROUP BY crypto, `year_month`)
SELECT crypto, `year_month`, avg_close, volume_billions,
       100 * avg_close / FIRST_VALUE(avg_close) OVER (PARTITION BY crypto ORDER BY `year_month`) AS monthly_index,
       100 * (avg_close / LAG(avg_close) OVER (PARTITION BY crypto ORDER BY `year_month`) - 1)   AS mom_change_pct
FROM m;

CREATE OR REPLACE VIEW vw_ma_crossovers AS
WITH s AS (
  SELECT crypto, `date`, `close`, ma_signal,
         LAG(ma_signal) OVER (PARTITION BY crypto ORDER BY `date`) AS prev_signal
  FROM prices)
SELECT crypto, `date`, `close`,
       CASE WHEN ma_signal = 'Bullish' THEN 'Golden cross (bullish)' ELSE 'Death cross (bearish)' END AS event
FROM s
WHERE ma_signal IS NOT NULL AND prev_signal IS NOT NULL AND ma_signal <> prev_signal;

CREATE OR REPLACE VIEW vw_daily_returns_wide AS
SELECT b.`date`, b.daily_return AS btc_return, e.daily_return AS eth_return,
       b.`close` AS btc_close, e.`close` AS eth_close
FROM prices b JOIN prices e ON b.`date` = e.`date`
WHERE b.crypto = 'Bitcoin' AND e.crypto = 'Ethereum';

-- STEP 3: CHECK. Expected: 2194 rows, Bitcoin avg_close 79481.81, Ethereum 2767.70, volatility 2.53 / 3.53
SELECT crypto, COUNT(*) AS records, ROUND(AVG(`close`),2) AS avg_close,
       ROUND(STDDEV_SAMP(daily_return),2) AS volatility_pct, ROUND(MIN(drawdown_pct),2) AS max_drawdown_pct
FROM prices GROUP BY crypto;
