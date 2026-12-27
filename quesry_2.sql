use tata1mg_db;
-- # 1. total oders, deliverd orders, revenue and aov of oct 2026
-- select count(order_id) from orders
-- where year(order_datetime)=2026 and month(order_datetime)=10;

-- select count(order_id) from orders where order_status="Delivered"
-- and  year(order_datetime)=2026 and month(order_datetime)=10;

-- select sum(order_value) from orders where order_status="Delivered"
-- and  year(order_datetime)=2026 and month(order_datetime)=10;

-- select round(sum(order_value)/count(order_id),2) from orders
-- where year(order_datetime)=2026 and month(order_datetime)=10;

-- # 2.  top  10 cities by order ,% share of these cities of total orders

--  select cities.city_name, count(orders.order_id) as total_orders,
--  concat(round((count(orders.order_id) / (select count(order_id) from orders))*100,2),"%") percent_of_total
--   from cities join customers 
--  on cities.city_id=customers.city_id 
--  join orders on 
--  customers.customer_id = orders.customer_id
--  group by cities.city_name
--  order by total_orders desc limit 10;

 -- ## 3. from each express cities  find  the  percent of express orders delivered after 60 mins
--  with cte1 as (select cities.city_name , timestampdiff(minute,orders.order_datetime,orders.delivered_datetime) minutes_taken 
--  from cities join customers
--  using(city_id)
--  join orders
--  using(customer_id)
--  where orders.delivery_type="Express"
--  and orders.delivered_datetime is not null )

--  select city_name,count(*) as express_orders, (sum(minutes_taken>60)/ count(minutes_taken))*100 percent_of_late_express_orders from cte1
--  group by city_name
--  order by percent_of_late_express_orders desc;


-- ##Q4: Fever & Cold sales, Sep-Oct 2026 vs Sep-Oct 2025 (YoY growth)
-- WITH cte1 AS (
--     SELECT cities.region,
--            orders.order_datetime,
--            order_items.quantity * order_items.unit_price AS sales
--     FROM cities
--     JOIN customers USING(city_id)
--     JOIN orders USING(customer_id)
--     JOIN order_items USING(order_id)
--     JOIN products USING(product_id)
--     WHERE products.category = 'Fever & Cold'
--       AND order_items.item_status = 'Fulfilled'
--       AND orders.order_status = 'Delivered'
-- ),
-- cte2025 AS (
--     SELECT region, SUM(sales) AS sales_25
--     FROM cte1
--     WHERE order_datetime >= '2025-09-01'
--       AND order_datetime < '2025-11-01'
--     GROUP BY region
-- ),
-- cte2026 AS (
--     SELECT region, SUM(sales) AS sales_26
--     FROM cte1
--     WHERE order_datetime >= '2026-09-01'
--       AND order_datetime < '2026-11-01'
--     GROUP BY region
-- )
-- SELECT cte2025.region,
--        cte2025.sales_25,
--        cte2026.sales_26,
--        ROUND((cte2026.sales_26 - cte2025.sales_25) / cte2025.sales_25 * 100, 2) AS yoy
-- FROM cte2025
-- JOIN cte2026 USING(region)
-- ORDER BY yoy DESC;


-- #5 You are building a weekly dengue testing demand tracker that identifies cities experiencing sudden increases in testing activity.

-- with weekly as (select cities.city_name ,count(lab_bookings.booking_id) as bookings,yearweek(lab_bookings.booking_datetime,3) as yr_week from cities join phlebotomists
-- using(city_id)
-- join lab_bookings 
-- using(phlebotomist_id)
-- join lab_tests
-- using(test_id)
-- where cities.region ="North" and lab_tests.test_category="Fever Panel" and  date(lab_bookings.booking_datetime) >= '2026-08-01'
-- group by cities.city_name ,yr_week),

-- wow as (select * ,LAG(bookings) over(PARTITION BY city_name ORDER BY yr_week) as prev_week from weekly)

-- select city_name,yr_week,prev_week, bookings,
-- round(100*(bookings-prev_week)/prev_week,1) as growth_pct
-- from wow
-- where bookings>=15
-- and (bookings-prev_week)/prev_week>0.5
-- Order by yr_week,city_name

-- #6  Rank phlebotomists within each city by completed collections. Return ranks 1 to 3, including ties.

-- with cl_city as (select phlebotomists.phlebotomist_name,cities.city_name, count(lab_bookings.booking_id) as collected from cities join phlebotomists using(city_id)
-- join lab_bookings using(phlebotomist_id)
-- where lab_bookings.collection_status="Collected"
-- group by phlebotomists.phlebotomist_name,cities.city_name,phlebotomists.phlebotomist_id),
-- ranked as (select *,dense_rank() over(partition by city_name order by collected desc ) as rnk from cl_city)

