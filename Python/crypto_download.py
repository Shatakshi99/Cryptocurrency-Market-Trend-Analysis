
import yfinance as yf
import pandas as pd
import os

# Create Dataset folder
os.makedirs("Dataset", exist_ok=True)

# Download Bitcoin data
btc = yf.download(
    "BTC-USD",
    period="3y",
    interval="1d",
    auto_adjust=False,
    progress=False
)

# Download Ethereum data
eth = yf.download(
    "ETH-USD",
    period="3y",
    interval="1d",
    auto_adjust=False,
    progress=False
)

# Save CSV files
btc.to_csv("Dataset/BTC-USD.csv")
eth.to_csv("Dataset/ETH-USD.csv")

print("Bitcoin and Ethereum datasets downloaded!")
print("Bitcoin rows:", len(btc))
print("Ethereum rows:", len(eth))


