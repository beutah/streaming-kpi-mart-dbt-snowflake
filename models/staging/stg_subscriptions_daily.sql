with src as (
  select * from {{ source('raw', 'subscriptions_daily_raw') }}
),

clean as (
  select
    to_date(src."dt")                     as snapshot_date,
    src."user_id"                         as user_id,
    src."market"                          as market,
    src."plan_id"                         as plan_id,
    src."tier"                            as tier,
    cast(src."bill_amount_usd" as number(10,2)) as bill_amount_usd,

    /* flags */
    cast(src."is_active" as number(1,0))      as is_active,
    cast(src."churn_flag" as number(1,0))     as churn_flag,
    cast(src."bill_success_flag" as number(1,0)) as bill_success_flag,

    /* dbt-friendly derived fields */
    iff(cast(src."churn_flag" as number(1,0)) = 1, 1, 0) as is_cancelled,

    /* "new" proxy: first time we see the user in this dataset */
    iff(
      row_number() over (partition by src."user_id" order by to_date(src."dt")) = 1,
      1, 0
    ) as is_new

  from src
  where src."user_id" is not null
)

select * from clean

