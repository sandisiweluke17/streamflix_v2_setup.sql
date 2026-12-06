-- Q1. Number of users who signed up in each month
SELECT strftime('%Y-%m', signup_date) AS month, COUNT(*) AS signups
FROM users GROUP BY month ORDER BY month;
