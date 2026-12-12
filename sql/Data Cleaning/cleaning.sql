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
SELECT Spend
FROM dbo.stg_marketing_campaign2
WHERE Spend IS NOT NULL
  AND TRY_CONVERT(DECIMAL(18,2), Spend) IS NULL;
GO

ALTER TABLE dbo.stg_marketing_campaign2
ALTER COLUMN Spend DECIMAL(18,2) NULL;
GO

SELECT COUNT(*)   AS negative_rows,
       SUM(Spend) AS negative_total
FROM dbo.stg_marketing_campaign2
WHERE Spend < 0;


SELECT SUM(Spend) AS total_spend_before
FROM dbo.stg_marketing_campaign2;
GO

-- Audit Flag --
IF COL_LENGTH('dbo.stg_marketing_campaign2', 'spend_sign_corrected') IS NULL
    ALTER TABLE dbo.stg_marketing_campaign2
    ADD spend_sign_corrected BIT NOT NULL
        CONSTRAINT DF_stg_mc2_spend_sign_corrected DEFAULT 0;
GO

BEGIN TRANSACTION;

UPDATE dbo.stg_marketing_campaign2
SET spend_sign_corrected = 1,
    Spend = ABS(Spend)
WHERE Spend < 0;

DECLARE @rows INT = @@ROWCOUNT;

IF @rows <> 19
BEGIN
    ROLLBACK TRANSACTION;
    PRINT 'Rolled back: expected 19 rows, updated ' + CAST(@rows AS VARCHAR(10));
END
ELSE
BEGIN
    COMMIT TRANSACTION;
    PRINT 'Committed: 19 rows corrected';
END
GO

SELECT COUNT(*) AS still_negative
FROM dbo.stg_marketing_campaign2
WHERE Spend < 0; 

SELECT COUNT(*) AS flagged_rows
FROM dbo.stg_marketing_campaign2
WHERE spend_sign_corrected = 1;

SELECT SUM(Spend) AS total_spend_after
FROM dbo.stg_marketing_campaign2; 

-- Checking if mixed dates exists in Start Date column --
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


