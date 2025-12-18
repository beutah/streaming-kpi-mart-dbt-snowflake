# 🎬 Streaming Executive KPI Mart (dbt + Snowflake)

![dbt](https://img.shields.io/badge/dbt-1.10.x-FF694B?logo=dbt&logoColor=white)
![snowflake](https://img.shields.io/badge/Snowflake-Cloud-29B5E8?logo=snowflake&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Snowflake-7F7F7F)
![Status](https://img.shields.io/badge/Status-Working%20Pipeline-2EA44F)

A **WBD-style Analytics Engineering** project: RAW tables in **Snowflake** ➜ dbt **staging models** ➜ a daily **Executive KPI mart** (subs, churn, watch time, spend, CAC-ish proxy).

---

## 🧠 What this builds

### 🧾 Sources (Snowflake RAW)
Logical source names are mapped to the actual RAW tables using `identifier:`:
- `raw.playback_events_raw` → `RAW_PLAYBACK`
- `raw.marketing_spend_daily_raw` → `RAW_MARKETING`
- `raw.subscriptions_daily_raw` → `RAW_SUBSCRIPTIONS`

### 🧱 Staging models (dbt)
- ✅ `stg_playback_events`
- ✅ `stg_marketing_spend_daily`
- ✅ `stg_subscriptions_daily`

### 📊 Executive mart (dbt)
- ⭐ `mart_exec_kpi_daily`

---

## 📈 Executive KPI Mart: `mart_exec_kpi_daily`

Daily rollup KPIs:
- 👥 **subs_active**: distinct active subscribers  
- 🆕 **new_subs**: first-seen subscriber proxy  
- 💔 **churned_subs** + **churn_rate**  
- ⏱️ **total_watch_minutes**, **watching_users**, **playback_events**  
- 💸 **marketing_spend_usd**  
- 🎯 **cac_proxy** = marketing_spend_usd / new_subs  
- 🧮 **watch_minutes_per_active_sub**  
- 🧾 **spend_per_active_sub**  
- 💰 **billings_usd**

---

## 🛠️ How to run (local dbt Core)

From the project root:

```bash
dbt debug
dbt build --select staging
dbt build --select mart_exec_kpi_daily

