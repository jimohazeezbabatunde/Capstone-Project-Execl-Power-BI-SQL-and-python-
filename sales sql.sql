
--- 1.	Set up a retail sales database: Create and populate a retail sales database with the provided sales data. 
CREATE DATABASE Retail_Salesdb;

CREATE TABLE sales (
    Transaction_id INT PRIMARY KEY,
	Sale_date DATE,
    Sale_time TIME,
    Customer_id INT,
    Gender VARCHAR(10),
    Age INT,
    Category VARCHAR(50),
    Quantity INT,
    Price_per_unit float,
    COGS float,
    Total_sale float
);
use retail_salesdb;

--- 2.	Data Cleaning: Identify and remove any records with missing or null values.
select count(*) from sales2;
select count(distinct Customer_id) from sales2;
select distinct category from sales2;
describe sales2;
select * 
from sales2
where Sale_date is null or Sale_time is null or Customer_id is null or Gender is null or Age is null 
or Category is null or Quantity is null or Price_per_unit is null or COGS IS null;

  --- check for  duplicate
CREATE TABLE `sales2` (
  `ï»¿transactions_id` int DEFAULT NULL,
  `sale_date` text,
  `sale_time` text,
  `customer_id` int DEFAULT NULL,
  `gender` text,
  `age` int DEFAULT NULL,
  `category` text,
  `quantiy` int DEFAULT NULL,
  `price_per_unit` int DEFAULT NULL,
  `cogs` int DEFAULT NULL,
  `total_sale` int DEFAULT NULL,
  `row_num` int
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

insert into sales2
 select *,
row_number() over( partition by ï»¿transactions_id , sale_date, sale_time, customer_id,gender , age , category , quantiy, price_per_unit,cogs, total_sale ) as row_num
from sales;

select * 
from sales2
where row_num > 1;

alter table sales2
drop column row_num;

--- 3.	Exploratory Data Analysis (EDA): Perform basic exploratory data analysis to understand the dataset. 
--- Exploratory Data Analysis
describe sales2;
select * from sales2;

select count(not null)
from sales2;

select count( null)
from sales2;

select count(" ")
from sales2;

select * from sales2
limit 50;

--- 4.	Business Analysis: Use SQL to answer specific business questions and derive insights from the sales data.  

--- renaming columns in the dataset
alter table sales2
rename column ï»¿transactions_id to Transaction_id;

alter table sales2
rename column quantiy to Quantity;

alter table sales2
rename column total_sale to Total_Sale;

alter table sales2
rename column gender to Gender;

alter table sales2
rename column customer_id to Customer_id;

alter table sales2
rename column age to Age;

alter table sales2
rename column sale_time to  Sale_time;

alter table sales2
rename column sale_date to  Sale_date;

select `Sale_date`,
str_to_date(`Sale_date`, '%m/%d/%Y')
FROM sales2;

update sales2
set Sale_date = str_to_date(`Sale_date`, '%m/%d/%Y');

alter table sales2
modify `sale_date` date;

alter table sales2
modify `sale_time` time;

alter table sales2
rename column category to Category;

alter table sales2
rename column price_per_unit to Price_per_unit;

alter table sales2
rename column cogs to COGS;

select * from sales2;

--- 3.	Answer the following questions: 
--- Q1 Write a SQL query to retrieve all columns for sales made on 2022-11-05
SELECT *
from sales2
where Sale_date = '2022-11-05';

--- ii.	Write a SQL query to retrieve all transactions where the category is 'Clothing' and the quantity sold is more than 4 in the month of Nov-2022. 
select *
from Sales2
where category = 'clothing'
      and Quantity >= 4
      and (Sale_date, YYYY-MM) >=  '2022-11-01' and (Sale_date, YYYY-MM) < '2022-12-01'
      order by Transaction_id;
      
select * 
from (select  * from sales2
where Category = 'ClothING'
AND Quantity > 4) as sub
WHERE sub.Sale_date between 
'2022-11-01' and '2022-11-30';


--- iii.	Write a SQL query to calculate the total sales (total_sale) for each category. 
select category, sum(Total_Sale) as total_sales
from sales2
group by category
order by total_sales desc;

--- iv.	Write a SQL query to find the average age of customers who purchased items from the 'Beauty' category. 

select avg(Age) as Average_Age_Beauty
from sales2
where Category= 'Beauty';

--- v.	Write a SQL query to find all transactions where the total_sale is greater than 1000. 
select Transaction_id
from sales2
where Total_Sale > 1000;

--- vi.	Write a SQL query to find the total number of transactions (transaction_id) made by each gender in each category. 
select Gender, Category, count(*) as total_number_of_transactions
from sales2
group by Gender, Category
order by Gender, Category;

--- vii.	Write a SQL query to calculate the average sale for each month. Find out best-selling month in each year 
select
 year,
 month,
 avg_sale
from
 (
 select
      extract(Year from Sale_date) as Year,
      extract(Month from Sale_date) as Month,
      avg(Total_Sale) as avg_sale,
      rank() over(partition by extract(Year from Sale_date) order by avg(Total_Sale) desc) as sale_rank
      from sales2
      group by Year, Month) as t1
      where	sale_rank = 1;
      
      

select month(sale_date) as month, 
avg(Total_Sale) as avg_sale
from sales2
group by month
order by avg_sale;

---  Find out best-selling month in each year
select year(sale_date) as year, 
month(sale_date) as month, 
avg(Total_Sale) as avg_sale
from sales2
group by year, month
order by avg_sale desc;

--- viii.	Write a SQL query to find the top 5 customers based on the highest total sales. 
select Customer_id, sum(Total_Sale) as Total_Sales
from sales2
group by Customer_id, Total_Sale
order by Total_Sale desc
limit 5;

--- ix.	Write a SQL query to find the number of unique customers who purchased items from each category. 
select Category, Count(distinct Customer_id) as unique_customers
from sales2
group by Category
order by unique_customers desc;

--- x.	Write a SQL query to create each shift and number of orders (Example Morning <12, Afternoon Between 12 & 17, Evening >17) 
with duration_sale as (
  Select *,
         case
           When hour( Sale_time) < 11 Then 'Morning'
           When hour( Sale_time) between 12 and 17 then 'Afternoon'
           else 'Evening'
         end as shift
  from Sales2)
select shift, count(distinct transaction_id) as num_orders
From duration_sale
group by shift
order by count(distinct transaction_id) desc;

