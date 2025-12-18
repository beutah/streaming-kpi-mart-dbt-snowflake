
with subs as (
  select
    snapshot_date as kpi_date,
    count(distinct case when is_active = 1 then user_id end) as subs_active,
    count(distinct case when is_new = 1 then user_id end) as new_subs,
    count(distinct case when churn_flag = 1 then user_id end) as churned_subs,
    sum(bill_amount_usd) as billings_usd
  from {{ ref('stg_subscriptions_daily') }}
  group by 1
),

watch as (
  select
    event_date as kpi_date,
    sum(watch_minutes) as total_watch_minutes,
    count(distinct user_id) as watching_users,
    count(*) as playback_events
  from {{ ref('stg_playback_events') }}
  group by 1
),

spend as (
  select
    spend_date as kpi_date,
    sum(spend_usd) as marketing_spend_usd
  from {{ ref('stg_marketing_spend_daily') }}
  group by 1
),

dates as (
  select kpi_date from subs
  union
  select kpi_date from watch
  union
  select kpi_date from spend
),

final as (
  select
    d.kpi_date,

    coalesce(s.subs_active, 0) as subs_active,
    coalesce(s.new_subs, 0) as new_subs,
    coalesce(s.churned_subs, 0) as churned_subs,

    /* simple daily churn proxy */
    coalesce(s.churned_subs, 0) / nullif(coalesce(s.subs_active, 0), 0) as churn_rate,

    coalesce(w.total_watch_minutes, 0) as total_watch_minutes,
    coalesce(w.watching_users, 0) as watching_users,
    coalesce(w.playback_events, 0) as playback_events,

    coalesce(sp.marketing_spend_usd, 0) as marketing_spend_usd,

    /* CAC-ish proxy */
    coalesce(sp.marketing_spend_usd, 0) / nullif(coalesce(s.new_subs, 0), 0) as cac_proxy,

    coalesce(s.billings_usd, 0) as billings_usd,

    /* executive efficiency ratios */
    coalesce(w.total_watch_minutes, 0) / nullif(coalesce(s.subs_active, 0), 0) as watch_minutes_per_active_sub,
    coalesce(sp.marketing_spend_usd, 0) / nullif(coalesce(s.subs_active, 0), 0) as spend_per_active_sub

  from dates d
  left join subs s on d.kpi_date = s.kpi_date
  left join watch w on d.kpi_date = w.kpi_date
  left join spend sp on d.kpi_date = sp.kpi_date
)

select * from final
