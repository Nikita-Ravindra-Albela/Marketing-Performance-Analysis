-- Standardizing columns --

USE marketing_campaign_data;
Go

UPDATE dbo.stg_marketing_campaign2 
 SET  Campaign_ID = TRIM(Campaign_ID),
      Campaign_Name =TRIM(Campaign_Name),
      [Start_Date] = TRIM([Start_Date]),
      End_Date = TRIM(End_Date),
      Channel = TRIM(Channel),
      Spend = TRIM(Spend),
      Active = TRIM(Active),
      Campaign_Tag = TRIM(Campaign_Tag);

SELECT * FROM dbo.stg_marketing_campaign2;

-- Channel Column --
SELECT DISTINCT(Channel)
FROM dbo.stg_marketing_campaign2;

UPDATE dbo.stg_marketing_campaign2
SET Channel = 'Unknown'
WHERE Channel = 'N/A';

SELECT
    Channel,
    COUNT(*) AS total_records
FROM dbo.stg_marketing_campaign2
GROUP BY Channel
ORDER BY Channel;

UPDATE dbo.stg_marketing_Campaign2
SET Channel =
     CASE
         WHEN Channel = 'Facebok' THEN 'Facebook'
         WHEN Channel = 'Insta_gram' THEN 'Instagram'
         WHEN Channel = 'Gogle' THEN 'Google Ads'
         WHEN Channel = 'E-mail' THEN 'Email'
         WHEN Channel = 'Tik_Tok' THEN 'TikTok'
         ELSE Channel
      END
WHERE Channel IN ('E-mail', 'Facebok', 'Gogle', 'Insta_gram', 'Tik_Tok');

SELECT * FROM dbo.stg_marketing_campaign2;

-- Active Column --

SELECT DISTINCT Active
FROM dbo.stg_marketing_campaign2;

UPDATE dbo.stg_marketing_campaign2
SET Active =
       CASE
          WHEN Active = 'Y' THEN 'Yes'
          WHEN Active = '1' THEN 'Yes'
          WHEN Active = 'True' THEN 'Yes'
          WHEN Active = 'False' THEN 'No'
          WHEN Active = '0' THEN 'No'
          ELSE Active
       END
WHERE Active IN ('Y','1','True', 'False','0');

-- Campaign_Tag --

SELECT DISTINCT(Campaign_Tag)
FROM dbo.stg_marketing_campaign2;

UPDATE dbo.stg_marketing_campaign2
SET Campaign_Tag =
     CASE 
         WHEN Campaign_Tag = 'E-' THEN 'EM'
         WHEN Campaign_Tag = 'INVALID' THEN 'Uknown'
         WHEN Campaign_Tag = 'XX' THEN 'Uknown'
         ELSE Campaign_Tag
         END;

SELECT *
FROM dbo.stg_marketing_campaign2;

-- Adding Campaign Type column to identify Campaigns --
ALTER TABLE dbo.stg_marketing_campaign2
ADD Campaign_Type VARCHAR(100);

