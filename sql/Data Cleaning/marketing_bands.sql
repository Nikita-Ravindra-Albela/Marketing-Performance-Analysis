USE marketing_campaign_data;
GO

USE marketing_campaign_data;
GO

CREATE OR ALTER VIEW dbo.vw_marketing_campaign_bands
AS
WITH Ranked AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY Campaign_ID ORDER BY Campaign_Tag
           ) AS rn
    FROM dbo.vw_marketing_campaign_cleaned
),
d AS (
    SELECT Campaign_ID, Campaign_Name, Campaign_Type, Start_Date, End_Date,
           Channel, Spend, Conversions, Active, Campaign_Tag,
           TRY_CONVERT(DECIMAL(18,4), Impressions) AS Impressions,
           TRY_CONVERT(DECIMAL(18,4), Clicks)      AS Clicks
    FROM Ranked
    WHERE rn = 1
)
SELECT
    d.*,
    d.Clicks / NULLIF(d.Impressions, 0) AS CTR,

    CASE WHEN d.Clicks IS NULL THEN 'Unknown'
         ELSE CONCAT('C', NTILE(4) OVER (
                  PARTITION BY CASE WHEN d.Clicks IS NULL THEN 0 ELSE 1 END
                  ORDER BY d.Clicks, d.Campaign_ID))
    END AS Click_Band,

    CASE WHEN d.Spend IS NULL THEN 'Unknown'
         WHEN d.Spend < 0 THEN 'Adjustment'
         ELSE CONCAT('S', NTILE(4) OVER (
                  PARTITION BY CASE WHEN d.Spend >= 0 THEN 1 ELSE 0 END
                  ORDER BY d.Spend, d.Campaign_ID))
    END AS Spend_Band,

    CASE WHEN d.Clicks / NULLIF(d.Impressions, 0) IS NULL THEN 'Unknown'
         ELSE CHOOSE(NTILE(3) OVER (
                  PARTITION BY CASE WHEN d.Clicks / NULLIF(d.Impressions, 0) IS NULL
                                    THEN 0 ELSE 1 END
                  ORDER BY d.Clicks / NULLIF(d.Impressions, 0), d.Campaign_ID),
              'Low', 'Medium', 'High')
    END AS CTR_Band,

    CASE WHEN d.Start_Date IS NULL OR d.End_Date IS NULL THEN 'Unknown'
         WHEN d.End_Date < d.Start_Date THEN 'Date error'
         WHEN DATEDIFF(DAY, d.Start_Date, d.End_Date) <= 7 THEN '0-7 days'
         WHEN DATEDIFF(DAY, d.Start_Date, d.End_Date) <= 14 THEN '8-14 days'
         ELSE '15+ days'
    END AS Duration_Band
FROM d;
GO

SELECT COUNT(*) AS total_rows
FROM dbo.vw_marketing_campaign_bands;

SELECT TOP 10
        *
FROM dbo.vw_marketing_campaign_bands
WHERE Spend < 0;

SELECT *
FROM dbo.vw_marketing_campaign_bands;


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