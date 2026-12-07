# Process Journal

## Setting up and checking the database
I started by running streamflix_v2_setup.sql in SQLiteOnline to create and populate the database. I checked that the tables contained the correct number of records: 20 users, 14 shows, 120 views and 69 payments. I then worked through the SQL questions and compared my results with the checkpoints provided in the assignment, including January revenue of R447, 9 users above average, Ocean Deep with 13 plays, Palesa Moloi with 400 viewing minutes and January retention of 66.7%.

## The hardest concept and how it clicked
The hardest concept for me was using window functions, especially PARTITION BY. At first, I struggled to understand how it worked with ranking. I eventually understood that PARTITION BY separates the data into groups and restarts the ranking within each group, making it easier to compare results within different categories.

## Challenges I faced and the resolutions
One challenge was that some countries were written in different formats, which affected the results. I used UPPER(TRIM(country)) to make the values consistent. I also discovered that three users had never watched anything. Using an ordinary JOIN excluded these users, so I used a LEFT JOIN in Q20 to include them. Another issue was percentage calculations, which I corrected by using 100.0 instead of 100 to avoid whole-number division. I also checked results where ties occurred and where the first month's growth returned NULL because there was no previous month to compare.
