-- Creating the staging table --

USE marketing_campaign_data;
GO

IF OBJECT_ID('dbo.stg_marketing_campaign', 'U') IS NULL
BEGIN
     
     SELECT
           Campaign_ID,
           Campaign_Name,
           Start_Date,
           End_Date,
           Channel,
           Impressions,
           Clicks,
           Spend,
           Conversions,
           Active,
           Clicks2,
           Campaign_Tag
   INTO dbo.stg_marketing_campaign
   FROM dbo.raw_data;

   PRINT 'Staging table created successfully!';

END
ELSE
BEGIN
    PRINT 'Staging Table already exist.No changes made.'
END;
