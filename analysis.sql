-- Q1. Number of users who signed up in each month
SELECT strftime('%Y-%m', signup_date) AS month, COUNT(*) AS signups
FROM users GROUP BY month ORDER BY month;

-- Q2. Total revenue collected in each month, earliest month first
SELECT strftime('%Y-%m', pay_date) AS month, SUM(amount) AS revenue
FROM payments GROUP BY month ORDER BY month;

-- Q3. Days stayed for each cancelled user (cancel_date minus signup_date), longest first
SELECT full_name,
       julianday(cancel_date) - julianday(signup_date) AS days_stayed
FROM users
WHERE cancel_date IS NOT NULL
ORDER BY days_stayed DESC;

-- Q4. Average age of users on each plan
-- Note: AVG ignores NULL ages, so each average uses only users whose age is known
SELECT plan,
       ROUND(AVG(age), 1) AS avg_age
FROM users
GROUP BY plan
ORDER BY plan;
