-- Create and Use Database
-- CREATE DATABASE pizza_db;
USE pizza_db;

-- View Tables
SELECT * FROM order_details;
SELECT * FROM orders;
SELECT * FROM pizza_types;
SELECT * FROM pizzas;

-- Total Number of Orders Placed
SELECT 
    COUNT(order_id) AS Total_Sales
FROM
    order_details;

-- Total Revenue Generated from Pizza Sales
SELECT 
    SUM(order_details.quantity * pizzas.price) AS Total_Revenue
FROM
    order_details
        JOIN pizzas ON pizzas.pizza_id = order_details.pizza_id;

-- Highest-Priced Pizza
SELECT 
    *
FROM
    pizzas
ORDER BY price DESC
LIMIT 1;

SELECT 
    pizza_types.name, pizzas.price
FROM
    pizza_types
        JOIN pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id
ORDER BY price DESC
LIMIT 1;

-- Most Common Pizza Size Ordered
SELECT 
    quantity, COUNT(order_details_id) AS Order_Count
FROM
    order_details
GROUP BY quantity;

SELECT 
    pizzas.size,
    COUNT(order_details.order_details_id) AS Order_Count
FROM
    pizzas
        JOIN order_details ON order_details.pizza_id = pizzas.pizza_id
GROUP BY pizzas.size
ORDER BY Order_Count DESC;

-- Top 5 Most Ordered Pizza Types (by Quantity)
SELECT 
    pizza_types.name,
    SUM(order_details.quantity) AS Total_Quantity
FROM
    pizza_types
        JOIN pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id
        JOIN order_details ON pizzas.pizza_id = order_details.pizza_id
GROUP BY pizza_types.name
ORDER BY Total_Quantity DESC
LIMIT 5;

-- Total Quantity of Each Pizza Category Ordered
SELECT 
    pizza_types.category,
    SUM(order_details.quantity) AS Total_Quantity
FROM
    pizza_types
        JOIN pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id
        JOIN order_details ON pizzas.pizza_id = order_details.pizza_id
GROUP BY pizza_types.category;

-- Distribution of Orders by Hour of the Day
SELECT 
    HOUR(time) AS Hours, COUNT(order_id) AS Count_Orders
FROM
    orders
GROUP BY Hours
ORDER BY Count_Orders DESC;

-- Category-Wise Distribution of Pizzas
SELECT 
    category, COUNT(name) AS Pizza_Count
FROM
    pizza_types
GROUP BY category;

-- Average Number of Pizzas Ordered per Day
SELECT 
    ROUND(AVG(Sum_Quantity), 2) AS Avg_Qunatity
FROM
    (SELECT 
        orders.date, SUM(order_details.quantity) AS Sum_Quantity
    FROM
        orders
    JOIN order_details ON orders.order_id = order_details.order_id
    GROUP BY orders.date) AS Order_Qunatity;
    
-- Top 3 Most Ordered Pizza Types (by Revenue)
SELECT 
    pizza_types.name,
    ROUND(SUM(order_details.quantity * pizzas.price), 2) AS Total_Revenue
FROM
    pizza_types
        JOIN pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id
        JOIN order_details ON pizzas.pizza_id = order_details.pizza_id
GROUP BY pizza_types.name
ORDER BY Total_Revenue DESC
LIMIT 3;

-- Percentage Contribution of Each Pizza Category to Total Revenue
SELECT     Category,
    ROUND((Total_Revenue / (SELECT 
                    SUM(order_details.quantity * pizzas.price)
                FROM
                    order_details
                        JOIN pizzas ON pizzas.pizza_id = order_details.pizza_id) * 100),
            2) AS Percent_Revenue
FROM
    (SELECT 
        pizza_types.category AS Category,
            ROUND(SUM(order_details.quantity * pizzas.price), 2) AS Total_Revenue
    FROM
        pizza_types
    JOIN pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id
    JOIN order_details ON order_details.pizza_id = pizzas.pizza_id
    GROUP BY pizza_types.category
    ORDER BY Total_Revenue DESC) AS Percentage_Revenue;
    
-- Cumulative Revenue Generated Over Time
WITH Total_Sales AS (
    SELECT 
        orders.date, 
        SUM(order_details.quantity * pizzas.price) AS Total_Revenue
    FROM 
        order_details 
    JOIN pizzas ON pizzas.pizza_id = order_details.pizza_id
    JOIN orders ON orders.order_id = order_details.order_id
    GROUP BY orders.date
) 
SELECT 
    date,
    ROUND(SUM(Total_Revenue) OVER(ORDER BY date), 2) AS Datewise_Revenue 
FROM 
    Total_Sales;

-- Top 3 Most Ordered Pizza Types by Revenue (Per Category)
SELECT 
    name, 
    category, 
    Total_Revenue, 
    Rank_Revenue 
FROM (
    WITH Rank_Ordered_Pizzas AS (
        SELECT 
            pizza_types.name, 
            pizza_types.category, 
            SUM(order_details.quantity * pizzas.price) AS Total_Revenue
        FROM 
            pizza_types 
        JOIN pizzas ON pizzas.pizza_type_id = pizza_types.pizza_type_id
        JOIN order_details ON order_details.pizza_id = pizzas.pizza_id
        GROUP BY pizza_types.name, pizza_types.category
    ) 
    SELECT 
        name, 
        category, 
        Total_Revenue, 
        RANK() OVER(PARTITION BY category ORDER BY Total_Revenue DESC) AS Rank_Revenue 
    FROM Rank_Ordered_Pizzas
) AS Rank_Rev
WHERE Rank_Revenue <= 3;
