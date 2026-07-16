create database BOOK_STORE_SYSTEM;
USE BOOK_STORE_SYSTEM;


CREATE TABLE Books(
Book_ID	int primary key,
Title	varchar(100),
Author	varchar(100),
Genre	varchar(100),
Published_Year int not null,
Price	numeric(10,2),
Stock int 
);

CREATE TABLE Customers(
Customer_ID	int primary key,
Name varchar(100),
Email	varchar(100),
Phone numeric(10),
City	varchar(100),
Country varchar(100)
);

CREATE TABLE Orders(
Order_ID	int primary key,
Customer_ID	int ,
Book_ID	int ,
Order_Date	date,
Quantity	int,
Total_Amount  numeric(10,2),
foreign key (Customer_ID) references Customers(Customer_ID)
on update cascade
on delete cascade,
foreign key (Book_ID) references  Books(Book_ID)
on update cascade
on delete cascade
);

-- Data Exploration
select*from books;
select*from customers;
select*from Orders;

/*
--------------------
Inventory Analysis
---------------------
*/
-- Q1: Calculate the total number of books available in stock.
select sum(Stock) 
from books;

-- Q2: Retrieve all fiction books.
select genre,title  from books
where genre='fiction';

-- Q3: Find books published after 1950.
select  Published_Year,title from books
where Published_Year>1950;

-- Q4: Display all unique book genres.
select genre
from books
group by genre;

-- Q5: Find the most expensive book.
select title,price
from books order by price desc limit 1;

-- Q6: Find books with stock less than 10.
select book_id ,title, stock from books 
where stock<10
order by stock desc;

-- Q7: Find the book with the lowest stock.
select title ,stock
from books
order by stock limit 1;

-- Q8: Calculate the average price of Fantasy books.
select avg(price) as Average_Price
from books 
where genre='fantasy';

-- Q9: Retrieve the top three most expensive Fantasy books.
select genre,title,price
from books
where genre='fantasy' 
order by price desc limit 3;

-- Q10: Find books that have never been ordered.
select b.Book_ID,b.Title
from books as b 
left join orders as o
on b.book_id=o.book_id
where o.Order_ID is null;

-- Q11: Calculate the remaining stock available for each book after sales.
select b.book_id,b.stock, coalesce(sum(o.quantity),0) as quantity, (b.stock-coalesce(sum(o.quantity),0)) as remain_stock
from books as b
left join orders as o
on b.book_id=o.book_id
group by b.book_id;

-- Q12: Rank books based on total quantity sold.
select b.title,b.Book_ID,sum(o.Quantity) as total_sold, dense_rank() over(order by sum(o.Quantity) desc) as Ranking
from books as b
left join orders as o
on b.book_id=o.book_id
group by b.book_id;	


/*
--------------------
Sales Analysis
---------------------
*/
-- Q1: Calculate the total revenue generated from all orders.
select sum(Total_Amount) as Revenue
from orders;

-- Q2: Calculate monthly sales revenue.
select month(order_date) as month , monthname(order_date) ,sum(Total_Amount) as Revenue from orders
group by  month(order_date) ,monthname(order_date)
order by month(order_date) ;

-- Q3: Retrieve all orders placed during November 2023.
select Order_ID
from orders
where Order_Date between '2023-11-01' and '2023-11-30';

-- Q4: Retrieve orders where more than one book was purchased.
select Customer_ID,Quantity
from orders 
where Quantity>1;

-- Q5: Find orders with a total amount greater than $20.
select Order_ID,Total_Amount
from orders
where Total_Amount>20; 

-- Q6: Calculate the average order value.
select avg(total_amount) as avg_order_value from orders;

-- Q7: Calculate the average quantity of books purchased per order.
select avg(quantity) AS average_quantity
FROM orders;

  
/*
--------------------
Product Performance Analysis
---------------------
*/
-- Q1: Calculate the total books sold for each genre.
select b.genre,count(o.book_id) as books_sold
from books as b 
inner join orders  as o
on b.book_id=o.book_id
group by genre;
 
-- Q2: Find the highest-selling genre based on quantity sold.
select b.Genre ,sum(o.Quantity) as total_sold
from books as b
left join orders as o
on b.book_id=o.book_id
group by b.genre
order by total_sold desc limit 1;

-- Q3: Identify the best-selling book based on the number of orders.
select b.title, o.book_id,count(o.book_id) 
from orders as o
inner join books as b
on o.book_id=b.book_id
group by b.book_id
order by count(o.book_id)  desc limit 1 ;

-- Q4: Calculate the total number of books sold by each author.
select b.author,sum(o.quantity) as sold_books
from books as b
left join orders as o
on b.book_id=o.book_id
group by b.author
order by sum(o.quantity) desc;


/*
--------------------
Regional Analysis
---------------------
*/
-- Q1: Find cities where total customer spending exceeds $30.
select c.city,sum(o.total_amount) as spent_$
from customers as c
inner join orders as o	
on c.customer_id=o.customer_id
group by c.city
having sum(o.total_amount)>30;



/*
--------------------
Customers Analysis
---------------------
*/
-- Q1: Display all customers.
select * from Customers;

-- Q2: Find the total number of customers.
select COUNT(*) as Total_Customers
from Customers;
 
