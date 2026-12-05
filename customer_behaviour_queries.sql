select * from customer limit 20;

-- 1. Revenue Contribution by Gender
select gender, sum(purchase_amount) as revenue
from customer
group by gender;

-- 2. Customers Spending Above Average Despite Discounts
select customer_id, purchase_amount
from customer
where discount_applied = 'Yes' and (select avg(purchase_amount) from customer) <= purchase_amount;

-- 3. Highest-Rated Products
select item_purchased, round(avg(review_rating),2) as 'Average Product Rating'
from customer
group by item_purchased
order by avg(review_rating) desc
limit 5;

-- 4. Evaluation of Shipping Preferences
select shipping_type, round(avg(purchase_amount),2) as 'Average Purchase Amount'
from customer
where shipping_type in ('Standard','Express')
group by shipping_type;

-- 5. Subscription-Based Customer Analysis
select subscription_status, 
count(customer_id) as 'Total Customers',
round(avg(purchase_amount),2) as 'Average Spend', 
sum(purchase_amount) as 'Total Revenue'
from customer
group by subscription_status
order by subscription_status desc;

-- 6. Products Frequently Purchased with Discounts
select item_purchased, round(100*sum(case when discount_applied = 'Yes' then 1 else 0 end)/count(*),2) as Highest_percentage
from customer
group by item_purchased
order by Highest_percentage desc
limit 5;

-- 7. Customer Classification
with customer_type as(
select customer_id, previous_purchases,
case 
when previous_purchases = 1 then 'New'
when previous_purchases between 2 and 10 then 'Returning'
else 'Loyal'
end
as customer_segment
from customer)

select customer_segment, count(*) as number_of_customers
from customer_type
group by customer_segment;

-- 8. Best-Selling Products Across Categories 
with item_counts as (
    select category,
           item_purchased,
           COUNT(customer_id) as total_orders,
           row_number() over (partition by category order by COUNT(customer_id) desc) as item_rank
    from customer
    group by category, item_purchased
)
select item_rank,category, item_purchased, total_orders
from item_counts
where item_rank <=3;
 
-- 9. Relationship Between Repeat Purchases and Subscriptions
select subscription_status,
       COUNT(customer_id) as repeat_buyers
from customer
where previous_purchases > 5
group by subscription_status;

-- 10. Revenue Distribution Across Age Groups
select
    age_group,
    SUM(purchase_amount) as total_revenue
from customer
group by age_group
order by total_revenue desc;