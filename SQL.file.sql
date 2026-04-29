drop database retail_analysis;
create database retailData;
use retailData;
select * from df_orders;
drop table df_orders;

CREATE TABLE orders (
    order_id        INT PRIMARY KEY,
    order_date      DATE,
    ship_mode       VARCHAR(20),
    segment         VARCHAR(20),
    country         VARCHAR(20),
    city            VARCHAR(20),
    state           VARCHAR(20),
    postal_code     INT,
    region          VARCHAR(20),
    category        VARCHAR(20),
    sub_category    VARCHAR(20),
    product_id      VARCHAR(20),
    quantity        INT,
    discount        DECIMAL(7,2),
    sales_price     DECIMAL(7,2),
    total_profit    DECIMAL(7,2)
);

SELECT * FROM orders;

-- find top 10 highest reveue generating products 
SELECT 
    product_id,
    category,
    sub_category,
    SUM(sales_price) AS total_sales
FROM
    orders
GROUP BY product_id , category , sub_category
ORDER BY total_sales DESC
LIMIT 10;

-- find top 5 highest selling products in each region
select * from orders;
with cte as (SELECT 
    product_id,
    region,
    SUM(sales_price) AS total_sales
FROM
    orders
GROUP BY region , product_id ) 
select * from(
select *, row_number() over(partition by region ORDER BY total_sales DESC) as rn
from cte) A
where rn <= 5;

-- find month over month growth comparison for 2022 and 2023 sales eg : jan 2022 vs jan 2023

select * from orders ;
with cte as (select year(order_date) as order_year , month(order_date) as order_month , sum(sales_price) as sales
from orders
group by  year(order_date) , month(order_date)
)
select order_month,
sum(case when order_year = 2022 then sales else 0 end) as year_2022,
sum(case when order_year = 2023 then sales else 0 end) as year_2023
from cte 
group by order_month
order by order_month;


-- for each category which month had highest sales 


select * from orders;
with cte as (
select category ,date_format(order_date,'%Y-%m') as order_year_month, sum(sales_price) as sales
from orders
group by category , date_format(order_date,'%Y-%m')
)
select * from (
select * , row_number() over(partition by category order by sales desc) as rn
from cte ) as A
where rn=1;


-- which sub category had highest growth by profit in 2023 compare to 2022
select * from orders ;
with cte as (select sub_category, year(order_date) as order_year , sum(sales_price) as sales
from orders
group by sub_category, year(order_date)	
),
cte2 as (
select sub_category,
sum(case when order_year = 2022 then sales else 0 end) as year_2022,
sum(case when order_year = 2023 then sales else 0 end) as year_2023
from cte 
group by sub_category
)
select *,(year_2023-year_2022)*100/year_2022 as percentages
from cte2
order by percentages desc





