# StreamFlix Growth Analysis
An SQL analysis of StreamFlix's performance over six months (January to June 2026), focusing on three key questions: whether revenue is growing or slowing down, which signup months attract the most valuable subscribers, and how well the platform retains its users. The project uses SQLite features such as date functions, CTEs, window functions (RANK, ROW_NUMBER, NTILE, LAG and running totals), and cohort retention analysis.

## Files
- streamflix_v2_setup.sql:  builds the database (users, shows, views and payments tables)
- analysis.sql : all queries, numbered Q1 to Q20, each under a comment
- FINDINGS.md : the growth report for StreamFlix management
- PROCESS.md : my project journal: approach, challenges and fixes
- README.md : this page
## How to run it

1. Open [sqliteonline.com].
2. Paste in and run ‘streamflix_v2_setup.sql’ .
3. Run the queries in ‘analysis.sql’ one at a time.

## Headline findings

- Growth is slowing. Revenue rose every month, reaching R10,681 in total, but monthly growth fell from 144.5% in February to 1.9% in June. Signups dropped from 4 a month to 1 in June, and paying users stayed at 17 in both May and June.
- Premium earns the most, Basic leaks the most. Premium brings in 50.3% of revenue, while Basic keeps only 33.3% of its users.
- Users who never watch, leave. All 3 users who never watched anything cancelled, compared with 88.2% retention among users who did watch. StreamFlix should get new subscribers watching early.
