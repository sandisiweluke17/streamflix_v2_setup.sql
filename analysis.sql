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

-- Q5. Users who watched more than the overall average, with their total minutes
WITH watch_time AS (
    SELECT user_id, SUM(minutes_watched) AS total
    FROM views
    GROUP BY user_id
)
SELECT u.full_name, w.total
FROM watch_time w
JOIN users u ON u.user_id = w.user_id
WHERE w.total > (SELECT AVG(total) FROM watch_time)
ORDER BY w.total DESC;

-- Q6. Total revenue per plan and each plan's share of all revenue
WITH plan_revenue AS (
    SELECT u.plan, SUM(p.amount) AS revenue
    FROM payments p
    JOIN users u ON u.user_id = p.user_id
    GROUP BY u.plan
)
SELECT plan,
       revenue,
       ROUND(100.0 * revenue / (SELECT SUM(revenue) FROM plan_revenue), 1) AS pct_of_total
FROM plan_revenue
ORDER BY revenue DESC;

-- Q7. Shows played more than the average number of plays
WITH show_plays AS (
    SELECT s.title, COUNT(*) AS plays
    FROM views v
    JOIN shows s ON s.show_id = v.show_id
    GROUP BY s.show_id
)
SELECT title, plays
FROM show_plays
WHERE plays > (SELECT AVG(plays) FROM show_plays)
ORDER BY plays DESC;

-- Q8. Most engaged user (most minutes watched) in each country
-- Note: country is cleaned with UPPER(TRIM(...)) because it has messy spellings.
-- Users who never watched anything are excluded by the JOIN (they have 0 minutes).
WITH user_watch AS (
    SELECT u.user_id,
           u.full_name,
           UPPER(TRIM(u.country)) AS country,
           SUM(v.minutes_watched) AS total
    FROM users u
    JOIN views v ON v.user_id = u.user_id
    GROUP BY u.user_id
),
ranked AS (
    SELECT country, full_name, total,
           ROW_NUMBER() OVER (PARTITION BY country ORDER BY total DESC) AS rn
    FROM user_watch
)
SELECT country, full_name, total
FROM ranked
WHERE rn = 1
ORDER BY country;

-- Q9. Rank all shows by number of plays, most-played first
SELECT title, plays,
       RANK() OVER (ORDER BY plays DESC) AS rnk
FROM (
    SELECT s.title, COUNT(*) AS plays
    FROM views v
    JOIN shows s ON s.show_id = v.show_id
    GROUP BY s.show_id
)
ORDER BY rnk, title;

-- Q10. Most-watched show in each genre
-- Note: Code Red and Cyber Hunt tie on 10 plays in Thriller; the title tie-breaker picks Code Red.
WITH ranked AS (
    SELECT s.genre,
           s.title,
           COUNT(*) AS plays,
           ROW_NUMBER() OVER (
               PARTITION BY s.genre
               ORDER BY COUNT(*) DESC, s.title
           ) AS rn
    FROM views v
    JOIN shows s ON s.show_id = v.show_id
    GROUP BY s.show_id
)
SELECT genre, title, plays
FROM ranked
WHERE rn = 1
ORDER BY genre;

-- Q11. Rank users within their plan by total watch time, highest first
-- Note: users who never watched anything are excluded by the JOIN (no views, no total).
WITH user_watch AS (
    SELECT u.plan,
           u.full_name,
           SUM(v.minutes_watched) AS total
    FROM users u
    JOIN views v ON v.user_id = u.user_id
    GROUP BY u.user_id
)
SELECT plan,
       full_name,
       total,
       RANK() OVER (PARTITION BY plan ORDER BY total DESC) AS rnk
FROM user_watch
ORDER BY plan, rnk, full_name;

-- Q12. Each show's plays as a percentage of all plays, most-played first
SELECT title,
       plays,
       ROUND(100.0 * plays / SUM(plays) OVER (), 1) AS pct_of_plays
FROM (
    SELECT s.title, COUNT(*) AS plays
    FROM views v
    JOIN shows s ON s.show_id = v.show_id
    GROUP BY s.show_id
)
ORDER BY plays DESC, title;

