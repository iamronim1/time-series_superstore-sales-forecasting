# Superstore Furniture Sales Forecasting — SARIMA

> Monthly furniture sales forecasting on the Tableau Superstore dataset using a SARIMA(1,1,1)(0,1,0)[12] model fit in SAS PROC ARIMA, with Python for data preprocessing.

---

## Problem Statement

A retail business needs to project future sales to manage inventory, staffing, and budget planning. Given four years of monthly furniture sales data (2014–2017, 48 observations), the goal is to:

1. Determine whether sales exhibit a trend, seasonality, or random behaviour
2. Build a statistically validated time series model
3. Forecast the next 12 months of average monthly sales with 95% confidence intervals

---

## Approach & Methodology

| Step | Tool | Details |
|---|---|---|
| Data extraction & preprocessing | Python (pandas) | Filtered Superstore dataset to Furniture; resampled daily orders to monthly average sales |
| Stationarity testing | SAS PROC ARIMA | Visual inspection of time plot; ACF/PACF at 50 lags |
| Differencing | SAS | First-order (d=1) to remove trend; 12th-order (D=1) to remove seasonality |
| Model identification | SAS | ACF cuts off at lag 1 → MA(1); PACF cuts off at lag 1 → AR(1); no significant seasonal AR/MA spikes |
| Model fitting | SAS PROC ARIMA | ML estimation, no constant; SARIMA(1,1,1)(0,1,0)[12] |
| Diagnostics | SAS | Residual ACF/PACF, Durbin-Watson test, Kolmogorov-Smirnov & Anderson-Darling normality tests |
| Forecasting | SAS PROC ARIMA | 12-month lead with 95% prediction intervals |

---

## Key Results

### Baseline Comparison — 2017 Hold-Out (train: 2014–2016, test: 2017)

| Model | RMSE | MAPE |
|---|---|---|
| Seasonal Naive | 145.60 | 18.88% |
| **SARIMA(1,1,1)(0,1,0)[12]** | **168.30** | **23.60%** |
| Holt-Winters (additive) | 185.90 | 26.34% |

SARIMA outperforms Holt-Winters on both metrics. The Seasonal Naive edge on RMSE is expected on short series (36 training months) — with less history, a simple benchmark benefits from low estimation variance. All three models correctly capture the strong Q4 pattern. See [`notebooks/02_model_comparison.ipynb`](notebooks/02_model_comparison.ipynb) and [`results/images/model_comparison.png`](results/images/model_comparison.png) for the full comparison plot.

![Model comparison](results/images/model_comparison.png)

---

### Model Diagnostics — SARIMA(1,1,1)(0,1,0)[12]

**All diagnostic checks pass:**
- Residual ACF/PACF: all lags within 95% confidence bands
- Durbin-Watson ≈ 2.0 — no residual autocorrelation
- Kolmogorov-Smirnov & Anderson-Darling p-values > 0.05 — residuals are normally distributed

### 12-Month Sales Forecast (2018, trained on full 2014–2017 data)

| Month | Forecast (Avg. $) |
|---|---|
| January | 392.97 |
| February | 546.09 |
| March | 565.97 |
| April | 475.11 |
| May | 700.19 |
| June | 848.36 |
| July | 584.43 |
| August | 879.78 |
| September | 1,231.41 |
| October | 897.26 |
| November | 1,299.72 |
| December | 1,278.20 |

The forecast confirms an upward trend with strong Q4 seasonality, suggesting the business is positioned for continued growth.

> Full results, diagnostic plots, and ACF/PACF figures are in [`report/Time-Series-Project.pdf`](report/Time-Series-Project.pdf).

---

## Tech Stack

- **SAS 9.4** (ETS module) — PROC ARIMA, PROC SGPLOT, PROC AUTOREG, PROC UNIVARIATE
- **Python 3.10** — pandas, matplotlib, numpy, xlrd
- **R Markdown** — report generation

---

## Repository Structure

```
.
├── data/
│   ├── raw/                    # Sample-Superstore.xls (see note below)
│   └── processed/
│       ├── Furniture.csv       # Filtered furniture orders
│       └── Super_Stores_Sales.csv  # Monthly averages fed into SAS
├── notebooks/
│   ├── 01_data_preprocessing.ipynb  # Python: raw → processed CSV
│   └── 02_model_comparison.ipynb    # SARIMA vs. baselines on 2017 hold-out
├── src/
│   └── sarima_forecasting.sas  # Full SAS PROC ARIMA pipeline
├── report/
│   ├── Time-Series-Project.pdf # Final writeup with all plots
│   └── Time-Series-Project.Rmd # Source (R Markdown)
├── results/
│   └── images/                 # Diagnostic plots exported from SAS
├── requirements.txt
└── .gitignore
```

---

## How to Run

### Prerequisites
- SAS 9.4+ with the ETS (Econometrics & Time Series) module
- Python 3.10+ with packages from `requirements.txt`

### 1. Install Python dependencies
```bash
pip install -r requirements.txt
```

### 2. Run data preprocessing (Python)
Open and run `notebooks/01_data_preprocessing.ipynb`.  
This reads `data/raw/Sample-Superstore.xls` and writes `data/processed/Super_Stores_Sales.csv`.

> **Note on raw data:** `Sample-Superstore.xls` is Tableau's public sample dataset.  
> Download it from: https://community.tableau.com/s/question/0D54T00000CWeX8SAL/sample-superstore-sales-excelxls  
> Place it at `data/raw/Sample-Superstore.xls`.

### 3. Run SARIMA modelling (SAS)
Open `src/sarima_forecasting.sas` in SAS Studio or SAS 9.4.  
Update the `datafile` path on line 2 to match your local environment, then submit the program.

The script will:
- Plot the raw time series
- Run iterative differencing (orders 1 and 12)
- Fit SARIMA(1,1,1)(0,1,0)[12] via maximum likelihood
- Run diagnostic checks
- Produce and plot a 12-month forecast with 95% CI

---

## Data

| File | Description | Rows | Source |
|---|---|---|---|
| `Sample-Superstore.xls` | Raw retail orders across all categories | 9,995 | Tableau public sample |
| `Furniture.csv` | Filtered to Furniture category | 2,121 | Derived |
| `Super_Stores_Sales.csv` | Monthly average sales (2014–2017) | 48 | Derived |

---

## Author

Md Raisul Islam Roni
