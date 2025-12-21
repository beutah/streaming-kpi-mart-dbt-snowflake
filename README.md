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

From the project root:

```bash
dbt debug
dbt build --select staging
dbt build --select mart_exec_kpi_daily

