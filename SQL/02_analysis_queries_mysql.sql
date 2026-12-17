-- Q1. KPI summary per coin (volatility, return, risk, drawdown)
SELECT crypto, COUNT(*) AS records, ROUND(AVG(`close`),2) AS avg_close,
       ROUND(STDDEV_SAMP(daily_return),2) AS volatility_pct, ROUND(AVG(daily_return),4) AS avg_daily_return_pct,
       ROUND(AVG(volume)/1e9,2) AS avg_volume_b, ROUND(MIN(drawdown_pct),2) AS max_drawdown_pct,
       ROUND(100*SUM(daily_return>0)/COUNT(daily_return),2) AS win_rate_pct,
       ROUND(AVG(daily_return)/STDDEV_SAMP(daily_return),4) AS return_per_risk
FROM prices GROUP BY crypto;

-- Q2. Top 5 best and worst days per coin
SELECT * FROM (
  SELECT crypto, `date`, ROUND(daily_return,2) AS daily_return_pct, 'Best' AS type,
         ROW_NUMBER() OVER (PARTITION BY crypto ORDER BY daily_return DESC) AS rk
  FROM prices WHERE daily_return IS NOT NULL) a WHERE rk <= 5
UNION ALL
SELECT * FROM (
  SELECT crypto, `date`, ROUND(daily_return,2), 'Worst',
         ROW_NUMBER() OVER (PARTITION BY crypto ORDER BY daily_return ASC) AS rk
  FROM prices WHERE daily_return IS NOT NULL) b WHERE rk <= 5
ORDER BY crypto, type, rk;

-- Q3. Correlation of Bitcoin and Ethereum daily returns
SELECT ROUND((COUNT(*)*SUM(btc_return*eth_return) - SUM(btc_return)*SUM(eth_return)) /
       (SQRT(COUNT(*)*SUM(btc_return*btc_return) - SUM(btc_return)*SUM(btc_return)) *
        SQRT(COUNT(*)*SUM(eth_return*eth_return) - SUM(eth_return)*SUM(eth_return))), 3) AS correlation
FROM vw_daily_returns_wide WHERE btc_return IS NOT NULL AND eth_return IS NOT NULL;

-- Q4. Maximum drawdown and the date it happened
SELECT crypto, `date`, ROUND(drawdown_pct,2) AS max_drawdown_pct FROM (
  SELECT crypto, `date`, drawdown_pct, ROW_NUMBER() OVER (PARTITION BY crypto ORDER BY drawdown_pct ASC) AS rk FROM prices) t
WHERE rk = 1;

-- Q5. Year by year performance
SELECT crypto, `year`, COUNT(*) AS days, ROUND(AVG(`close`),2) AS avg_close, ROUND(AVG(daily_return),4) AS avg_daily_return_pct,
       ROUND(STDDEV_SAMP(daily_return),2) AS volatility_pct
FROM prices GROUP BY crypto, `year` ORDER BY crypto, `year`;

-- Q6. Do high volume days mean bigger price moves? (by volume quartile)
SELECT crypto, volume_quartile, ROUND(AVG(abs_ret),3) AS avg_abs_return_pct FROM (
  SELECT crypto, ABS(daily_return) AS abs_ret, NTILE(4) OVER (PARTITION BY crypto ORDER BY volume) AS volume_quartile
  FROM prices WHERE daily_return IS NOT NULL) q
GROUP BY crypto, volume_quartile ORDER BY crypto, volume_quartile;

-- Q7. Moving average crossovers (trend change signals)
SELECT crypto, event, COUNT(*) AS times FROM vw_ma_crossovers GROUP BY crypto, event ORDER BY crypto, event;

-- Q8. Share of days in a bullish trend (MA7 above MA30)
SELECT crypto, ROUND(100*SUM(ma_signal='Bullish')/COUNT(ma_signal),1) AS pct_days_bullish
FROM prices WHERE ma_signal IS NOT NULL GROUP BY crypto;
