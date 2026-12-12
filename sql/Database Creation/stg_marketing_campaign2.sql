USE [marketing_campaign_data]
GO

/****** Object:  Table [dbo].[stg_marketing_campaign]    Script Date: 11/25/2026 6:04:40 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[stg_marketing_campaign2](
	[Campaign_ID] [nvarchar](50) NOT NULL,
	[Campaign_Name] [nvarchar](max) NOT NULL,
	[Start_Date] [varchar](50) NOT NULL,
	[End_Date] [varchar](50) NOT NULL,
	[Channel] [nvarchar](50) NOT NULL,
	[Impressions] [int] NOT NULL,
	[Clicks] [int] NOT NULL,
	[Spend] [varchar](max) NOT NULL,
	[Conversions] [decimal](18, 10) NULL,
	[Active] [varchar](50) NOT NULL,
	[Clicks2] [decimal](18, 10) NULL,
	[Campaign_Tag] [nvarchar](50) NOT NULL,
	[Row_Num] [INT] 
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO


SELECT * FROM dbo.stg_marketing_campaign2;

INSERT INTO dbo.stg_marketing_campaign2
SELECT
      *,
	  ROW_NUMBER() OVER (PARTITION BY Campaign_ID,Campaign_Name,'Start_Date',End_Date,Channel,Impressions,Clicks,Spend,Conversions,Active,Clicks2,Campaign_Tag
      ORDER BY Campaign_ID) AS row_num
FROM dbo.stg_marketing_campaign;

SELECT COUNT(*) AS records
FROM dbo.stg_marketing_campaign2
WHERE row_num = 1;

SELECT COUNT(*) AS records
FROM dbo.stg_marketing_campaign2
WHERE row_num >= 2;

DELETE
FROM dbo.stg_marketing_campaign2
WHERE row_num > 1;

SELECT
      *
FROM dbo.stg_marketing_campaign2;