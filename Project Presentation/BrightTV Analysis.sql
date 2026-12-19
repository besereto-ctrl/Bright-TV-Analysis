CREATE OR REPLACE TABLE workspace.default.viewership_clean AS 
SELECT 
UserID,
Channel, RecordDate AS RecordDate_UTC,
TO_TIMESTAMP(RecordDate, 'M/d/yyyy H:mm') + INTERVAL 2 HOURS AS RecordDate_SA,
Duration, 
HOUR(Duration) * 3600 + MINUTE(Duration) * 60 + SECOND(Duration) AS Duration_seconds
FROM workspace.default.viewership
WHERE Duration IS NOT NULL;

--JOIN TABLES 
CREATE OR REPLACE TABLE workspace.default.brighttv_joined AS 
SELECT *
FROM workspace.default.viewership_clean v
LEFT JOIN workspace.default.user_profiles u 
USING (UserID);

SELECT * FROM workspace.default.brighttv_joined;

--Check number of records
SELECT COUNT (*) AS Total_records FROM workspace.default.brighttv_joined;

--check duplicates 
SELECT *,
COUNT(*)
FROM workspace.default.brighttv_joined
GROUP BY ALL
HAVING COUNT(*) >1;

--check nulls 
SELECT *
FROM workspace.default.brighttv_joined
WHERE UserID IS NULL OR Channel IS NULL OR RecordDate_SA IS NULL OR Duration IS NULL OR Name IS NULL OR Surname IS NULL OR Gender IS NULL
OR Email IS NULL OR Race IS NULL OR Province IS NULL OR Social_Media_Handle IS NULL;
--remove duplicates
CREATE OR REPLACE TABLE workspace.default.brighttv_joined AS
SELECT DISTINCT * FROM workspace.default.brighttv_joined;

SELECT * FROM workspace.default.brighttv_joined;

--Top Channel
SELECT Channel, COUNT(*) AS Views, ROUND(SUM(Duration_seconds)/3600, 2) AS Total_Hours
FROM workspace.default.brighttv_joined
GROUP BY Channel 
ORDER BY Views DESC
LIMIT 5; 

--Top province
SELECT province, COUNT(*) AS Views, 
ROUND(SUM(Duration_seconds)/3600,2) AS Total_Hours
FROM workspace.default.brighttv_joined
GROUP BY province
ORDER BY VIEWS DESC
LIMIT 5;  

--Peak time 
SELECT HOUR(RecordDate_SA) AS Hour_of_Day,
COUNT(*) AS Views,
ROUND(SUM(Duration_seconds)/3600,2) AS Total_Hours
FROM workspace.default.brighttv_joined
GROUP BY HOUR(RecordDate_SA)
ORDER BY Views DESC
LIMIT 5;

--who watches most  

SELECT Gender, COUNT(*) AS Views, 
ROUND(SUM(Duration_seconds)/3600, 2) AS Total_Hour
FROM workspace.default.brighttv_joined
GROUP BY Gender
ORDER BY Views DESC;

--Age 
SELECT 
CASE
WHEN Age < 25 THEN 'under 25'
WHEN Age  < 35 THEN '25-34'
WHEN Age < 45 THEN '35-44'
ELSE '45+'
END AS Age_Group,
COUNT(*) AS Views,
ROUND(SUM(Duration_seconds)/3600, 2) AS Total_Hours
FROM workspace.default.brighttv_joined
GROUP BY 1 
ORDER BY Views DESC;

--Combine tables 
SELECT UserID,RecordDate_SA, Channel,
 ROUND(SUM(Duration_seconds)/3600, 2) AS Total_Hours,Name, Email,Gender,Race, Age,Province, Social_Media_Handle, 
  HOUR(RecordDate_SA) AS Hour_of_Day,YEAR(RecordDate_SA) AS year,MONTHNAME(RecordDate_SA) AS month_name,DAYNAME(RecordDate_SA) AS day_name,
CASE
WHEN Age < 25 THEN 'under 25'
WHEN Age  < 35 THEN '25-34'
WHEN Age < 45 THEN '35-44'
ELSE '45+'
END AS Age_Group, 
CASE
WHEN HOUR(RecordDate_SA) BETWEEN 6 AND 11 THEN 'Morning'
WHEN HOUR(RecordDate_SA) BETWEEN 12 AND 17 THEN 'Afternoon'
WHEN HOUR(RecordDate_SA) BETWEEN 18 AND 22 THEN'Evening'
ELSE 'Night'
END AS Time_Bucket,
COUNT(*) AS Views
FROM workspace.default.brighttv_joined
GROUP BY ALL;
