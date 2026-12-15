--KPI
select
	sum(price_usd) as total_revenue,
	count(order_id) as total_orders,
	count(s.website_session_id) as total_session,
	sum(price_usd)/count(order_id) as avg_order_value,
	(sum(price_usd)-sum(cogs_usd))*100.0/ NULLIF(SUM(price_usd), 0) as profit_margin
from fact_session s
left join fact_order o on s.website_session_id = o.website_session_id 
--Monthly Revenue and MoM
with total_revenue as (
	select
		format(order_date,'yyyy-MM') as year_month,
		sum(price_usd) as revenue
	from fact_order
	group by format(order_date,'yyyy-MM')
	),
previous_month_revenue as (
	select
		year_month,
		revenue,
		lag(revenue) over(order by year_month) as pr_revenue
	from total_revenue
	)
select
	year_month,
	revenue,
	round((revenue-pr_revenue)*100.0/nullif(pr_revenue,0),2) as mom_growth_pct
from previous_month_revenue
--product performance
select
	product_name,
	sum(price_usd) as total_revenue,
	sum(price_usd)-sum(cogs_usd) as total_profit,
	count(*) as order_count
from dim_product as pr
join fact_order_item oi on oi.product_id =  pr.product_id
group by product_name
--funnel desktop
with funnel as(
		select  p.website_session_id,
				max( case
				when pageview_url in ('/home',
									  '/lander-1',
									  '/lander-2',
									  '/lander-3',
									  '/lander-4',
									  '/lander-5')
				then 1 else 0 end ) as home_page,
				max( case
				when pageview_url ='/products'
				then 1 else 0 end ) as products_page,
				max( case
				when pageview_url in ('/the-birthday-sugar-panda',
									  '/the-original-mr-fuzzy',
									  '/the-forever-love-bear',
									  '/the-hudson-river-mini-bear')
				then 1 else 0 end ) as product_detail,
				max( case
				when pageview_url ='/cart'
				then 1 else 0 end ) as cart,
				max( case
				when pageview_url ='/shipping'
				then 1 else 0 end ) as shipping,
				max( case
				when pageview_url in ('/billing','/billing-2')
				then 1 else 0 end ) as billing,
				max( case
				when pageview_url ='/thank-you-for-your-order'
				then 1 else 0 end ) as purchase
		 from fact_pageview p
		 inner join fact_session s
         on  p.website_session_id = s.website_session_id
		where s.device_type = 'desktop'
		group by p.website_session_id
),

funnel_summary as (
    select
        sum(home_page) as home_sessions,
        sum(products_page) as product_sessions,
        sum(product_detail) as product_detail_sessions,
        sum(cart) as cart_sessions,
        sum(shipping) as shipping_sessions,
        sum(billing) as billing_sessions,
        sum(purchase) as purchase_sessions
    from funnel
)
select 'home_page' as funnel_step, home_sessions as sessions
from funnel_summary
union all
select 'products_page', product_sessions
from funnel_summary
union all
select 'product_detail', product_detail_sessions
from funnel_summary
union all
select 'cart', cart_sessions
from funnel_summary
union all
select 'shipping', shipping_sessions
from funnel_summary
union all
select 'billing', billing_sessions
from funnel_summary
union all
select 'purchase', purchase_sessions
from funnel_summary;
--funnel mobile
with funnel as(
		select  p.website_session_id,
				max( case
				when pageview_url in ('/home',
									  '/lander-1',
									  '/lander-2',
									  '/lander-3',
									  '/lander-4',
									  '/lander-5')
				then 1 else 0 end ) as home_page,
				max( case
				when pageview_url ='/products'
				then 1 else 0 end ) as products_page,
				max( case
				when pageview_url in ('/the-birthday-sugar-panda',
									  '/the-original-mr-fuzzy',
									  '/the-forever-love-bear',
									  '/the-hudson-river-mini-bear')
				then 1 else 0 end ) as product_detail,
				max( case
				when pageview_url ='/cart'
				then 1 else 0 end ) as cart,
				max( case
				when pageview_url ='/shipping'
				then 1 else 0 end ) as shipping,
				max( case
				when pageview_url in ('/billing','/billing-2')
				then 1 else 0 end ) as billing,
				max( case
				when pageview_url ='/thank-you-for-your-order'
				then 1 else 0 end ) as purchase
		 from fact_pageview p
		 inner join fact_session s
         on  p.website_session_id = s.website_session_id
		where s.device_type = 'mobile'
		group by p.website_session_id
),

funnel_summary as (
    select
        sum(home_page) as home_sessions,
        sum(products_page) as product_sessions,
        sum(product_detail) as product_detail_sessions,
        sum(cart) as cart_sessions,
        sum(shipping) as shipping_sessions,
        sum(billing) as billing_sessions,
        sum(purchase) as purchase_sessions
    from funnel
)
select 'home_page' as funnel_step, home_sessions as sessions
from funnel_summary
union all
select 'products_page', product_sessions
from funnel_summary
union all
select 'product_detail', product_detail_sessions
from funnel_summary
union all
select 'cart', cart_sessions
from funnel_summary
union all
select 'shipping', shipping_sessions
from funnel_summary
union all
select 'billing', billing_sessions
from funnel_summary
union all
select 'purchase', purchase_sessions
from funnel_summary;

--Which traffic source generates the most sessions?
select 
	utm_source,
	count(*) as total_sessions
from fact_session
group by utm_source
order by total_sessions desc

--conversion rate by source
select
	utm_source,
	round(count(o.order_id)*100.0/nullif(count(s.website_session_id),0),2) as conversion_rate
from fact_session s
left join fact_order o on o.website_session_id = s.website_session_id
group by utm_source

--conversion rate by campaign
select
	utm_campaign,
	round(count(o.order_id)*100.0/nullif(count(s.website_session_id),0),2) as conversion_rate
from fact_session s
left join fact_order o on o.website_session_id = s.website_session_id
group by utm_campaign

--Which campaign generates the most sessions?
select 
	utm_campaign,
	count(*) as total_sessions
from fact_session
group by utm_campaign
order by total_sessions desc

--conversion rate by device_type
select
	device_type,
	round(count(o.order_id)*100.0/nullif(count(s.website_session_id),0),2) as conversion_rate
from fact_session s
left join fact_order o on o.website_session_id = s.website_session_id
group by device_type

--landing_page_performance_analysis

with first_pageview as (
    select
        website_session_id,
        website_pageview_id,
        pageview_date,
        pageview_url,
        row_number() over (
            partition by website_session_id
            order by pageview_date, website_pageview_id
        ) as rn
    from dbo.fact_pageview
),

landing_sessions as (
    select
        website_session_id,
        pageview_url as landing_page,
        pageview_date as landing_date
    from first_pageview
    where rn = 1
        and pageview_url in (
			'/home',
            '/lander-1',
            '/lander-2',
            '/lander-3',
            '/lander-4',
            '/lander-5'
        )
)

select
    ls.landing_page,
    min(ls.landing_date) as launch_date,
    max(ls.landing_date) as end_date,
    count(ls.website_session_id) as total_sessions,
    count(o.order_id) as total_orders,
    round(
        count(o.order_id) *1.0
        / nullif(count(ls.website_session_id), 0),
        3
    ) as conversion_rate
from landing_sessions ls
left join dbo.fact_order o
    on ls.website_session_id = o.website_session_id
group by ls.landing_page
order by launch_date;
