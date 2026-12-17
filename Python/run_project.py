"""
Crypto Market Trend Analysis:  CSV -> Python -> MySQL -> Power BI

  python run_project.py            run everything using the data already in MySQL
  python run_project.py --load     first load the CSV (see CSV_PATH in db_config.py) into MySQL, then run everything

After it finishes, open Power BI and click Home > Refresh.
"""
import argparse, datetime as dt
from pathlib import Path
import numpy as np, pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from sqlalchemy import create_engine, inspect, text, Date
from sqlalchemy.engine import URL
import db_config as cfg

BASE = Path(__file__).parent
SQL_DIR = BASE.parent / "SQL"
FIG = BASE / "output" / "figures"; FIG.mkdir(parents=True, exist_ok=True)
COL = {"Bitcoin": "#0072B2", "Ethereum": "#E69F00"}
INK, MUT, GRID = "#14284B", "#667085", "#E3E8EF"

def banner(t): print("\n" + "=" * 72 + f"\n{t}\n" + "=" * 72)

def make_engine(database=None):
    url = URL.create("mysql+pymysql", username=cfg.USER, password=cfg.PASSWORD,
        host=cfg.HOST, port=cfg.PORT, database=database)
    return create_engine(url)

# ---------------------------------------------------------------- step 1
def connect():
    banner("STEP 1: Python connects to MySQL")
    try:
        with make_engine().begin() as c:
            c.execute(text(f"CREATE DATABASE IF NOT EXISTS `{cfg.DATABASE}`"))
        engine = make_engine(cfg.DATABASE)
        with engine.connect() as c:
            version = c.execute(text("SELECT VERSION()")).scalar()
    except Exception as e:
        raise SystemExit(f"\nCould not connect to MySQL: {e}\nCheck db_config.py (user, password, database) and that MySQL is running.")
    print(f"Connected: {cfg.USER}@{cfg.HOST}:{cfg.PORT}/{cfg.DATABASE}  (MySQL {version})")
    return engine

# ---------------------------------------------------------------- step 2
def load_csv(engine, force):
    banner("STEP 2: CSV -> MySQL table")
    exists = inspect(engine).has_table(cfg.RAW_TABLE)
    if exists and not force:
        n = pd.read_sql(text(f"SELECT COUNT(*) AS n FROM `{cfg.RAW_TABLE}`"), engine)["n"][0]
        print(f"Table `{cfg.RAW_TABLE}` already exists with {n:,} rows. (use --load to reload the CSV)")
        return
    df = pd.read_csv(BASE / cfg.CSV_PATH, parse_dates=["Date"])
    df.to_sql(cfg.RAW_TABLE, engine, if_exists="replace", index=False, chunksize=500, dtype={"Date": Date()})   # real DATE column
    print(f"Loaded {len(df):,} rows from Crypto_Combined.csv into `{cfg.RAW_TABLE}`")

# ---------------------------------------------------------------- step 3
def create_views(engine):
    banner("STEP 3: SQL views (features: returns, moving averages, drawdown, index)")
    sql = (SQL_DIR / "01_create_views_mysql.sql").read_text()
    sql = sql.replace("YOUR_DATABASE", cfg.DATABASE).replace("YOUR_TABLE", cfg.RAW_TABLE)
    sql = "\n".join(l for l in sql.splitlines() if not l.strip().startswith("--"))
    raw = engine.raw_connection()
    try:
        cur = raw.cursor()
        for stmt in [s.strip() for s in sql.split(";") if s.strip()]:
            cur.execute(stmt)
        raw.commit()
    finally:
        raw.close()
    for v in ["prices", "vw_monthly", "vw_ma_crossovers", "vw_daily_returns_wide"]:
        n = pd.read_sql(text(f"SELECT COUNT(*) AS n FROM {v}"), engine)["n"][0]
        print(f"  view {v:<24} {n:>6,} rows")

# ---------------------------------------------------------------- step 4
def run_queries(engine):
    banner("STEP 4: SQL analysis (sql/02_analysis_queries_mysql.sql)")
    sql = (SQL_DIR / "02_analysis_queries_mysql.sql").read_text()
    for block in [b.strip() for b in sql.split(";") if b.strip()]:
        title = next((l[2:].strip() for l in block.splitlines() if l.startswith("--")), "Query")
        q = "\n".join(l for l in block.splitlines() if not l.strip().startswith("--"))
        if q.strip():
            print("\n" + title)
            print(pd.read_sql(text(q), engine).to_string(index=False))

# ---------------------------------------------------------------- step 5
def style(ax, title, ylabel=""):
    ax.set_title(title, loc="left", color=INK, fontsize=13, fontweight="bold")
    ax.set_ylabel(ylabel, color=MUT); ax.grid(axis="y", color=GRID); ax.set_axisbelow(True); ax.tick_params(colors=MUT)
    for s in ("top", "right"): ax.spines[s].set_visible(False)

