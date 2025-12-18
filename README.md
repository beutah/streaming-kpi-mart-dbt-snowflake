# WBD-style Analytics Engineering (Snowflake + dbt)

This project mirrors an Analytics Engineer workflow:
RAW tables in Snowflake → dbt staging models → daily executive KPI mart.

## Stack
- Warehouse: Snowflake
- Transformation: dbt (dbt-snowflake)
- Outputs: staging views + executive KPI mart

## Data Model Overview
### Sources (Snowflake RAW)
- `raw.marketing_spend_daily_raw` (identifier: `RAW_MARKETING`)
- `raw.playback_events_raw` (identifier: `RAW_PLAYBACK`)
- `raw.subscriptions_daily_raw` (identifier: `RAW_SUBSCRIPTIONS`)

### Staging (dbt models)
- `stg_marketing_spend_daily`
- `stg_playback_events`
- `stg_subscriptions_daily`

### Mart (dbt model)
- `mart_exec_kpi_daily`

## Executive KPI Mart
`mart_exec_kpi_daily` is a daily rollup with:
- `subs_active`: distinct active subscribers
- `new_subs`: first-seen subscriber proxy
- `churned_subs`: subscribers with churn_flag = 1
- `churn_rate`: churned_subs / subs_active
- `total_watch_minutes`: total minutes watched per day
- `watching_users`: distinct users who watched
- `marketing_spend_usd`: total marketing spend per day
- `cac_proxy`: marketing_spend_usd / new_subs
- `watch_minutes_per_active_sub`: total_watch_minutes / subs_active
- `spend_per_active_sub`: marketing_spend_usd / subs_active
- `billings_usd`: sum of bill_amount_usd

## How to Run (local dbt Core)
From the project root:

```bash
dbt debug
dbt build --select staging
dbt build --select mart_exec_kpi_daily

