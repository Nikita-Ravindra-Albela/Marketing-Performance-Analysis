

USE marketing_campaign_data;
Go

SELECT
    Click_Band,
    COUNT(Conversions) AS known_rows,
    AVG(Conversions)   AS avg_conversions
FROM (
    SELECT Conversions,
           NTILE(4) OVER (ORDER BY Clicks) AS Click_Band
    FROM dbo.vw_marketing_campaign_cleaned
) AS x
GROUP BY Click_Band
ORDER BY Click_Band;



SELECT TOP (20)
    Campaign_ID,
    Clicks,
    Conversions,
    NTILE(4) OVER (ORDER BY Clicks) AS Click_Band
FROM dbo.vw_marketing_campaign_cleaned
ORDER BY Clicks;
