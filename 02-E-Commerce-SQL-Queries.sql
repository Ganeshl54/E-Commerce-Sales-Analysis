create Database transactions ;
use transactions;
show Tables;
DESCRIBE transactions;

CREATE TABLE transactions (
  invoice_no VARCHAR(20),
  stockcode VARCHAR(20),
  description TEXT,
  quantity INT,
  invoice_date VARCHAR(30),
  unit_price float,
  customer_id INT,
  country VARCHAR(50)
);

load data local infile "C:/Users/admin/OneDrive/Desktop/Ecommerce_data.csv"
into table transactions
fields terminated by ','
enclosed by '"'
lines terminated by "\r\n"
ignore 1 rows;

SELECT *FROM transactions;

SELECT count(*) FROM transactions;

SELECT *FROM transactions LIMIT 10;

-- 1) Total Revenue :

SELECT SUM(quantity*unit_price) AS Total_Revenue
FROM transactions;

-- 2) Total  Unique Orders :

SELECT COUNT(DISTINCT invoice_no) AS Total_orders
FROM transactions;

-- 3) Top Products By Revenue :

SELECT description,SUM(quantity*unit_price) AS Revenue
FROM transactions
GROUP BY description
ORDER BY Revenue DESC
LIMIT 5;

-- 4) Top Customers By Revenue :

SELECT customer_id,SUM(quantity*unit_price) AS Revenue
FROM transactions
GROUP BY customer_id
ORDER BY Revenue DESC
LIMIT 10;

-- 5) Revenue By Country :

SELECT country,SUM(quantity*unit_price) AS Revenue
FROM transactions
GROUP BY country
ORDER BY Revenue DESC
LIMIT 5;

-- 6) Which products sold the highest quantity?

SELECT StockCode,
SUM(Quantity) AS Quantity_Sold
FROM transactions
WHERE Quantity > 0
GROUP BY StockCode
ORDER BY Quantity_Sold DESC
LIMIT 10;

-- 7) Customer with More Than One Order :

SELECT customer_id,count(distinct invoice_no) AS order_count,
SUM(quantity*unit_price) AS Revenue
FROM transactions
GROUP BY customer_id
HAVING order_count>1 
ORDER BY Revenue DESC;

-- 8) What is the average order value?
SELECT
SUM(quantity*unit_price)/ COUNT(DISTINCT Invoice_no) AS Average_Order_Value
FROM transactions;
 
-- 9) Revenue Trend By Month :

SELECT invoice_date from transactions limit 5;

SELECT date_format(invoice_date,"%y-%m") AS month,
ROUND(SUM(quantity*unit_price),2) AS Revenue
FROM transactions
GROUP BY month 
ORDER BY month;

-- 10) Repat vs New Customers :

SELECT customer_type,count(*) AS Total_orders
FROM(SELECT customer_id,
CASE WHEN Count(invoice_no) <=1 then"New"
else "repeat"
END AS customer_type
FROM transactions
GROUP BY customer_id)t
GROUP BY customer_type;

-- 11) Customer Spending Above Average :

SELECT customer_id,
SUM(Quantity * Unit_Price) AS TotalSpent
FROM transactions
GROUP BY customer_id
HAVING SUM(Quantity * Unit_Price) >
(
SELECT AVG(TotalSpent)
FROM
(SELECT SUM(Quantity * Unit_Price) AS TotalSpent
FROM transactions
GROUP BY customer_id)t
);

-- 12) Product Selling Above Average Quantity :

SELECT Description,
SUM(Quantity) AS TotalSold
FROM transactions
GROUP BY Description
HAVING SUM(Quantity) >
(
SELECT AVG(Totalqty)
FROM 
(SELECT SUM(Quantity) AS TotalQty
FROM transactions
GROUP BY Description
) t
);

-- 13) Find Second Highest Revenue By Product :

SELECT Description,
SUM(Quantity * Unit_Price) AS Revenue
FROM transactions
GROUP BY Description
HAVING Revenue =
(SELECT MAX(Revenue)
FROM (SELECT SUM(Quantity * Unit_Price) AS Revenue
FROM transactions
GROUP BY Description) AS t
WHERE Revenue < 
(SELECT MAX(Revenue)
FROM (SELECT SUM(Quantity * Unit_Price) AS Revenue
FROM transactions
GROUP BY Description) AS t)
);

-- 14) Rank Customers By Revenue :

SELECT Customer_id,
SUM(Quantity * Unit_Price) AS Revenue,
RANK() OVER(ORDER BY SUM(Quantity * Unit_Price) DESC) AS CustomerRank
FROM transactions
GROUP BY Customer_id;

-- 15) Find Top Product in Each Country By Revenue :

SELECT country,Description,
Revenue
FROM (
SELECT country,Description,
	SUM(Quantity * Unit_Price) AS Revenue,
	ROW_NUMBER() OVER (PARTITION BY Country ORDER BY SUM(Quantity * Unit_Price) DESC) AS rn
FROM transactions 
GROUP BY country,description)t
WHERE rn =1;

-- 16) Find Top 3 Products By Revenue :

SELECT Description,
Revenue
FROM (
SELECT Description,
	SUM(Quantity * Unit_Price) AS Revenue,
	ROW_NUMBER() OVER ( ORDER BY SUM(Quantity * Unit_Price) DESC) AS rn
FROM transactions 
GROUP BY Description)t
WHERE rn <=3;


-- 17) Find Running Total Revenue By Product :

SELECT Description,
SUM(Quantity * Unit_Price) AS Revenue,
SUM(SUM(Quantity * Unit_Price)) OVER ( ORDER BY SUM(Quantity * Unit_Price) DESC) AS Running_Total
FROM transactions
GROUP BY Description
limit 3 ;


















