-- --------------------------------
-- Tier 1 — Querying a Single Table
-- Skills: SELECT, WHERE, ORDER BY, DISTINCT, LIMIT, LIKE
-- --------------------------------

/* 1. List every book's title and price, with the most expensive first. */
SELECT *
FROM books
ORDER BY price DESC;

/* 2. Show the titles and publication years of all books published after the year 2000. */
SELECT title, publication_year
FROM books
WHERE publication_year > 2000;

/* 3. List the full details of all customers from the USA. */
SELECT *
FROM customers
WHERE country = "USA";

/* 4. The marketing team wants to know which countries we have customers in. List each
country only once. */
SELECT DISTINCT country
FROM customers;

/* 5. Show the 5 cheapest books (title and price). */
SELECT *
FROM books
ORDER BY price
LIMIT 5;

/* 6. Find every book whose title contains the word "Foundation". */
SELECT *
FROM books
WHERE title LIKE "%Foundation%";

/* 7. List all books that are out of stock (stock quantity of 0). */
SELECT *
FROM books
WHERE stock_quantity = 0;

-- --------------------------------
-- Tier 2 — Summarizing Data
-- Skills: COUNT, SUM, AVG, MIN, MAX, GROUP BY, HAVING
-- --------------------------------

/* 8. How many books does the store carry in total? */
SELECT COUNT(*) AS total_books
FROM books;

/* 9. What is the average price of a book? (Round it to 2 decimal places.) */
SELECT ROUND(AVG(price),2) AS average_price
FROM books;


/* 10. What are the highest and lowest book prices in the store? */
SELECT *, MIN(price) AS lowest_price, MAX(price) AS highest_price
FROM books
GROUP BY book_id;

/* 11. How many books belong to each genre? Show the genre_id and the count. (Stretch
the moment you're comfortable: show the genre name instead of its id — that needs a
join, which is Tier 3.) */
SELECT DISTINCT g.name, COUNT(b.genre_id)
FROM books AS b
INNER JOIN genres AS g
	ON b.genre_id = g.genre_id
GROUP BY b.genre_id;

/* 12. What is the total stock quantity held in each genre? */
SELECT DISTINCT g.name, SUM(b.stock_quantity) AS total_stock
FROM books AS b
INNER JOIN genres AS g
	ON b.genre_id = g.genre_id
GROUP BY b.genre_id;

/* 13. List only the genres that contain more than 3 books. */
SELECT DISTINCT g.name, COUNT(b.title) AS under_3
FROM books AS b
INNER JOIN genres AS g
	ON b.genre_id = g.genre_id
GROUP BY b.genre_id
HAVING under_3 > 3;

/* 14. For each order status (Completed, Shipped, etc.), count how many orders have it. */
SELECT DISTINCT status, COUNT(*) AS total_amount
FROM orders
GROUP BY status;

-- --------------------------------
-- Tier 3 — Combining Tables with JOINs
-- Skills: INNER JOIN, LEFT JOIN, joining 3+ tables, grouping across joins
-- --------------------------------

/* 15. List each book title alongside its author's full name (first and last name). */
SELECT b.title, a.first_name, a.last_name
FROM books AS b
INNER JOIN authors AS a 
	ON a.author_id = b.author_id;

/* 16. List each book title alongside its genre name. */
SELECT b.title, g.name
FROM books AS b
INNER JOIN genres AS g 
	ON g.genre_id = b.genre_id;

/* 17. Show every order's order id, order date, and the customer's full name. */
SELECT o.order_id,o.order_date,CONCAT(c.first_name, ' ' ,c.last_name) AS full_name
FROM orders AS o 
INNER JOIN customers AS c 
	ON c.customer_id = o.customer_id;

/* 18. Show each order item's book title, quantity, and unit price. */
SELECT b.title, oi.quantity, oi.unit_price
FROM order_items AS oi 
INNER JOIN books AS b 
	ON oi.book_id = b.book_id;

/* 19. List every author and how many books they have written. Authors with no books should
still appear, showing a count of 0. */
SELECT a.last_name, COUNT(b.book_id) AS publish
FROM authors AS a
LEFT JOIN books AS b
	ON a.author_id = b.author_id
GROUP BY a.author_id;

