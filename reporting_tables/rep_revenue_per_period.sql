with revenue as (
  select * 
  from river-daylight-479220-t7.staging_db.stg_rental 
)

, payments as (
  select *
  from river-daylight-479220-t7.staging_db.stg_payment

)

, reporting_dates as (
  select * 
  from river-daylight-479220-t7.reporting_db.reporting_periods_table
  where reporting_period in ('Day', 'Month', 'Year') 
)

, rep_revenue_per_period as (
  select
    'Day' as reporting_period
    , date_trunc(revenue.rental_date, day) as reporting_date
    , sum(payments.payment_amount) as total_revenue
  from revenue
  left join payments
    on payments.rental_id = revenue.rental_id
  group by 1,2
union all
  select 
    'Month' as reporting_period
    , date_trunc(revenue.rental_date, month) as reporting_date
    , sum(payments.payment_amount) as total_revenue
  from revenue
  left join payments
    on payments.rental_id = revenue.rental_id
  group by 1,2
union all
  select 
    'Year' as reporting_period
    , date_trunc(revenue.rental_date, year) as reporting_date
    , sum(payments.payment_amount) as total_revenue
  from revenue
   left join payments
    on payments.rental_id = revenue.rental_id
  group by 1,2
)

, final as (
  select 
    reporting_dates.reporting_period
    , reporting_dates.reporting_date
    , coalesce(rep_revenue_per_period.total_revenue,0) as total_revenue
  from reporting_dates
  left join rep_revenue_per_period
  on reporting_dates.reporting_period = rep_revenue_per_period.reporting_period
  and reporting_dates.reporting_date = rep_revenue_per_period.reporting_date
  where reporting_dates.reporting_period = 'Day'
  union all
  select 
  reporting_dates.reporting_period
    , reporting_dates.reporting_date
    , coalesce(rep_revenue_per_period.total_revenue,0) as total_revenue
  from reporting_dates
  left join rep_revenue_per_period
  on reporting_dates.reporting_period = rep_revenue_per_period.reporting_period
  and reporting_dates.reporting_date = rep_revenue_per_period.reporting_date
  where reporting_dates.reporting_period = 'Month'
  union all
  select 
  reporting_dates.reporting_period
    , reporting_dates.reporting_date
    , coalesce(rep_revenue_per_period.total_revenue,0) as total_revenue
  from reporting_dates
  left join rep_revenue_per_period
  on reporting_dates.reporting_period = rep_revenue_per_period.reporting_period
  and reporting_dates.reporting_date = rep_revenue_per_period.reporting_date
  where reporting_dates.reporting_period = 'Year'
)

select * from final
