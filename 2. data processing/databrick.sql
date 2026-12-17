

---this is the first code ---
    select * 
from brighttv.brighttvshop.user_profiles;

SELECT *
FROM brighttv.brighttvshop.user_profiles
WHERE LOWER(TRIM(name)) <> 'none'
  AND LOWER(TRIM(surname)) <> 'none'
  AND LOWER(TRIM(email)) <> 'none'
  AND LOWER(TRIM(gender)) <> 'none'
  AND LOWER(TRIM(race)) <> 'none'
  AND age IS NOT NULL
  AND LOWER(TRIM(province)) <> 'none'
  AND LOWER(TRIM('Social Media Handle')) <> 'none';

  select 
  SUM(CASE
        WHEN LOWER(TRIM(gender)) = 'female' THEN 1
        ELSE 0
    END) AS total_females,

    SUM(CASE
        WHEN LOWER(TRIM(gender)) = 'male' THEN 1
        ELSE 0
    END) AS total_males
FROM brighttv.brighttvshop.user_profiles;

--this is the big code for user profiles--
select name,
  surname,
  email,
  gender,
  race,
  age,
  province,
  'Social Media Handle',
    SUM(CASE
        WHEN LOWER(TRIM(gender)) = 'female' THEN 1
        ELSE 0
    END) AS total_females,

    SUM(CASE
        WHEN LOWER(TRIM(gender)) = 'male' THEN 1
        ELSE 0
    END) AS total_males

FROM brighttv.brighttvshop.user_profiles
WHERE LOWER(TRIM(name)) <> 'none'
  AND LOWER(TRIM(surname)) <> 'none'
  AND LOWER(TRIM(email)) <> 'none'
  AND LOWER(TRIM(gender)) <> 'none'
  AND LOWER(TRIM(race)) <> 'none'
  AND age IS NOT NULL
  AND LOWER(TRIM(province)) <> 'none'
  AND LOWER(TRIM('Social Media Handle')) <> 'none'
GROUP by name,
  surname,
  email,
  gender,
  race,
  age,
  province,
  'Social Media Handle';
  
select * 
from brighttv.brighttvshop.viewership;

SELECT *
FROM brighttv.brighttvshop.viewership
WHERE UserID0 IS NULL
   OR Channel2 IS NULL
   OR RecordDate2 IS NULL
   OR 'Duration 2' IS NULL
   OR userid4 IS NULL;

  SELECT
    Channel2,
    COUNT(*) AS total_viewing_records,
    COUNT(DISTINCT UserID0) AS unique_viewers
    
FROM brighttv.brighttvshop.viewership
GROUP BY Channel2;

SELECT
    Channel2,

    CASE
        WHEN HOUR(TRY_CAST(RecordDate2 AS TIMESTAMP)) BETWEEN 6 AND 11
            THEN 'Morning'

        WHEN HOUR(TRY_CAST(RecordDate2 AS TIMESTAMP)) BETWEEN 12 AND 16
            THEN 'Afternoon'

        WHEN HOUR(TRY_CAST(RecordDate2 AS TIMESTAMP)) BETWEEN 17 AND 20
            THEN 'Evening'

        ELSE 'Night'
    END AS viewing_period,

    COUNT(*) AS total_viewing_records,
    COUNT(DISTINCT UserID0) AS unique_viewers

FROM brighttv.brighttvshop.viewership
GROUP BY
    Channel2,
    viewing_period

ORDER BY
    viewing_period,
    total_viewing_records DESC;

    select --gives min and max start and end time
min(TRY_CAST(RecordDate2 AS TIMESTAMP)) AS  start_time,
max(TRY_CAST(RecordDate2 AS TIMESTAMP)) AS end_time
from brighttv.brighttvshop.viewership;

SELECT --gives the day and month name
    RecordDate2,
    DAYNAME(RecordDate2) AS Day_name, --gives the name of the day. creates a new column.
    MONTHNAME(RecordDate2) AS Month_name --gives the name of the month. creates new column.
    from brighttv.brighttvshop.viewership
    ORDER BY month_name ASC;

    select dayname(RecordDate2) as day_name,
 CASE 
        WHEN DAYNAME(RecordDate2) IN ('Sat','Sun') THEN 'Weekend'
        WHEN DAYNAME(RecordDate2) IN ('Mon','Tue','Wed','Thu','Fri') THEN 'Weekday'
    END AS day_classification
    from brighttv.brighttvshop.viewership
    order by day_name asc;

    select 
     HOUR(TRY_CAST(RecordDate2 AS TIMESTAMP)) AS time_classification;
     
SELECT
    RecordDate2,
    `Duration 2`,
    TRY_ADD(
        TRY_CAST(RecordDate2 AS TIMESTAMP),
        MAKE_INTERVAL(
            0, 0, 0, 0, 0,
            HOUR(TRY_CAST(`Duration 2` AS TIMESTAMP)) * 60
                + MINUTE(TRY_CAST(`Duration 2` AS TIMESTAMP)),
            SECOND(TRY_CAST(`Duration 2` AS TIMESTAMP))
        )
    ) AS hour_end
