USE marketing_campaign_data;
GO

SELECT
    COLUMN_NAME,
    DATA_TYPE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'stg_marketing_campaign2'
AND COLUMN_NAME = 'Start_Date';

SELECT *
FROM dbo.stg_marketing_campaign2;

-- Fixing the mixed date types in start date --

SELECT
      [Start_Date],
      COUNT(CASE
               WHEN TRY_CONVERT(DATE, [Start_Date], 23) IS NOT NULL
               THEN 1 
      END) AS iso_date,

      COUNT(CASE
               WHEN TRY_CONVERT(DATE, [Start_Date], 103) IS NOT NULL
               THEN 1
      END) AS british_dates
FROM dbo.stg_marketing_campaign2
GROUP BY [Start_Date];

SELECT
      [Start_Date],
      CASE
          WHEN TRY_CONVERT(DATE, [Start_Date], 23) IS NOT NULL
               THEN TRY_CONVERT(DATE, [Start_Date], 23)
          WHEN TRY_CONVERT(DATE, [Start_Date], 103) IS NOT NULL
               THEN TRY_CONVERT(DATE, [Start_Date], 103)
         ELSE NULL
      END AS Standardized_date
FROM dbo.stg_marketing_campaign2;

UPDATE dbo.stg_marketing_campaign2
SET [Start_Date] =
    CASE
        WHEN TRY_CONVERT(DATE, [Start_Date], 23) IS NOT NULL
             THEN CONVERT(VARCHAR(10),
                   TRY_CONVERT(DATE, [Start_Date], 23), 23)

        WHEN TRY_CONVERT(DATE, [Start_Date], 103) IS NOT NULL
             THEN CONVERT(VARCHAR(10),
                   TRY_CONVERT(DATE, [Start_Date], 103), 23)
    END
WHERE TRY_CONVERT(DATE, [Start_Date],23) IS NOT NULL
      OR TRY_CONVERT(DATE, [Start_Date], 103) IS NOT NULL;

SELECT [Start_Date]
FROM dbo.stg_marketing_campaign2;

-- Extracting the Campaign_Type from Campaign_Name --
UPDATE dbo.stg_marketing_campaign2
SET Campaign_Type =
     PARSENAME(REPLACE(Campaign_Name, '_', '.'),2);

SELECT
      Campaign_Type,
      COUNT(*) AS total_Campaigns
FROM dbo.stg_marketing_campaign2
GROUP BY Campaign_Type
ORDER BY total_Campaigns DESC;

-- Checking if there any any mixed data types in End date column --

SELECT
      [End_Date],
      COUNT(CASE
                WHEN TRY_CONVERT(DATE, [End_Date], 23) IS NOT NULL
                THEN 1
            END) AS iso_date,
     COUNT(CASE
               WHEN TRY_CONVERT(DATE, [End_Date], 103) IS NOT NULL
               THEN 1
            END) AS british_date
FROM dbo.stg_marketing_campaign2
GROUP BY [End_Date];

SELECT
     [End_Date],
     CASE
         WHEN TRY_CONVERT(DATE, [End_Date], 23) IS NOT NULL
         THEN TRY_CONVERT(DATE, [End_Date], 23)
         WHEN TRY_CONVERT(DATE, [End_Date], 103) IS NOT NULL
         THEN TRY_CONVERT(DATE, [End_Date], 103)
         ELSE NULL
     END AS Standardized_date
FROM dbo.stg_marketing_campaign2;

-- As per the Business rule violation dropping the clicks2 column --
ALTER TABLE dbo.stg_marketing_campaign2
DROP COLUMN Clicks2;

SELECT *
FROM dbo.stg_marketing_campaign2;

-- Fixing the spend column with mixed values --
SELECT *
FROM dbo.stg_marketing_campaign2;


SELECT
      Spend AS original_spend,
      REPLACE(LTRIM(RTRIM(Spend)), '$', '') AS clean_spend,
      TRY_CONVERT(
          DECIMAL(18,2),
          REPLACE(LTRIM(RTRIM(Spend)), '$', '')
        ) AS numeric_spend
FROM dbo.stg_marketing_campaign2;

UPDATE dbo.stg_marketing_campaign2
SET Spend = REPLACE(LTRIM(RTRIM(Spend)), '$', '');

SELECT *
FROM dbo.stg_marketing_campaign2;

SELECT
      [Start_Date],
      COUNT(CASE
                 WHEN Conversions IS NULL THEN 1 ELSE 0
           END) AS null_count
FROM dbo.stg_marketing_campaign2
GROUP BY [Start_Date];

SELECT
      Channel,
      COUNT(CASE
                 WHEN Conversions IS NULL THEN 1 ELSE 0
            END) AS null_conversions_count
FROM dbo.stg_marketing_campaign2
GROUP BY Channel;

SELECT
      Campaign_Type,
      COUNT(CASE
                WHEN Conversions IS NULL THEN 1 ELSE 0
            END) AS null_conversions_count
FROM dbo.stg_marketing_campaign2
GROUP BY Campaign_Type;

SELECT
      COUNT(CASE
                 WHEN 

