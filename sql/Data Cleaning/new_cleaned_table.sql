USE marketing_campaign_data;
GO

CREATE OR ALTER VIEW dbo.vw_marketing_campaign_cleaned
AS
SELECT
    s.Campaign_ID,
    s.Campaign_Name,
    PARSENAME(REPLACE(s.Campaign_Name, '_', '.'), 2) AS Campaign_Type,
    CASE
        WHEN d.start_txt LIKE '[0-9][0-9][0-9][0-9]-%'
            THEN TRY_CONVERT(DATE, LEFT(d.start_txt, 10), 23)
        WHEN d.start_txt LIKE '[0-9][0-9]/%'
            THEN TRY_CONVERT(DATE, d.start_txt, 103)
    END AS Start_Date,
    TRY_CONVERT(DATE, s.End_Date, 23) AS End_Date,
    s.Channel,
    s.Impressions,
    s.Clicks,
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
FROM dbo.stg_marketing_campaign AS s   -- the raw table
CROSS APPLY (
    SELECT CONVERT(VARCHAR(30), s.Start_Date, 121) AS start_txt
) AS d
CROSS APPLY (
    SELECT UPPER(LTRIM(RTRIM(CONVERT(VARCHAR(10), s.Active)))) AS active_txt
) AS a;
GO

SELECT TOP 10 *
FROM dbo.vw_marketing_campaign_cleaned;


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


-- Checking mixed values in each columns --
SELECT
     DISTINCT(Channel) AS unique_channels
FROM dbo.vw_marketing_campaign_bands;

-- Updating the channel column --
USE marketing_campaign_data;
GO

UPDATE dbo.stg_marketing_campaign
SET Channel = CASE LTRIM(RTRIM(Channel))
        WHEN 'Facebok'    THEN 'Facebook'
        WHEN 'Insta_gram' THEN 'Instagram'
        WHEN 'Tik_Tok'    THEN 'TikTok'
        WHEN 'E-mail'     THEN 'Email'
        WHEN 'Gogle'      THEN 'Google Ads'
        WHEN 'N/A'        THEN 'Unknown'
    END
WHERE LTRIM(RTRIM(Channel)) IN
      ('Facebok', 'Insta_gram', 'Tik_Tok', 'E-mail', 'Gogle', 'N/A');
GO

SELECT Channel, COUNT(*) AS campaigns
FROM dbo.vw_marketing_campaign_bands
GROUP BY Channel
ORDER BY Channel;