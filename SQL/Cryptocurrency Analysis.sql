
-- ================================================
-- PROJECT: Cryptocurrency Market Trend Analysis
-- TABLE NAME: import_data
-- ================================================


-- Query 1: Count Total Records
-- This query counts how many rows are present
-- in the cryptocurrency dataset.

SELECT COUNT(*) AS Total_Records
FROM import_data;


-- Query 2: Count Records for Each Cryptocurrency
-- This query counts how many records are available
-- for each cryptocurrency, such as Bitcoin and Ethereum.

SELECT
    Crypto,
    COUNT(*) AS Total_Records
FROM import_data
GROUP BY Crypto;


-- Query 3: Calculate Average, Maximum and Minimum Price
-- This query finds the average, highest and lowest
-- closing price of each cryptocurrency.

SELECT
    Crypto,
    ROUND(AVG(Close), 2) AS Average_Price,
    ROUND(MAX(Close), 2) AS Maximum_Price,
    ROUND(MIN(Close), 2) AS Minimum_Price
FROM import_data
GROUP BY Crypto;


-- Query 4: Calculate Daily Return and Price Volatility
-- This query calculates the average daily return
-- and price volatility for each cryptocurrency.
-- Higher volatility means greater price fluctuations.

SELECT
    Crypto,
    ROUND(AVG(Daily_Return), 4) AS Average_Daily_Return,
    ROUND(STDDEV_SAMP(Daily_Return), 4) AS Daily_Volatility
FROM import_data
GROUP BY Crypto;


-- Query 5: Analyze Trading Volume
-- This query finds the average, highest and lowest
-- trading volume for each cryptocurrency.

SELECT
    Crypto,
    ROUND(AVG(Volume), 2) AS Average_Volume,
    MAX(Volume) AS Maximum_Volume,
    MIN(Volume) AS Minimum_Volume
FROM import_data
GROUP BY Crypto;


-- Query 6: Find Top 10 Highest Bitcoin Prices
-- This query displays the 10 records with the
-- highest closing prices of Bitcoin.

SELECT
    Date,
    Crypto,
    Close
FROM import_data
WHERE Crypto = 'Bitcoin'
ORDER BY Close DESC
LIMIT 10;


-- Query 7: Find Bitcoin Prices Above 100,000
-- This query displays Bitcoin records where
-- the closing price is greater than 100,000.

SELECT
    Date,
    Crypto,
    Close
FROM import_data
WHERE Crypto = 'Bitcoin'
AND Close > 100000
ORDER BY Close DESC;


-- Query 8: Calculate Monthly Average Price
-- This query calculates the average closing price
-- of each cryptocurrency month by month.

SELECT
    Crypto,
    DATE_FORMAT(Date, '%Y-%m') AS Month,
    ROUND(AVG(Close), 2) AS Average_Monthly_Price
FROM import_data
GROUP BY Crypto, DATE_FORMAT(Date, '%Y-%m')
ORDER BY Month, Crypto;


-- Query 9: Find Monthly Highest and Lowest Prices
-- This query finds the highest and lowest closing
-- prices of each cryptocurrency for every month.

SELECT
    Crypto,
    DATE_FORMAT(Date, '%Y-%m') AS Month,
    MAX(Close) AS Highest_Price,
    MIN(Close) AS Lowest_Price
FROM import_data
GROUP BY Crypto, DATE_FORMAT(Date, '%Y-%m')
ORDER BY Month, Crypto;


-- Query 10: Find Highest Trading Volume
-- This query finds the highest trading volume
-- recorded for each cryptocurrency.

SELECT
    Crypto,
    MAX(Volume) AS Highest_Volume
FROM import_data
GROUP BY Crypto;


-- Query 11: Calculate Average Trading Volume
-- This query calculates the average trading volume
-- of each cryptocurrency.

SELECT
    Crypto,
    ROUND(AVG(Volume), 2) AS Average_Volume
FROM import_data
GROUP BY Crypto;


-- Query 12: Find Top 10 Best Performing Days
-- This query finds the 10 days with the highest
-- daily returns across all cryptocurrencies.
-- DESC displays the highest returns first.

SELECT
    Crypto,
    Date,
    Close,
    Daily_Return
FROM import_data
WHERE Daily_Return IS NOT NULL
ORDER BY Daily_Return DESC
LIMIT 10;


-- Query 13: Find Top 10 Worst Performing Days
-- This query finds the 10 days with the lowest
-- daily returns across all cryptocurrencies.
-- ASC displays the lowest returns first.

SELECT
    Crypto,
    Date,
    Close,
    Daily_Return
FROM import_data
WHERE Daily_Return IS NOT NULL
ORDER BY Daily_Return ASC
LIMIT 10;


-- Query 14: Calculate Monthly Average Daily Return
-- This query calculates the average daily return
-- of each cryptocurrency for every month.
-- It helps compare monthly return performance.

SELECT
    Crypto,
    DATE_FORMAT(Date, '%Y-%m') AS Month,
    ROUND(AVG(Daily_Return), 2) AS Average_Daily_Return
FROM import_data
GROUP BY Crypto, DATE_FORMAT(Date, '%Y-%m')
ORDER BY Month, Crypto;


-- Query 15: Rank Cryptocurrencies by Average Price
-- This query ranks cryptocurrencies based on
-- their average closing prices.
-- RANK() assigns rank 1 to the highest average price.

SELECT
    Crypto,
    ROUND(AVG(Close), 2) AS Average_Close,
    RANK() OVER (ORDER BY AVG(Close) DESC) AS Price_Rank
FROM import_data
GROUP BY Crypto;


-- Query 16: Analyze Moving Averages
-- This query displays closing prices along with
-- 7-day and 30-day moving averages.
-- These averages help identify short-term and
-- long-term price trends.

SELECT
    Crypto,
    Date,
    Close,
    MA_7,
    MA_30
FROM import_data
ORDER BY Crypto, Date;


-- ================================================
-- END OF SQL ANALYSIS
-- ================================================