-- select city_name,rnk,phlebotomist_name,collected from ranked
-- where rnk<=3
-- order by city_name,rnk;


-- # 7. For Sep–Oct 2026, identify Fever & Cold products marked Out of Stock and show affected orders and total ordered quantity by city and product.
-- select products.product_name,products.category , cities.city_name, count(distinct order_items.order_id) as order_affected ,
-- sum(order_items.quantity) as units_lost 
-- from  cities join customers using(city_id) 
-- join orders using(customer_id)
-- join order_items using(order_id) 
-- join products using(product_id) 
-- where order_items.item_status="Out of Stock" and products.category="fever & Cold" and 
-- orders.order_datetime>='2026-09-01' and orders.order_datetime<'2026-11-01'
-- group by cities.city_name,products.product_name
-- having order_affected>=5
-- order by order_affected desc




-- ## 8. Are COD orders cancelled more often than UPI or card orders
-- WITH cancelled_orders AS (
--     SELECT
--         COUNT(order_status) AS cancelled_order_count,
--         payment_mode
--     FROM orders
--     WHERE order_status = 'Cancelled'
--     GROUP BY payment_mode
-- ),

-- total_orders AS (
--     SELECT
--         payment_mode,
--         COUNT(order_id) AS total_order_count
--     FROM orders
--     GROUP BY payment_mode
-- )

-- SELECT
--     payment_mode,
--     ROUND(
--         (cancelled_order_count / total_order_count) * 100, 2
--     ) AS cancellation_rate_pct
-- FROM total_orders
-- JOIN cancelled_orders USING(payment_mode);

## 9. Which lab tests have the highest percentage of Missed or Rescheduled collections?

-- WITH total_bookings AS (
--     SELECT
--         lab_tests.test_name,
--         COUNT(lab_bookings.booking_id) AS total_bookings
--     FROM lab_bookings
--     JOIN lab_tests USING(test_id)
--     GROUP BY lab_tests.test_name
-- ),

-- missed_rescheduled AS (
--     SELECT
--         lab_tests.test_name,
--         COUNT(lab_bookings.collection_status) AS missed_rescheduled_count
--     FROM lab_tests
--     JOIN lab_bookings USING(test_id)
--     WHERE lab_bookings.collection_status IN ('Missed', 'Rescheduled')
--     GROUP BY lab_tests.test_name
-- )

-- SELECT
--     missed_rescheduled.test_name,
--     ROUND(
--         (missed_rescheduled.missed_rescheduled_count
--         / total_bookings.total_bookings) * 100, 2
--     ) AS missed_rescheduled_pct
-- FROM total_bookings
-- JOIN missed_rescheduled USING(test_name)
-- ORDER BY missed_rescheduled_pct DESC;


-- ## 10. Which customers bought Diabetes medicines 3+ times but ordered nothing in October 2026

-- select customers.customer_name,count(DISTINCT orders.order_id) tol ,products.category from products join order_items using(product_id)
-- join orders using(order_id) join customers using(customer_id)
-- where products.category="Diabetes"  AND NOT EXISTS (
--          SELECT 1
--          FROM orders 
--          WHERE orders.customer_id = customers.customer_id
--            AND date(orders.order_datetime)>= '2026-10-01'
-- 		   AND date(orders.order_datetime) <  '2026-11-01')
-- group by customers.customer_name,customers.customer_id
-- having tol>=3 



## 11. Which acquisition channel brings customers with the highest average order value

-- WITH channel_aov AS (
--     SELECT
--         customers.acquisition_channel,
--         COUNT(DISTINCT orders.order_id) AS total_orders,
--         SUM(order_items.quantity * order_items.unit_price) AS total_revenue
--     FROM customers
--     JOIN orders USING(customer_id)
--     JOIN order_items USING(order_id)
--     GROUP BY customers.acquisition_channel
-- )

-- SELECT
--     acquisition_channel,
--     total_orders,
--     total_revenue,
--     ROUND(total_revenue / total_orders, 2) AS average_order_value
-- FROM channel_aov
-- ORDER BY average_order_value DESC;

-- Q12: For Express orders in Pune, which hour of the day
--      has the highest average delivery time?

-- SELECT HOUR(orders.order_datetime) AS order_hour,
--        COUNT(*) AS express_orders,
--        ROUND(AVG(TIMESTAMPDIFF(MINUTE,
--                  orders.order_datetime,
--                  orders.delivered_datetime)), 2) AS avg_delivery_time
-- FROM orders
-- JOIN customers USING(customer_id)
-- JOIN cities USING(city_id)
-- WHERE orders.order_status = 'Delivered'
--   AND orders.delivery_type = 'Express'
--   AND cities.city_name = 'Pune'
-- GROUP BY HOUR(orders.order_datetime)
-- HAVING COUNT(*) >= 20
-- ORDER BY avg_delivery_time DESC
-- LIMIT 1;


