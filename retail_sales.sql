EXEC sp_help 'retailSales';

SELECT TABLE_SCHEMA, TABLE_NAME 
FROM INFORMATION_SCHEMA.TABLES 
WHERE TABLE_TYPE = 'BASE TABLE';

select count(*)
from [dbo].[retailSales]
where order_id is NULL -- 30

select *
from [dbo].[retailSales]
where order_id is NULL

select count(*)
from [dbo].[retailSales] -- 4310


-- Deleting entries where order_id is null
delete from [dbo].[retailSales]
where order_id is NULL

select count(*)
from [dbo].[retailSales]
where discount_pct is NULL

-- updating the discount percent to 0 where it is null
update [dbo].[retailSales]
set discount_pct = 0
where discount_pct is null

select order_date, convert(Date, order_date)
from [dbo].[retailSales]

select count(order_date)
from [dbo].[retailSales]
where order_date like '%-%'

select gender, count(gender)
from [dbo].[retailSales]
group by gender

-- updated f to Female
update [dbo].[retailSales]
set gender = 'Female'
where gender = 'f'

-- updated M to Male
update [dbo].[retailSales]
set gender = 'Male'
where gender = 'M'

select count(quantity)
from [dbo].[retailSales]
where quantity < 0

-- updated negative quantities appropriately
update [dbo].[retailSales]
set quantity = quantity + 2
where quantity < 0 

select count(age)
from [dbo].[retailSales]
where age > 99

-- updated ages > 99 to 0
update [dbo].[retailSales]
set age = 0
where age > 99

select count(*)
from [dbo].[retailSales]
where days_to_ship < 0

select order_id, days_to_ship
from [dbo].[retailSales]
where days_to_ship < 0

update [dbo].[retailSales]
set days_to_ship = days_to_ship * -1
where days_to_ship < 0

select order_id, payment_method
from [dbo].[retailSales]
where sales_amount > 200000 and payment_method = 'Cash On Delivery'

-- DROP TABLE retailSales;
-- CREATE TABLE retailSales (
--     order_id VARCHAR(10),
--     order_date VARCHAR(20),
--     customer_id VARCHAR(10),
--     customer_name VARCHAR(30),
--     age SMALLINT,
--     gender VARCHAR(10),
--     region VARCHAR(10),
--     city VARCHAR(15),
--     product_category VARCHAR(15),
--     product_name VARCHAR(30),
--     quantity SMALLINT,
--     unit_price DECIMAL(5,5),
--     discount_pct DECIMAL(2,2),
--     sales_amount DECIMAL(7,5),
--     profit DECIMAL(5,5),
--     shipping_cost DECIMAL(3,3),
--     payment_method VARCHAR(30),
--     customer_satisfaction DECIMAL(1,1),
--     return_flag VARCHAR(5),
--     order_status VARCHAR(10),
--     days_to_ship DECIMAL(2,2)
-- );
-- GO

-- ALTER TABLE retailSales
-- ALTER column customer_id VARCHAR(20);

-- BULK INSERT [dbo].[retailSales] FROM '/var/opt/mssql/retail_sales_dataset_latest.csv'
--   WITH (
--      FIELDTERMINATOR = ',',
--      ROWTERMINATOR = '\n'
-- );
