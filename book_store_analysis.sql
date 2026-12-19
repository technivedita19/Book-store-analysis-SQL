-- Create Database
CREATE DATABASE OnlineBookstore;
USE OnlineBookstore;


-- Create Tables
DROP TABLE IF EXISTS Books;
CREATE TABLE Books (
    Book_ID SERIAL PRIMARY KEY,
    Title VARCHAR(100),
    Author VARCHAR(100),
    Genre VARCHAR(50),
    Published_Year INT,
    Price NUMERIC(10, 2),
    Stock INT
);
DROP TABLE IF EXISTS customers;
CREATE TABLE Customers (
    Customer_ID SERIAL PRIMARY KEY,
    Name VARCHAR(100),
    Email VARCHAR(100),
    Phone VARCHAR(15),
    City VARCHAR(50),
    Country VARCHAR(150)
);
DROP TABLE IF EXISTS orders;
CREATE TABLE Orders (
    Order_ID SERIAL PRIMARY KEY,
    Customer_ID INT REFERENCES Customers(Customer_ID),
    Book_ID INT REFERENCES Books(Book_ID),
    Order_Date DATE,
    Quantity INT,
    Total_Amount NUMERIC(10, 2)
);

SELECT * FROM Books;
SELECT * FROM Customers;
SELECT * FROM Orders;


-- Import Data into Books Table



-- 1) Retrieve all books in the "Fiction" genre:
SELECT * FROM books
WHERE genre='Fiction';


-- 2) Find books published after the year 1950:
SELECT * FROM books
WHERE Published_Year>1950;


-- 3) List all customers from the Canada:
SELECT Name,Country,Phone FROM customers
WHERE Country='Canada';


-- 4) Show orders placed in November 2023:
SELECT * FROM orders
WHERE Order_Date>='01-11-2023' AND Order_Date<'01-12-2023';


-- 5) Retrieve the total stock of books available:
SELECT SUM(Stock) AS total_stock FROM books;


-- 6) Find the details of the most expensive book:
SELECT * FROM books
ORDER BY Price DESC
LIMIT 1;


-- 7) Show all customers who ordered more than 1 quantity of a book:
SELECT Order_ID,Customer_ID,Quantity FROM orders
WHERE Quantity>1
ORDER BY Quantity;


-- 8) Retrieve all orders where the total amount exceeds $20:
SELECT * FROM orders
WHERE Total_Amount>20;


-- 9) List all genres available in the Books table:
SELECT DISTINCT Genre FROM books;


-- 10) Find the book with the lowest stock:
SELECT * FROM books
ORDER BY Price ASC
LIMIT 1;


-- 11) Calculate the total revenue generated from all orders:
SELECT SUM(Total_Amount) AS Total_Revenue FROM orders;










-- Advance Questions : 

-- 1) Retrieve the total number of books sold for each genre:
SELECT b.Genre,SUM(Quantity) AS total_books_sold
FROM books b
JOIN orders o
ON b.Book_ID=o.Book_ID
GROUP BY b.Genre;



-- 2) Find the average price of books in the "Fantasy" genre:
SELECT AVG(Price) FROM books
WHERE Genre='Fantasy';



-- 3) List customers who have placed at least 2 orders:
SELECT c.Name,o.Quantity AS total_orders FROM customers c
JOIN orders o
ON c.Customer_ID=o.Customer_ID
WHERE o.Quantity>=2;


-- 4) Find the most frequently ordered book:
SELECT b.Title,o.Quantity FROM books b
JOIN orders o
ON b.Book_ID=o.Book_ID
ORDER BY o.Quantity DESC
LIMIT 1;



-- 5) Show the top 3 most expensive books of 'Fantasy' Genre :
SELECT Title,Genre,Price FROM books 
WHERE Genre='Fantasy'
ORDER BY Price DESC
LIMIT 3;


-- 6) Retrieve the total quantity of books sold by each author:
SELECT b.Author,SUM(o.Quantity) AS total_quantity
FROM books b
JOIN orders o
ON b.Book_ID=o.Book_ID
GROUP BY b.Author;



-- 7) List the cities where customers who spent over $30 are located:
SELECT DISTINCT c.City FROM customers c
JOIN orders o
ON c.Customer_ID=o.Customer_ID
GROUP BY c.Customer_ID,c.City
HAVING SUM(o.Total_Amount)>30;



-- 8) Find the customer who spent the most on orders:
SELECT c.Customer_ID,c.Name,c.Country,SUM(o.Total_Amount) AS total_spent FROM customers c
JOIN orders o
ON c.Customer_ID=o.Customer_ID
GROUP BY c.Customer_ID,c.Name,c.Country
ORDER BY total_spent Desc
LIMIT 1;





-- 9) Calculate the stock remaining after fulfilling all orders:
SELECT b.Book_ID , b.Title, b.Stock AS original_stock, COALESCE(SUM(o.Quantity),0) AS Total_sold,
b.Stock-COALESCE(SUM(o.Quantity),0) AS Remaining_stock
FROM books b
LEFT JOIN orders o
ON b.Book_ID=o.Book_ID
GROUP BY b.Book_ID,b.Title,b.Stock;




-- Business Insights
-- 1) Which genre genrates the highest revenue?
USE OnlineBookstore;
SELECT b.Genre,SUM(o.Total_Amount) AS Total_Revenue 
FROM books b
JOIN orders o
ON b.Book_ID=o.Book_ID
GROUP BY b.Genre
ORDER BY Total_Revenue DESC
LIMIT 1;


-- 2) Which Top 5 books are bestsellers?
SELECT b.Title,b.Author,SUM(o.Quantity) AS Total_Quantity_Sold,SUM(o.Total_Amount) AS Total_Revenue 
FROM books b
JOIN orders o
ON b.Book_ID=o.Book_ID
GROUP BY b.Book_ID,b.Author,b.Title
ORDER BY Total_Revenue DESC
LIMIT 5;



-- 3) Which customer contribute the most revenue?
SELECT c.Name,SUM(o.Total_Amount),c.Country AS Total_Revenue
FROM customers c
JOIN orders o
ON c.Customer_ID=o.Customer_ID
GROUP BY c.Customer_ID,c.Name,c.Country
ORDER BY Total_Revenue DESC
LIMIT 1;




-- 4) Which month generates the most sales?
SELECT MONTHNAME(STR_TO_DATE(Order_Date,'%d-%m-%y')) AS Sales_month, SUM(Total_Amount) AS Monthly_sales
FROM orders
GROUP BY MONTHNAME(STR_TO_DATE(Order_Date,'%d-%m-%y')),MONTH(STR_TO_DATE(Order_Date,'%d-%m-%y'))
ORDER BY Monthly_sales DESC
LIMIT 1;



-- 5) Which books need restocking?
SELECT Book_ID,Title,Stock
FROM books
WHERE Stock<=10
ORDER BY Stock ;


-- 6) Which books are never been ordered?
SELECT b.Book_Id,b.Title
FROM books b
LEFT JOIN orders o
ON b.Book_ID=o.Book_ID
WHERE o.Book_ID IS NULL;


-- 7) Which author generates most sales?
SELECT b.Author,SUM(o.Total_Amount) AS Total_Revenue FROM books b
JOIN orders o
ON b.Book_ID=o.Book_ID
GROUP BY b.Author
ORDER BY Total_Revenue DESC 
LIMIT 1;