FROM brighttv.brighttvshop.viewership;


--this is the big code  for viewership--

CREATE OR REPLACE TEMP VIEW brighttv_viewership_analysis AS

SELECT
    UserID0,
    Channel2,
    RecordDate2,
    `Duration 2`,

    -- Viewing date and time
    TRY_CAST(RecordDate2 AS TIMESTAMP) AS viewing_datetime,
    
   
    TRY_ADD(
        TRY_CAST(RecordDate2 AS TIMESTAMP),
        MAKE_INTERVAL(
            0, 0, 0, 0, 0,
            HOUR(TRY_CAST(`Duration 2` AS TIMESTAMP)) * 60
                + MINUTE(TRY_CAST(`Duration 2` AS TIMESTAMP)),
            SECOND(TRY_CAST(`Duration 2` AS TIMESTAMP))
        )
    ) AS hour_end,

    -- Extract day name
    DAYNAME(TRY_CAST(RecordDate2 AS TIMESTAMP)) AS day_name,

    -- Extract month name
    MONTHNAME(TRY_CAST(RecordDate2 AS TIMESTAMP)) AS month_name,

    -- Classify weekday and weekend
    CASE
        WHEN DAYOFWEEK(TRY_CAST(RecordDate2 AS TIMESTAMP)) IN (1, 7)
            THEN 'Weekend'
        ELSE 'Weekday'
    END AS day_classification,

    -- Classify viewing periods
    CASE
        WHEN HOUR(TRY_CAST(RecordDate2 AS TIMESTAMP)) BETWEEN 6 AND 11
            THEN 'Morning'

        WHEN HOUR(TRY_CAST(RecordDate2 AS TIMESTAMP)) BETWEEN 12 AND 16
            THEN 'Afternoon'

        WHEN HOUR(TRY_CAST(RecordDate2 AS TIMESTAMP)) BETWEEN 17 AND 20
            THEN 'Evening'

        ELSE 'Night'
    END AS viewing_period,

    -- Total viewing records per channel
    COUNT(*) AS total_viewing_records,

    --total viewing unique viewers--
    COUNT(DISTINCT UserID0) AS unique_viewers,
    ROUND(
        SUM(
            HOUR(TRY_CAST(`Duration 2` AS TIMESTAMP)) * 3600
            + MINUTE(TRY_CAST(`Duration 2` AS TIMESTAMP)) * 60
            + SECOND(TRY_CAST(`Duration 2` AS TIMESTAMP))
        ) / 3600,
        2
    ) AS total_viewing_hours


FROM brighttv.brighttvshop.viewership
WHERE UserID0 IS NOT NULL
  AND Channel2 IS NOT NULL
  AND RecordDate2 IS NOT NULL
  AND `Duration 2` IS NOT NULL
  group by viewing_period,
    UserID0,
    Channel2,
    viewing_datetime,
    day_name,
    month_name,
    RecordDate2,
    `Duration 2`,
    day_classification
    ORDER BY total_viewing_hours DESC;

    CREATE OR REPLACE TEMP VIEW brighttv_viewership_analysis AS

SELECT
    UserID0,
    Channel2,
    RecordDate2,
    `Duration 2`,
    DAYNAME(TRY_CAST(RecordDate2 AS TIMESTAMP)) AS day_name,
    MONTHNAME(TRY_CAST(RecordDate2 AS TIMESTAMP)) AS month_name,
    CASE
        WHEN DAYOFWEEK(TRY_CAST(RecordDate2 AS TIMESTAMP)) IN (1, 7)
        THEN 'Weekend'
        ELSE 'Weekday'
    END AS day_classification,
    CASE
        WHEN HOUR(TRY_CAST(RecordDate2 AS TIMESTAMP)) BETWEEN 6 AND 11 THEN 'Morning'
        WHEN HOUR(TRY_CAST(RecordDate2 AS TIMESTAMP)) BETWEEN 12 AND 16 THEN 'Afternoon'
        WHEN HOUR(TRY_CAST(RecordDate2 AS TIMESTAMP)) BETWEEN 17 AND 20 THEN 'Evening'
        ELSE 'Night'
    END AS viewing_period
FROM brighttv.brighttvshop.viewership;


    
    


    --joining the 2 tables--

    SELECT
    u.UserID,
    u.name,
    u.surname,
    u.email,
    u.gender,
    u.race,
    u.age,
    u.province,
    u.`Social Media Handle`,
    v.Channel2,
    v.RecordDate2,
    v.`Duration 2`,
    v.day_classification,
    v.month_name,
    v.viewing_period
FROM brighttv_viewership_analysis v
FULL OUTER JOIN brighttv.brighttvshop.user_profiles u
    ON v.UserID0 = u.UserID;
