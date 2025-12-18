with src as (
  select * from {{ source('raw', 'playback_events_raw') }}
),

clean as (
  select
    src."event_id"                                as event_id,
    to_date(src."dt")                             as event_date,
    cast(src."started_at" as timestamp_ntz)        as started_at,

    src."user_id"                                 as user_id,
    src."market"                                  as market,
    src."title_id"                                as title_id,
    src."device"                                  as device,

    cast(src."watch_seconds" as number(10,0))      as watch_seconds,
    cast(src."watch_seconds" as number(10,0)) / 60.0 as watch_minutes,

    cast(src."completed_flag" as number(1,0))      as completed_flag

  from src
  where src."user_id" is not null
)

select * from clean