-- Q13. Split users into four engagement quartiles by total watch time
-- Quartile 1 = most engaged, quartile 4 = least engaged.
-- Note: users who never watched anything are excluded (no views, no total).
-- 17 users can't split evenly into 4, so quartile 1 gets 5 users and the others get 4.
WITH user_watch AS (
    SELECT u.full_name,
           SUM(v.minutes_watched) AS total
    FROM users u
    JOIN views v ON v.user_id = u.user_id
    GROUP BY u.user_id
)
SELECT full_name,
       total,
       NTILE(4) OVER (ORDER BY total DESC) AS quartile
FROM user_watch
ORDER BY total DESC, full_name;

-- Q14. Monthly revenue and a running (cumulative) total, earliest month first
WITH monthly AS (
    SELECT strftime('%Y-%m', pay_date) AS month,
           SUM(amount) AS revenue
    FROM payments
    GROUP BY month
)
SELECT month,
       revenue,
       SUM(revenue) OVER (ORDER BY month) AS running_total
FROM monthly
ORDER BY month;

-- Q15. Signups per month and the month-over-month change
-- Note: the first month's change is NULL because there is no previous month.
WITH monthly AS (
    SELECT strftime('%Y-%m', signup_date) AS month,
           COUNT(*) AS signups
    FROM users
    GROUP BY month
)
SELECT month,
       signups,
       signups - LAG(signups) OVER (ORDER BY month) AS change
FROM monthly
ORDER BY month;

-- Q16. Monthly revenue and the percentage change from the previous month
-- Note: the first month has no previous month, so its change is NULL.
WITH monthly AS (
    SELECT strftime('%Y-%m', pay_date) AS month,
           SUM(amount) AS revenue
    FROM payments
    GROUP BY month
),
with_prev AS (
    SELECT month,
           revenue,
           LAG(revenue) OVER (ORDER BY month) AS prev_revenue
    FROM monthly
)
SELECT month,
       revenue,
       prev_revenue,
       ROUND(100.0 * (revenue - prev_revenue) / prev_revenue, 1) AS pct_change
FROM with_prev
ORDER BY month;

-- Q17. User 1's views in date order and the days since their previous view
-- Note: the first view has no previous view, so days_since_prev is NULL.
SELECT view_id,
       watch_date,
       julianday(watch_date)
         - julianday(LAG(watch_date) OVER (ORDER BY watch_date, view_id)) AS days_since_prev
FROM views
WHERE user_id = 1
ORDER BY watch_date, view_id;

-- Q18. Cohort retention: users by signup month, how many are still active, and retention %
SELECT strftime('%Y-%m', signup_date) AS cohort,
       COUNT(*) AS total_users,
       SUM(is_active) AS still_active,
       ROUND(100.0 * SUM(is_active) / COUNT(*), 1) AS retention_pct
FROM users
GROUP BY cohort
ORDER BY cohort;

-- Q19. Cohorts ordered by retention, best first and worst last
-- Note: June has only 1 user, so its 100% is not reliable.
-- February to May tie at 75.0%; cohort month is used as the tie-breaker.
WITH cohorts AS (
    SELECT strftime('%Y-%m', signup_date) AS cohort,
           COUNT(*) AS total_users,
           SUM(is_active) AS still_active,
           ROUND(100.0 * SUM(is_active) / COUNT(*), 1) AS retention_pct
    FROM users
    GROUP BY cohort
)
SELECT cohort,
       total_users,
       retention_pct
FROM cohorts
ORDER BY retention_pct DESC, cohort;

-- Q20. Does watching anything predict whether a user stays subscribed?
-- Business question: are users who never watch StreamFlix the ones who cancel?
-- If so, management should push new subscribers to watch something soon after signing up.
-- Technique: CTE + LEFT JOIN + COALESCE + CASE (LEFT JOIN keeps the users with no views).
WITH user_watch AS (
    SELECT u.user_id,
           u.is_active,
           COALESCE(SUM(v.minutes_watched), 0) AS total_minutes
    FROM users u
    LEFT JOIN views v ON v.user_id = u.user_id
    GROUP BY u.user_id
)
SELECT CASE WHEN total_minutes = 0 THEN 'Never watched' ELSE 'Watched' END AS viewer_type,
       COUNT(*) AS users,
       SUM(is_active) AS still_active,
       ROUND(100.0 * SUM(is_active) / COUNT(*), 1) AS retention_pct
FROM user_watch
GROUP BY viewer_type
ORDER BY retention_pct;

