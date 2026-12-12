-- Inspecting the data profiling further --
USE marketing_campaign_data;
GO
-- Checking if the spend column has any currency relation with date columns --
SELECT
      Campaign_ID,
      Campaign_Name,
      Start_Date,
      Spend,
      TRY_CONVERT(DATE, Start_Date, 23) AS iso_date,
      TRY_CONVERT(DATE, Start_Date, 103) AS british_date
FROM dbo.raw_data;

-- Checking if channel has any missing pattern with other columns --
SELECT
      Channel,
      Conversions
FROM dbo.raw_data
WHERE Channel = 'N/A';

SELECT
      Campaign_Name,
      Channel,
      Spend,
      Active
FROM dbo.raw_data
WHERE Channel = 'N/A';

SELECT
      Active,
      COUNT(Channel) AS total_null_channels
FROM dbo.raw_data
GROUP BY Active,
         Channel
HAVING Channel = 'N/A';

-- Checking if missing conversion are aggregrated among one group --
SELECT
      Channel,
      SUM(CASE WHEN Conversions IS NULL THEN 1 ELSE 0 END) AS total_null_conversions
FROM dbo.raw_data
GROUP BY Channel;

SELECT
      Campaign_Tag,
      SUM(CASE WHEN Conversions IS NULL THEN 1 ELSE 0 END) AS total_null_conversions
FROM dbo.raw_data
GROUP BY Campaign_Tag;


SELECT
      Campaign_ID,
      Campaign_Name,
      Channel,
      Spend,
      Active,
      SUM(CASE WHEN Conversions IS NULL THEN 1 ELSE 0 END) AS total_null_conversions
FROM dbo.raw_data
GROUP BY Campaign_ID,
         Campaign_Name,
         Channel,
         Spend,
         Active
HAVING SUM(CASE WHEN Conversions IS NULL THEN 1 ELSE 0 END) >= 1;

SELECT
      COUNT(Conversions) AS total_non_null_conversions,
      COUNT(Clicks) AS total_non_null_Clicks
FROM dbo.raw_data
WHERE Conversions IS NOT NULL;

SELECT
      COUNT(Conversions) AS total_non_null_conversions,
      COUNT(Clicks2) AS total_non_null_clicks
FROM dbo.raw_data
WHERE Conversions IS NOT NULL
AND Clicks2 IS NOT NULL;


SELECT
      Campaign_ID,
      Campaign_Name,
      Spend,
      Conversions,
      Impressions,
      Active,
      Clicks2
FROM dbo.raw_data
WHERE Clicks2 IS NULL;

-- Checking the values in clicks2 column --
SELECT
     Campaign_ID,
     Campaign_Name,
     Clicks2
FROM dbo.raw_data
WHERE Clicks2 IS NOT NULL;

-- Checking Impressions with business rule if Impressions > Clicks, Clicks2 violates that rule --
SELECT
      COUNT(*) AS total_records
FROM dbo.raw_data
WHERE Impressions > Clicks;

SELECT
      COUNT(*) AS total_records
FROM dbo.raw_data
WHERE Impressions > Clicks2;

-- Checking if the nulls and N/A values are concentrated in a particular segments --

SELECT
     Campaign_Tag,
     SUM(CASE WHEN Channel = 'N/A' THEN 1 ELSE 0 END) AS total_unknown_channels
FROM dbo.raw_data
GROUP BY Campaign_Tag;

WITH missing_count AS(
     SELECT
     Campaign_Tag,
     COUNT(*) AS total_records,
     SUM(CASE WHEN Channel = 'N/A' THEN 1 ELSE 0 END) AS total_unknown_channels
FROM dbo.raw_data
GROUP BY Campaign_Tag
)
SELECT
      Campaign_Tag,
      total_records,
      total_unknown_channels,
      CAST(
           ROUND(
      (total_unknown_channels*100.0)/NULLIF(total_records,0)
            ,2) AS DECIMAL(10,2)
            ) AS unknown_channel_pct
FROM missing_count
ORDER BY unknown_channel_pct DESC;

SELECT
      Campaign_ID,
      Campaign_Name,
      SUM(CASE WHEN Channel = 'N/A' THEN 1 ELSE 0 END) AS total_unknow_channels
FROM dbo.raw_data
GROUP BY Campaign_ID,
         Campaign_Name
HAVING SUM(CASE WHEN Channel = 'N/A' THEN 1 ELSE 0 END) >= 1;


SELECT
      Active,
      SUM(CASE WHEN Channel = 'N/A' THEN 1 ELSE 0 END) AS total_unknown_channels
FROM dbo.raw_data
GROUP BY Active
HAVING SUM(CASE WHEN Channel = 'N/A' THEN 1 ELSE 0 END) >=1;


WITH missing_conversion_count AS (
   SELECT
      Conversions,
      COUNT(*) AS total_records,
      SUM(CASE WHEN Channel = 'N/A' THEN 1 ELSE 0 END) AS unknown_channel_count
   FROM dbo.raw_data
   GROUP BY Conversions
   HAVING SUM(CASE WHEN Channel = 'N/A' THEN 1 ELSE 0 END) >=1
)
SELECT
      total_records,
      unknown_channel_count,
      CAST(
            (unknown_channel_count*100.0)/NULLIF(total_records, 0)
            AS Decimal(18,2)
             ) AS unknown_channel_pct
FROM missing_conversion_count;

      

