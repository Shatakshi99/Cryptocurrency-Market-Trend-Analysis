# Cryptocurrency Market Trend Analysis

## Project Overview

Cryptocurrency Market Trend Analysis is an end-to-end Data Analytics project that analyzes and compares the historical market performance of Bitcoin and Ethereum.

The project uses Python for data cleaning and analysis, MySQL for data storage, SQL for querying and analysis, and Power BI for interactive dashboard visualization.

## Project Objectives

- Analyze historical Bitcoin and Ethereum prices.
- Compare price movements and trading volumes.
- Calculate daily returns and moving averages.
- Analyze market volatility and risk.
- Identify bullish and bearish market trends.
- Build an interactive Power BI dashboard.

## Technologies Used

- Python
- Pandas
- NumPy
- Matplotlib
- Seaborn
- MySQL
- SQL
- Power BI

## Dataset Information

- Cryptocurrencies: Bitcoin (BTC) and Ethereum (ETH)
- Data Source: Yahoo Finance
- Date Range: December 2023 to December 2026
- Total Records: 2,194

## Project Workflow

1. Data Collection: Collected historical cryptocurrency data.
2. Data Cleaning: Cleaned and prepared the data using Python.
3. Exploratory Data Analysis: Analyzed price trends, returns, and trading volumes.
4. Feature Engineering: Calculated Daily Returns, 7-Day Moving Average, and 30-Day Moving Average.
5. MySQL Integration: Stored the combined dataset in MySQL.
6. SQL Analysis: Created SQL views and performed analytical queries.
7. Python Automation: Automated the analysis, chart generation, and database updates.
8. Power BI Dashboard: Created an interactive dashboard to visualize market performance.

## Key Analysis

- Average Closing Price
- Daily Returns
- Moving Averages
- Market Volatility
- Maximum Drawdown
- Trading Volume
- Return Correlation
- Moving Average Crossovers
- Bullish and Bearish Trends

## Power BI Dashboard

The dashboard contains three pages:

1. Market Overview
2. Risk and Return
3. Trend and Volume

It includes interactive cryptocurrency slicers, KPI cards, line charts, and comparison visuals.

## How to Run the Project

### Step 1: Install Python Libraries

Open the VS Code terminal and run:

    pip install pandas numpy matplotlib sqlalchemy pymysql

### Step 2: Configure MySQL

1. Open the Python folder.
2. Create a copy of `db_config_example.py`.
3. Rename the copy to `db_config.py`.
4. Enter your own MySQL username and password.
5. Save the file.

Never upload your actual `db_config.py` file to GitHub.

### Step 3: Start MySQL

Open MySQL Workbench and connect to your local MySQL server.

### Step 4: Run the Python Project

Open the VS Code terminal and navigate to the Python folder:

    cd Python

Run:

    python run_project.py

The script connects to MySQL, checks the existing dataset, creates SQL views, executes analysis queries, generates charts, and saves results in MySQL.

### Step 5: Open Power BI

Open `Cryptocurrency_Analysis_Dashboard.pbix` and click:

Home → Refresh

## Project Outputs

The Python automation generates:

- Six analytical charts
- Key findings report
- KPI Summary table in MySQL
- Project execution log in MySQL

## Key Findings

- Ethereum showed higher historical volatility than Bitcoin in the analyzed dataset.
- Bitcoin and Ethereum daily returns showed a positive correlation.
- Both cryptocurrencies experienced significant market drawdowns.
- Trading volume and price movements were analyzed to understand market behaviour.

## Author

Shatakshi Khadgaye & Srushti Mehakarkar

Aspiring Data Analyst

**Project:** Cryptocurrency Market Trend Analysis
