-- Dapatkan total jumlah pesanan yang masuk
select count(distinct order_id) as 'Total Order' from orders;

-- Hitung total pendapatan yang dihasilkan dari penjualan pizza.
select order_details.pizza_id,order_detail.quantity,pizzas.price from order_details
join pizza on pizza.pizza_id = order_detail.pizza_id;

select cast(sum(order_details.quantity * pizzas.price)as decimal(10,2)) as 'Total Revenue'
from order_details
join pizzas on pizzas.pizza_id = order_details.pizza_id;

-- Identifikasi pizza dengan harga tertinggi.

select pizza_types.name as 'Pizza name', cast(pizzas.price as decimal (10,2)) as 'Price'
from pizzas
join pizza_types on pizza_types.pizza_type_id = pizzas.pizza_type_id
order by price desc
limit 1 ;

-- Identifikasi ukuran pizza yang paling umum dipesan.
select pizzas.size, count(distinct order_id) as 'No of Orders', sum(quantity) as 'Total Quantity orders'
from order_details
join pizzas on pizzas.pizza_id = order_details.pizza_id
group by 1
order by 2 desc;

-- Daftar 5 jenis pizza yang paling banyak dipesan beserta jumlahnya.
select pizza_types.name as 'Pizza name', sum(quantity) as 'Total Order'
from order_details 
join pizzas on pizzas.pizza_id = order_details.pizza_id
join pizza_types on pizza_types.pizza_type_id = pizzas.pizza_type_id
group by 1 
order by 2 desc
limit 5 ;

-- Gabungkan tabel yang diperlukan untuk menemukan total jumlah pesanan setiap kategori pizza.
select pizza_types.category as 'Pizza category', sum(quantity) as 'Total Pizza'
from order_details
join pizzas on pizzas.pizza_id = order_details.pizza_id
join pizza_types on pizza_types.pizza_type_id = pizzas.pizza_type_id
group by 1 
order by 2 desc;


-- Tentukan distribusi pesanan berdasarkan jam dalam sehari.
SELECT 
    HOUR(time) AS hour_of_day,
    COUNT(DISTINCT order_id) AS total_orders
FROM orders
GROUP BY hour_of_day
ORDER BY total_orders DESC;

-- Gabungkan tabel yang relevan untuk menemukan distribusi pizza berdasarkan kategori.
select category, count(distinct pizza_type_id) as 'No of Pizza'
from pizza_types
group by 1 
order by 2 ;

-- Kelompokkan pesanan berdasarkan tanggal dan hitung rata-rata jumlah pizza yang dipesan per hari.
SELECT 
    AVG(Total_Pizza_Ordered_that_day) AS Avg_Number_of_pizzas_ordered_per_day
FROM (
    SELECT 
        orders.date,
        SUM(order_details.quantity) AS Total_Pizza_Ordered_that_day
    FROM order_details
    JOIN orders 
        ON order_details.order_id = orders.order_id
    GROUP BY orders.date
) AS pizzas_ordered;

-- Tentukan 3 jenis pizza yang paling banyak dipesan berdasarkan pendapatan.
select pizza_types.name, sum(order_details.quantity * pizzas.price) as 'Total Revenue'
from order_details
join pizzas on pizzas.pizza_id = order_details.pizza_id
join pizza_types on pizza_types.pizza_type_id = pizzas.pizza_type_id
group by 1 
order by 2 desc
limit 3;

-- Hitung persentase kontribusi setiap jenis pizza terhadap total pendapatan.
select pizza_types.category, 
concat(cast((sum(order_details.quantity*pizzas.price) /
(select sum(order_details.quantity*pizzas.price) 
from order_details 
join pizzas on pizzas.pizza_id = order_details.pizza_id 
))*100 as decimal(10,2)), '%')
as 'Revenue contribution from pizza'
from order_details 
join pizzas on pizzas.pizza_id = order_details.pizza_id
join pizza_types on pizza_types.pizza_type_id = pizzas.pizza_type_id
group by pizza_types.category
order by 2 desc;

-- revenue contribution from each pizza by pizza name
select pizza_types.name, 
concat(cast((sum(order_details.quantity*pizzas.price) /
(select sum(order_details.quantity*pizzas.price) 
from order_details 
join pizzas on pizzas.pizza_id = order_details.pizza_id 
))*100 as decimal(10,2)), '%')
as 'Revenue contribution from pizza'
from order_details 
join pizzas on pizzas.pizza_id = order_details.pizza_id
join pizza_types on pizza_types.pizza_type_id = pizzas.pizza_type_id
group by pizza_types.name
order by 2 desc;

-- Analisis pendapatan kumulatif yang dihasilkan dari waktu ke waktu.
-- use of aggregate window function (to get the cumulative sum)
with cte as (
select date as 'Date', cast(sum(quantity*price) as decimal(10,2)) as Revenue
from order_details 
join orders on order_details.order_id = orders.order_id
join pizzas on pizzas.pizza_id = order_details.pizza_id
group by date
-- order by [Revenue] desc
)
select Date, Revenue, sum(Revenue) over (order by date) as 'Cumulative Sum'
from cte 
group by date, Revenue;

-- Tentukan 3 jenis pizza yang paling banyak dipesan berdasarkan pendapatan untuk setiap kategori pizza.

with cte as (
select category, name, cast(sum(quantity*price) as decimal(10,2)) as Revenue
from order_details 
join pizzas on pizzas.pizza_id = order_details.pizza_id
join pizza_types on pizza_types.pizza_type_id = pizzas.pizza_type_id
group by category, name
order by category, name, Revenue desc
)
, cte1 as (
select category, name, Revenue,
rank() over (partition by category order by Revenue desc) as rnk
from cte 
)
select category, name, Revenue, rnk
from cte1 
where rnk in (1,2,3)
order by category, name,revenue;
