with src as (
  select * from {{ source('raw', 'marketing_spend_daily_raw') }}
),

clean as (
  select
    to_date(src."dt")                          as spend_date,
    src."market"                               as market,
    lower(src."channel")                       as channel,
    cast(src."spend_usd" as number(12,2))      as spend_usd
  from src
  where src."dt" is not null
)

select * from clean
