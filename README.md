# 🎬 Streaming Executive KPI Mart (dbt + Snowflake)

A WBD-style Analytics Engineering project: **RAW tables in Snowflake → dbt staging models → a daily Executive KPI mart**
covering **subs, churn, watch time, marketing spend, and CAC-ish proxy metrics**.

---

## 🧠 What this builds

### ✅ Data flow
**Snowflake (RAW)** → **dbt (staging)** → **dbt (mart)** → (next) **DQ + API service**

### 📦 Sources (Snowflake RAW)
Logical source names mapped to physical tables via `identifier`:

- `raw.playback_events_raw` → `RAW_PLAYBACK`
- `raw.marketing_spend_daily_raw` → `RAW_MARKETING`
- `raw.subscriptions_daily_raw` → `RAW_SUBSCRIPTIONS`

### 🧱 Staging models (dbt)
- `stg_playback_events`
- `stg_marketing_spend_daily`
- `stg_subscriptions_daily`

### 📊 Executive mart (dbt)
- `mart_exec_kpi_daily`

---

## 📈 Executive KPI Mart: `mart_exec_kpi_daily`

Daily rollup KPIs:

- **subs_active**: distinct active subscribers
- **new_subs**: first-seen subscriber proxy
- **churned_subs**, **churn_rate**
- **total_watch_minutes**, **watching_users**, **playback_events**
- **marketing_spend_usd**
- **cac_proxy** = `marketing_spend_usd / new_subs`
- **watch_minutes_per_active_sub**
- **spend_per_active_sub**
- **billings_usd**

> Note: Some metrics are “proxy metrics” (e.g., CAC proxy) to simulate real-world Executive KPI reporting patterns when full attribution data is not available.

---

## 🛠️ How to run (local dbt Core)

## ✅ Data Quality API (Great Expectations + FastAPI)

### FastAPI service bootstrap
Created the FastAPI app and a `/health` endpoint to confirm the service is running.
![FastAPI health endpoint](docs/screenshots/fastapi_health_endpoint.png)


### Proof (successful DQ run)
Triggered `POST /dq/run` to validate `MART_EXEC_KPI_DAILY` and received a `run_id` with a success status.
![DQ run success](docs/screenshots/dq_run_success.png)

### Proof (expectation pass rate)
Validation summary: 13 expectations evaluated with a 100% pass rate.
![DQ run stats](docs/screenshots/dq_run_stats.png)

To make this KPI mart production-like, I added a lightweight **Data Quality service** that validates the dbt-built Snowflake mart view and stores a run report per execution.

### What it validates (KPI Mart expectations)
- `KPI_DATE` exists, is not null, and is unique (1 row/day)
- Core KPI metrics are non-negative (subs, churn, watch minutes, spend, billings, per-sub KPIs)
- `CHURN_RATE` is between 0 and 1
- `CAC_PROXY` is non-negative when populated (often null when `NEW_SUBS = 0`)

### API endpoints
- `POST /dq/run` → triggers validation and returns `{ run_id, success }`
- `GET /dq/runs/{run_id}` → fetches the stored JSON report for that run

### Run locally
Start the API:
```bash
uvicorn api.app:app --reload --port 8001

From the project root:

```bash
dbt debug
dbt build --select staging
dbt build --select mart_exec_kpi_daily

