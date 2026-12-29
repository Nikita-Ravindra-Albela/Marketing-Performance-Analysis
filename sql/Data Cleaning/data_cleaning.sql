USE marketing_campaign_data;
GO

/* Cleaned view built from the raw table dbo.stg_marketing_campaign.
   The raw data is not changed. */
CREATE OR ALTER VIEW dbo.vw_marketing_campaign_cleaned
AS
SELECT
    s.Campaign_ID,
    s.Campaign_Name,

    -- Middle part of the name, e.g. Q4_Summer_CMP-00001 -> Summer
    PARSENAME(REPLACE(s.Campaign_Name, '_', '.'), 2) AS Campaign_Type,

    -- ISO (yyyy-mm-dd, with or without time) and British (dd/mm/yyyy)
    CASE
        WHEN d.start_txt LIKE '[0-9][0-9][0-9][0-9]-%'
            THEN TRY_CONVERT(DATE, LEFT(d.start_txt, 10), 23)
        WHEN d.start_txt LIKE '[0-9][0-9]/%'
            THEN TRY_CONVERT(DATE, d.start_txt, 103)
    END AS Start_Date,

    TRY_CONVERT(DATE, s.End_Date, 23) AS End_Date,

    s.Channel,
    s.Impressions,
    s.Clicks,               -- Clicks2 is left out

    -- Removes "$" only; negative values stay negative
    COALESCE(
        TRY_CONVERT(DECIMAL(18,2), s.Spend),
        TRY_CONVERT(DECIMAL(18,2),
            REPLACE(CONVERT(VARCHAR(50), s.Spend), '$', ''))
    ) AS Spend,

    TRY_CONVERT(DECIMAL(10,1), s.Conversions) AS Conversions,

    CASE
        WHEN a.active_txt IN ('1', 'Y', 'YES', 'T', 'TRUE')  THEN 'TRUE'
        WHEN a.active_txt IN ('0', 'N', 'NO', 'F', 'FALSE') THEN 'FALSE'
    END AS Active,

    s.Campaign_Tag
FROM dbo.stg_marketing_campaign AS s
CROSS APPLY (
    SELECT CONVERT(VARCHAR(30), s.Start_Date, 121) AS start_txt
) AS d
CROSS APPLY (
    SELECT UPPER(LTRIM(RTRIM(CONVERT(VARCHAR(10), s.Active)))) AS active_txt
) AS a;
GO

-- Checks --
SELECT TOP (100) *
FROM dbo.vw_marketing_campaign_cleaned;

SELECT
    COUNT(*)                                             AS total_rows,
    SUM(CASE WHEN Start_Date IS NULL THEN 1 ELSE 0 END)  AS missing_start_date,
    SUM(Spend)                                           AS total_spend,
    SUM(CASE WHEN Spend < 0 THEN 1 ELSE 0 END)           AS negative_spend_rows,
    SUM(CASE WHEN Conversions IS NULL THEN 1 ELSE 0 END) AS null_conversions,
    SUM(CASE WHEN Channel IS NULL THEN 1 ELSE 0 END) AS null_channels
FROM dbo.vw_marketing_campaign_cleaned;

SELECT Active, COUNT(*) AS row_count
FROM dbo.vw_marketing_campaign_cleaned
GROUP BY Active;
GO

-- Checking Campaign Duplicates --


SELECT
      Campaign_ID,
      Campaign_Name,
      Campaign_Type,
      [Start_Date],
      End_Date,
      Channel,
      Impressions,
      Clicks,
      Spend,
      Conversions,
      Active,
      Campaign_Tag
FROM dbo.vw_marketing_campaign_cleaned
GROUP BY 
      Campaign_ID,
      Campaign_Name,
      Campaign_Type,
      [Start_Date],
      End_Date,
      Channel,
      Impressions,
      Clicks,
      Spend,
      Conversions,
      Active,
      Campaign_Tag
HAVING COUNT(*) > 1
ORDER BY Campaign_ID;




WITH Checked AS (
     SELECT *,
           COUNT(*) OVER (
                   PARTITION BY Campaign_ID, Campaign_Name, [Start_Date], End_Date
                   )
                   AS duplicate_count
    FROM dbo.vw_marketing_campaign_clean
)
SELECT
      *
FROM Checked
WHERE duplicate_count > 1
ORDER BY Campaign_ID, Campaign_Name, [Start_Date], End_Date;

-- Removing duplicates --

BEGIN TRANSACTION

SELECT DISTINCT *
INTO 
FROM dbo.vw_marketing_campaign_cleaned

-- Correcting the campaign Tag for CMP-01377 --
UPDATE dbo.vw_marketing_campaign_cleaned
SET Campaign_Tag = 'EM'
WHERE Campaign_ID = 'CMP-01377';


-- Removing duplicate exact Campaign duplicates --
BEGIN TRANSACTION;

WITH Checked AS (
    SELECT ROW_NUMBER() OVER (
               PARTITION BY Campaign_ID, Campaign_Name, Start_Date, End_Date
               ORDER BY Campaign_ID
           ) AS copy_number
    FROM dbo.stg_marketing_campaign
)
DELETE FROM Checked
WHERE copy_number > 1;

IF @@ROWCOUNT = 20
    COMMIT TRANSACTION;
ELSE
    ROLLBACK TRANSACTION;

SELECT COUNT(*) AS rows_left
FROM dbo.stg_marketing_campaign;