def charts_and_summary(engine):
    banner("STEP 5: Python analysis, charts, and results written back to MySQL")
    px = pd.read_sql(text("SELECT * FROM prices"), engine, parse_dates=["date"])
    wide = pd.read_sql(text("SELECT * FROM vw_daily_returns_wide"), engine).dropna()
    rows = []
    for c, d in px.groupby("crypto"):
        r = d["daily_return"].dropna()
        rows.append(dict(crypto=c, records=len(d), avg_close=d["close"].mean(), volatility_pct=r.std(), avg_daily_return_pct=r.mean(),
                        avg_volume_b=d["volume"].mean() / 1e9, max_drawdown_pct=d["drawdown_pct"].min(),
                         win_rate_pct=(r > 0).mean() * 100, return_per_risk=r.mean() / r.std()))
    kpi = pd.DataFrame(rows).round(4)
    kpi.to_sql("kpi_summary", engine, if_exists="replace", index=False)       # Python -> MySQL
    print(kpi.to_string(index=False)); print("\nSaved table `kpi_summary` in MySQL (Power BI can load it).")

    def save(fig, name): fig.tight_layout(); fig.savefig(FIG / name, dpi=140); plt.close(fig)
    fig, ax = plt.subplots(figsize=(11, 4.5))
    for c, d in px.groupby("crypto"): ax.plot(d["date"], d["price_index"], color=COL[c], lw=1.8, label=c)
    ax.axhline(100, color=MUT, ls="--", lw=.8); ax.legend(frameon=False); style(ax, "Relative price performance (first day = 100)", "Index"); save(fig, "01_price_index.png")
    fig, ax = plt.subplots(figsize=(11, 4.5))
    for c, d in px.groupby("crypto"): ax.plot(d["date"], d["rolling_vol_30"], color=COL[c], lw=1.8, label=c)
    ax.legend(frameon=False); style(ax, "30-day rolling volatility", "%"); save(fig, "02_rolling_volatility.png")
    fig, ax = plt.subplots(figsize=(11, 4.5))
    for c, d in px.groupby("crypto"): ax.fill_between(d["date"], d["drawdown_pct"], 0, color=COL[c], alpha=.4, label=c)
    ax.legend(frameon=False); style(ax, "Drawdown from previous peak", "%"); save(fig, "03_drawdown.png")
    fig, ax = plt.subplots(figsize=(8, 4.5))
    for c, d in px.groupby("crypto"): ax.hist(d["daily_return"].dropna(), bins=60, alpha=.6, color=COL[c], label=c)
    ax.legend(frameon=False); style(ax, "Distribution of daily returns", "Days"); save(fig, "04_return_distribution.png")
    corr = wide["btc_return"].corr(wide["eth_return"])
    fig, ax = plt.subplots(figsize=(6, 5.5)); ax.scatter(wide["btc_return"], wide["eth_return"], s=8, alpha=.5, color=INK)
    m, b = np.polyfit(wide["btc_return"], wide["eth_return"], 1); xs = np.linspace(wide["btc_return"].min(), wide["btc_return"].max(), 50)
    ax.plot(xs, m * xs + b, color="#D64545"); style(ax, f"Daily returns BTC vs ETH (r = {corr:.2f})"); save(fig, "05_return_correlation.png")
    fig, axes = plt.subplots(2, 1, figsize=(11, 7), sharex=True)
    for ax, (c, d) in zip(axes, px.groupby("crypto")):
        ax.plot(d["date"], d["close"], color=COL[c], lw=1.3, label="Close"); ax.plot(d["date"], d["ma_7"], color=INK, lw=1, label="MA 7")
        ax.plot(d["date"], d["ma_30"], color="#D64545", lw=1.2, label="MA 30"); ax.legend(frameon=False, ncol=3); style(ax, f"{c}: price and moving averages", "USD")
    save(fig, "06_moving_averages.png")
    btc, eth = kpi.set_index("crypto").loc["Bitcoin"], kpi.set_index("crypto").loc["Ethereum"]
    lines = ["# Key findings (auto-generated)", "",
             f"- {len(px):,} daily records, {px['date'].min().date()} to {px['date'].max().date()}.",
             f"- Ethereum volatility {eth.volatility_pct:.2f}% vs Bitcoin {btc.volatility_pct:.2f}% ({eth.volatility_pct / btc.volatility_pct:.2f}x).",
             f"- Average daily return: Bitcoin {btc.avg_daily_return_pct:.3f}%, Ethereum {eth.avg_daily_return_pct:.3f}%.",
             f"- Correlation of daily returns: {corr:.2f}.",
             f"- Max drawdown: Bitcoin {btc.max_drawdown_pct:.1f}%, Ethereum {eth.max_drawdown_pct:.1f}%."]
    (BASE / "output" / "findings.md").write_text("\n".join(lines)); print("\n".join(lines[2:]))
    print(f"\n6 charts saved in {FIG}")
    return len(px)

# ---------------------------------------------------------------- step 6
def log_run(engine, rows):
    banner("STEP 6: Run log written to MySQL")
    with engine.begin() as c:
        c.execute(text("CREATE TABLE IF NOT EXISTS run_log (id INT AUTO_INCREMENT PRIMARY KEY, run_time DATETIME, rows_in_prices INT, status VARCHAR(30))"))
        c.execute(text("INSERT INTO run_log (run_time, rows_in_prices, status) VALUES (:t, :r, 'success')"), {"t": dt.datetime.now(), "r": rows})
    print(pd.read_sql(text("SELECT * FROM run_log ORDER BY id DESC LIMIT 3"), engine).to_string(index=False))

if __name__ == "__main__":
    ap = argparse.ArgumentParser(); ap.add_argument("--load", action="store_true", help="re-load the CSV into MySQL first")
    args = ap.parse_args()
    eng = connect(); load_csv(eng, args.load); create_views(eng); run_queries(eng)
    n = charts_and_summary(eng); log_run(eng, n)
    banner("DONE. Now open Power BI and click Home > Refresh to update the dashboard.")
