-- Look the customer table

SELECT top 20 *
FROM customer;

-- Let's anwser some business questions
 -- Q1) What is the total revenue genrated by male vs. female customers?

SELECT gender,
       SUM(purchase_amount) AS total_revenue
FROM customer
GROUP BY gender;

 -- Q2) Which customers used a discount but still spent more than the average purchase amount?

SELECT customer_id,
       purchase_amount
FROM customer
WHERE discount_applied = 'Yes'
  AND purchase_amount >
    (SELECT AVG(purchase_amount)
     FROM customer) 
     

 -- Q3) Which are the top 5 products with the highest average review rating?

SELECT top 5 item_purchased,
    round(avg(review_rating), 2) AS average_product_rating
FROM customer
GROUP BY item_purchased
ORDER BY avg(review_rating) DESC;

 -- Q4) Compare the average Purchase Amounts between Standard and Express Shipping.

SELECT shipping_type,
       cast(round(avg(cast(purchase_amount AS decimal)), 2) AS decimal(18, 2)) AS avg_purchase_amount
FROM customer
WHERE shipping_type IN ('Standard',
                        'Express')
GROUP BY shipping_type 

 -- Q5) Do subscribed customers spend more? Compare average spend and total revenue
--between subscribers and non-subscribers.

SELECT subscription_status,
       count(customer_id) AS total_customers,
       cast(round(avg(cast(purchase_amount AS decimal(18, 2))), 2) AS decimal(18, 2)) AS average_spend,
       cast(round(sum(cast(purchase_amount AS decimal(18, 2))), 2) AS decimal(18, 2)) AS total_spend
FROM customer
GROUP BY subscription_status
ORDER BY total_spend,
         average_spend DESC;

 -- Q6) Which 5 products have the highest percentage of purchases with discounts applied?

SELECT top 5 item_purchased,
    cast(
        round(100 * cast(
            sum(CASE
                WHEN discount_applied = 'Yes' THEN 1 ELSE 0 END
            ) AS decimal(18, 2)) / count(*), 2
        ) AS decimal(18, 2)
    ) AS discount_rate
FROM customer
GROUP BY item_purchased
ORDER BY discount_rate DESC;

 -- Q7) Segment customers into New, Returning, and Loyal based on their total
 -- number of previous purchases, and show the count of each segment.
WITH customer_type AS
  (SELECT customer_id,
          previous_purchases,
          CASE
              WHEN previous_purchases = 1 THEN 'New'
              WHEN previous_purchases BETWEEN 2 AND 15 THEN 'Returning'
              ELSE 'Loyal'
          END AS customer_segment
   FROM customer)
SELECT customer_segment,
       count(*) AS "Number of Customers"
FROM customer_type
GROUP BY customer_segment;

 -- Q8) What are the top 3 most purchased products within each category?
WITH item_counts AS
  (SELECT category,
          item_purchased,
          count(customer_id) AS total_orders,
          row_number() over(PARTITION BY category
                            ORDER BY count(customer_id) DESC) AS item_rank
   FROM customer
   GROUP BY category,
            item_purchased)

SELECT item_rank,
       category,
       item_purchased,
       total_orders
FROM item_counts
WHERE item_rank <= 3;

 -- Q9) Are customers who are repeat buyers (more than 5 previous purchases) also likely to subscribe?

SELECT subscription_status,
       count(customer_id) AS repeat_buyers
FROM customer
WHERE previous_purchases > 5
GROUP BY subscription_status
ORDER BY repeat_buyers DESC;

 -- Q10) What is the revenue contribution of each age group?

SELECT age_group,
       sum(purchase_amount) AS total_revenue
FROM customer
GROUP BY age_group
ORDER BY total_revenue DESC;