/* 20. List every customer's full name and how many orders they have placed. Customers who
have never ordered should still appear, showing 0. */
SELECT CONCAT(a.first_name, ' ' ,a.last_name) AS full_name, COUNT(b.author_id) AS publish
FROM authors AS a
INNER JOIN books AS b
	ON a.author_id = b.author_id
GROUP BY a.author_id;

/* 21. For each book that has at least one review, show its title and its average rating
(rounded to 1 decimal place). */
SELECT DISTINCT b.title, ROUND(AVG(r.rating),1) AS average_rate
FROM reviews AS r
INNER JOIN books AS b
	ON r.book_id = b.book_id
INNER JOIN customers AS c 
	ON r.customer_id = c.customer_id
GROUP BY b.title;

-- --------------------------------
-- Tier 4 — Subqueries & Nested Questions
-- Skills: subqueries in WHERE, NOT IN / NOT EXISTS, combining everything
-- --------------------------------

/* 22. Find all books priced above the average book price. */
SELECT *
FROM books
WHERE price > (
SELECT AVG(price)
FROM books
);

/* 23. Find all books that have never been ordered (they appear in books but never in
order_items) */
SELECT *
FROM books
WHERE book_id NOT IN (
SELECT book_id
FROM order_items
);

/* 24. Find all customers who have never placed an order. */
SELECT *
FROM customers
WHERE customer_id NOT IN (
SELECT customer_id
FROM reviews
);

/* 25. Which book has the most total reviews? Show the title and the number of reviews. */
SELECT b.title, COUNT(r.review_id) AS total_reviews
FROM books AS b
INNER JOIN reviews AS r
	ON b.book_id = r.book_id
GROUP BY b.book_id, b.title
HAVING EXISTS (
SELECT 1
FROM reviews
)
ORDER BY total_reviews DESC
LIMIT 1;

-- --------------------------------
-- Tier 5 — Stretch Challenges
/* These combine joins, grouping, and subqueries. This is where the real thinking is — don't worry if
they take some real effort. */
-- --------------------------------

/* 26. Which single book has sold the most total copies (sum of quantities across all orders)?
Show the title and the total copies sold. */
SELECT b.title, SUM(oi.quantity) AS total_sold
FROM books AS b
INNER JOIN order_items AS oi 
	ON b.book_id = oi.book_id
GROUP BY b.book_id, b.title
ORDER BY total_sold DESC
LIMIT 1;

/* 27. Show the total revenue (quantity * unit_price) generated by each genre,
highest first. */
SELECT g.name, SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM books AS b
LEFT JOIN genres AS g 
	ON g.genre_id = b.genre_id
RIGHT JOIN order_items AS oi
	ON oi.book_id = b.book_id
GROUP BY b.book_id, b.title
ORDER BY total_revenue DESC;

/* 28. Show each customer's full name and the total amount they have spent, highest
spender first. (Customers who never ordered can be left out or shown as 0 — your
choice; note which you did.) */
SELECT CONCAT(c.first_name,' ',c.last_name) AS full_name, SUM(oi.quantity * oi.unit_price) AS total_spent
FROM orders AS o
LEFT JOIN customers AS c 
	ON o.customer_id = c.customer_id
RIGHT JOIN order_items AS oi
	ON oi.order_id = o.order_id
GROUP BY c.customer_id, c.first_name
ORDER BY total_spent DESC;
-- Show the only the customers who have ordered

/* 29. Which author has the highest average review rating across all of their books? */
SELECT CONCAT(a.first_name,' ',a.last_name) AS full_name, ROUND(AVG(r.rating),2) AS average_rating
FROM books AS b
INNER JOIN authors AS a
	ON a.author_id = b.author_id
INNER JOIN reviews AS r
	ON r.book_id = b.book_id
GROUP BY a.author_id,a.first_name
ORDER BY average_rating DESC
LIMIT 1;

/* 30. (Hard) For each genre, find the most expensive book in that genre — show the genre
name, the book title, and its price. */
SELECT genre, title, price
FROM (
SELECT g.name AS genre, b.title, b.price, 
	ROW_NUMBER() OVER (
		PARTITION BY b.genre_id 
		ORDER BY b.price DESC, b.book_id
	) AS rn
FROM books AS b
INNER JOIN genres AS g
	ON g.genre_id = b.genre_id
) AS expensive_book
WHERE rn = 1;