-- Q3: Display customers from Canada.
select  country,Customer_ID,Name
from customers
where country='canada';

-- Q4: Find customers who have placed more than two orders.
select c.name,count(o.order_id)
from customers as c
left join orders as o
on c.Customer_ID=o.Customer_ID
group by c.customer_id
having count(o.order_id)>2;

-- Q5: Identify the customer who spent the highest total amount.
select c.name as cust_name,c.customer_id,sum(o.total_amount) as spent
from customers as c
inner join orders as o
on c.customer_id=o.customer_id
group by c.customer_id
order by sum(o.total_amount) desc limit 1;

-- Q6: Display the top five customers based on total spending.
select o.Customer_ID, c.Name , sum(o.Total_Amount) as Total_spending
from customers as c
inner join orders as o
on c.Customer_ID=o.Customer_ID
group by o.Customer_ID
order by Total_spending desc limit 5 ;

-- Q7: Find the customer who purchased the highest number of books.
select c.Customer_ID,c.Name , sum(o.Quantity) as purchased_count
from customers as c
left join orders as o
on c.customer_id=o.customer_id
group by c.customer_id
order by purchased_count desc limit 1;

-- Q8: Find the total number of orders placed by each customer.
select c.Customer_ID, c.Name,count(Order_ID) as Total_Order
from customers as c
left join orders as o
on c.Customer_ID=o.Customer_ID
group by c.Customer_ID;


/*
-----------------------
Advanced Business Analysis
-----------------------
*/
-- Q1: Rank customers based on total spending.
select c.customer_id , c.name,sum(o.Total_amount) as total_spend, dense_rank() over(order by sum(o.total_amount) desc) as ranking 
from customers as c
join orders as o
on c.customer_id=o.customer_id
group by c.customer_id,c.name;

-- Q2: Rank books based on total quantity sold.
select b.book_id , b.title, sum(o.quantity)  as total_sale, dense_rank() over(order by sum(o.quantity) desc ) as Ranking
from books as b
join orders as o
on b.book_id=o.book_id
group by b.book_id , b.title;

 -- Q3: Find customers whose total spending is above the average customer spending . (use CTE)
with Cust_spend as (select customer_id, sum(total_amount) as spend_perC from orders group by customer_id )
select c.customer_id , c.name , sum(o.total_amount) as spending
from customers as c
join orders as o
on c.customer_id=o.customer_id
group by c.customer_id , c.name 
having spending > (select avg(spend_perC) from Cust_spend); 

-- Q4: Find books priced above the average book price.
select book_id,title , price from books 
where price>( select avg(price) from books);
 -- or by CTE
 with average_price as (select avg(price) as avg_b from books)
 select book_id,title , price from books where price>(select avg_b from average_price);


-- Q5: Calculate each genre's contribution to total revenue.
select b.genre , concat( round(sum(o.total_amount*100/(select sum(total_amount) from orders)), 2) , "%") as contri_percentage , 
dense_rank() over(order by sum(o.total_amount) desc) as ranking 
from books as b
left join orders as o
on b.book_id=o.book_id
group by b.genre;

-- Q6: Find the second highest spending customer.
select c.customer_id , c.name  , sum(o.total_amount) as spend
from customers as c
left join orders as o
on c.customer_id=o.customer_id
group by c.customer_id
order by spend desc limit 1,1;

-- Q7: Find the most profitable author based on total revenue.
select b.author, sum(o.total_amount) as total_revenue
from books as b
left join orders as o
on b.book_id=o.book_id
group by b.author
order by total_revenue desc limit 1;

-- Q8: Find monthly sales growth compared to the previous month.
with Monthly_sales as 
(select monthname(order_date) as M_name,month(order_date) as M_num, sum(total_amount) as revenue
from orders
group by M_name,M_num)
select M_name, revenue ,M_num, lag(revenue) over(order by M_num) as compare from Monthly_sales  ;

-- Q9: Create a Monthly Sales Summary View.
create view Monthly_sales_summary as
select month(order_date) as Month_no , monthname(order_date) as Month_name , count(quantity)
from orders 
group by Month_no, Month_name
order by Month_no;
--
alter view Monthly_sales_summary as
select month(order_date) as Month_no , monthname(order_date) as Month_name , sum(quantity) as Book_sold, sum(total_amount) as revenue , count(order_id) as total_orders
from orders 
group by Month_no, Month_name
order by Month_no;
--
select * from Monthly_Sales_summary;

-- Q10: Create a Customer Purchase History View.
create view Customer_Purchase_history as
select c.customer_id, c.name , b.book_id ,  b.Title , b.Author , o.Order_Date , o.Quantity , o.Total_Amount
from customers as c
join orders as o
on c.customer_id = o.customer_id
join books as b
on o.book_id=b.book_id;
--
alter view Customer_Purchase_history as
select c.customer_id, c.name , b.book_id ,  b.Title , b.Author , o.Order_Date , (o.Quantity) as Book_purchased, (o.Total_Amount) as Revenue
from customers as c
join orders as o
on c.customer_id = o.customer_id
join books as b
on o.book_id=b.book_id;
--
select * from Customer_Purchase_history;




















	

























