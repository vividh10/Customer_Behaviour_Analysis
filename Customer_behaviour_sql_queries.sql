select * from customer limit 20;	

--Q1. what is the total generated from male vs female customers?
SELECT gender, SUM ("Purchase_Amount_(usd)") AS revenue 
FROM customer
GROUP BY gender;

--Q2. WHICH CUSTOMER USED DISCOUNT BUT STILL SPEND MORE THAN THE AVERAGE PURCHASE AMOUNT ?
SELECT customer_id, "Purchase_Amount_(usd)"
from customer
where discount_applied='Yes' and "Purchase_Amount_(usd)"  >= (SELECT AVG ("Purchase_Amount_(usd)") FROM customer);

--Q3. which are the top 5 products with the higest average review rating ?

SELECT item_purchased,
ROUND(AVG (review_rating::numeric),2) as average_review_rating
FROM customer
GROUP BY item_purchased
ORDER BY avg(review_rating) desc
limit 5;

--Q4. COMPARE THE AVERAGE PURCHASE AMOUNT BETWEEN STANDARD AND EXPRESS SHIPPING.

SELECT shipping_type,
ROUND(AVG("Purchase_Amount_(usd)"::numeric),2) 
FROM customer 
WHERE shipping_type in ('Standard','Express')
GROUP BY shipping_type;

--Q5. DO SUBSCRIBERS CUSTOMERS SPEND MORE? COMPARE AVERAGE SPEND
-- AND TOTAL REVENUE BETWEEN SUBSCRIBERS AND NON-SUBSCRIBERS.
SELECT subscription_status,
count(customer_id) as total_customer,
ROUND(AVG ("Purchase_Amount_(usd)"::numeric),2) AS average_spend,
ROUND(SUM ("Purchase_Amount_(usd)"::numeric),2) AS total_revenue
from customer
GROUP BY subscription_status
ORDER BY total_revenue,average_spend;

--Q6. WHICH 5 PRODUCT HAVE THE HIGHEST PERCENTAGE OF 
--PURCHASES WITH DISCOUNTS APPLIED?
SELECT item_purchased,
ROUND(100*sum(case when discount_applied='Yes' then 1 else 0 end)/count(*),2) as percentage_of_purchase
from customer
group by item_purchased
order by percentage_of_purchase desc
limit 5;

--Q7. SEGMENT CUSTOMERS INTO NEW ,RETURNING ,LOYAL BASED ON THIER NUMBER
--OF PREVIOUS PURCHASES, AND SHOW THE COUNT OF EACH SEGMENT.
WITH customer_type  AS(
SELECT customer_id,previous_purchases,
CASE
    WHEN previous_purchases=1 THEN 'NEW'
	WHEN Previous_purchases BETWEEN 2 AND 10 THEN 'RETURNING'
	ELSE 'LOYAL'
	END AS customer_segment
FROM customer
)
SELECT customer_segment,COUNT(*) AS "number_of_customer"
from customer_type
GROUP BY customer_segment;

--Q8. WHAT ARE THE TOP 3 MOST PURCHASED PRODUCTS WITHIN EACH CATEGORY?
WITH item_counts AS(
SELECT category,
item_purchased,
COUNT (customer_id) AS total_order,
ROW_NUMBER() OVER(PARTITION BY category ORDER BY COUNT (customer_id )DESC) as item_rank
FROM customer
GROUP BY category,item_purchased
)
SELECT item_rank,category,item_purchased,total_order
FROM item_counts
WHERE item_rank <=3;

--Q9. ARE CUSTOMER WHO ARE REPEAT BUYERS(MORE THEN 5 PREVIOUS PURCHASES ) ARE LIKLY TO SUBSCRIBE ?
SELECT subscription_status,
COUNT(customer_id) AS repeated_buyers
FROM customer
where previous_purchases >5
GROUP BY subscription_status;



--Q10.what is the revenue contribution of each age group ?

SELECT age_group,
SUM("Purchase_Amount_(usd)") AS total_revenue
FROM customer
GROUP BY age_group
ORDER BY total_revenue desc;





