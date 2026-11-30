/*
Some simple churn metrics will be calculated in this file
1. customer churn rate:[(Lost customers / Customers at start × 100)]

The major issue is that our csv file contains transactions, and does not contain a 'cancelled' or 'returned' column.
Hence, I will define 'Lost' customers who did not make a purchase after a set amount of time since their last purchase (ie 90 days).
*/

WITH customer_recency AS(
	SELECT 
		MAX(invoice_date) AS customer_last_day,
		MAX(MAX(invoice_date)) OVER () AS dataset_end_date,
		customer_id
	FROM cleaned_retail_transactions
	GROUP BY customer_id
),
customer_churn AS( 
	SELECT
		dataset_end_date,
		customer_last_day,
		(JULIANDAY(dataset_end_date) - JULIANDAY(customer_last_day)) AS difference
	FROM customer_recency 
)

SELECT
    COUNT(*) AS total_customers,
    SUM(CASE WHEN difference > 90 THEN 1 ELSE 0 END) AS churned_customers,
    SUM(CASE WHEN difference <= 90 THEN 1 ELSE 0 END) AS active_customers,
    ROUND(SUM(CASE WHEN difference > 90 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS churn_rate_percentage
FROM customer_churn;


