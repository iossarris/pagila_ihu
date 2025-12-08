with revenue as (
  select * 
  from river-daylight-479220-t7.staging_db.stg_rental 
)

, customers as (
  select * 
  from river-daylight-479220-t7.staging_db.stg_customer
)

, reporting_dates as (
  select * 
  from river-daylight-479220-t7.reporting_db.reporting_periods_table
  where reporting_period in ('Day', 'Month', 'Year') 
)

, rep_revenue_per_customer_and_period as (
  select
    'Day' as reporting_period
    , date_trunc(revenue.rental_date, day) as reporting_date
    , customers.customer_id
    , count(*) as total_revenue
  from revenue
  left join customers on revenue.customer_id = customers.customer_id
  group by 1,2,3
union all
  select 
    'Month' as reporting_period
    , date_trunc(revenue.rental_date, month) as reporting_date
    , customers.customer_id
    , count(*) as total_revenue
  from revenue
  left join customers on revenue.customer_id = customers.customer_id
  group by 1,2,3
union all
  select 
    'Year' as reporting_period
    , date_trunc(revenue.rental_date, year) as reporting_date
    , customers.customer_id
    , count(*) as total_revenue
  from revenue
  left join customers on revenue.customer_id = customers.customer_id
  group by 1,2,3
)

, final as (
  select 
    reporting_dates.reporting_period
    , reporting_dates.reporting_date
    , rep_revenue_per_customer_and_period.customer_id
    , rep_revenue_per_customer_and_period.total_revenue
  from reporting_dates
  inner join rep_revenue_per_customer_and_period
  on reporting_dates.reporting_period = rep_revenue_per_customer_and_period.reporting_period
  and reporting_dates.reporting_date = rep_revenue_per_customer_and_period.reporting_date
  where reporting_dates.reporting_period = 'Day'
  union all
  select 
  reporting_dates.reporting_period
    , reporting_dates.reporting_date
    , rep_revenue_per_customer_and_period.customer_id
    , rep_revenue_per_customer_and_period.total_revenue
  from reporting_dates
  inner join rep_revenue_per_customer_and_period
  on reporting_dates.reporting_period = rep_revenue_per_customer_and_period.reporting_period
  and reporting_dates.reporting_date = rep_revenue_per_customer_and_period.reporting_date
  where reporting_dates.reporting_period = 'Month'
  union all
  select 
  reporting_dates.reporting_period
    , reporting_dates.reporting_date
    , rep_revenue_per_customer_and_period.customer_id
    , rep_revenue_per_customer_and_period.total_revenue
  from reporting_dates
  inner join rep_revenue_per_customer_and_period
  on reporting_dates.reporting_period = rep_revenue_per_customer_and_period.reporting_period
  and reporting_dates.reporting_date = rep_revenue_per_customer_and_period.reporting_date
  where reporting_dates.reporting_period = 'Year'
)

select * from final