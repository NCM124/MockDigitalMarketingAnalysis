-- Mock Digital Marketing Cost Efficiency Analysis
-- Synthetic digital marketing performance dataset from Kaggle (8,000 customers) 


-- Query 1: Overall Campaign KPIs
-- Result: 8,000 Customers, 87.65% conversion rate, $5,705.58 cost per conversion, $5,000.94 average ad spend

SELECT	
	COUNT(*) AS [Customers], 
	SUM(Conversion) AS [Conversions], 
	ROUND(SUM(Conversion) * 100.0 / COUNT(*), 2) || '%' AS [ActualConversionRate], 
	ROUND(SUM(AdSpend), 2) AS [TotalAdSpend], 
	ROUND(SUM(AdSpend) / SUM(Conversion), 2) AS [CostPerConversion], 
	ROUND(AVG(AdSpend), 2) AS [AvgAdSpend]
FROM campaigns;

-- Query 2: Verify inconsistency in the dataset's ConversionRate column and the actual conversion rate
-- Result: The ConversionRate column averages roughly 10.44% vs an actual 87.65%; refer to the rates from the Conversion column for all project calculations

SELECT
	ROUND(AVG(ConversionRate) * 100, 2) || '%' AS [DatasetConversionRate], 
	ROUND(SUM(Conversion) * 100.0 / COUNT(*), 2) || '%' AS [ActualConversionRate]
FROM campaigns;

-- Query 3: Campaign type by cost efficiency
-- Result: Conversion campaigns, lowest cost per conversion ($5,312.06) and highest conversion rate (93.36%)

SELECT
	CampaignType, 
	COUNT(*) AS [Customers], 
	SUM(Conversion) AS [Conversions], 
	ROUND(SUM(AdSpend), 2) AS [TotalAdSpend], 
	ROUND(SUM(Conversion) * 100.0 / COUNT(*), 2) || '%' AS [ActualConversionRate], 
	ROUND(SUM(AdSpend) / SUM(Conversion), 2) AS [CostPerConversion], 
	RANK() OVER (ORDER BY SUM(AdSpend) / SUM(Conversion) ASC) AS [Rank]
FROM campaigns
GROUP BY CampaignType
ORDER BY [Rank];

-- Query 4: Campaign channel by cost efficiency
-- Result: PPC ($5,612.07) to Email ($5,809.28); channel differences are small

SELECT 
	CampaignChannel, 
	COUNT(*) AS [Customers], 
	SUM(Conversion) AS [Conversions],
	ROUND(SUM(AdSpend), 2) AS [TotalAdSpend], 
	ROUND(SUM(Conversion) * 100.0 / COUNT(*), 2) || '%' AS [ActualConversionRate], 
	ROUND(SUM(AdSpend) / SUM(Conversion), 2) AS [CostPerConversion], 
	RANK() OVER (ORDER BY SUM(AdSpend) / SUM(Conversion) ASC) AS [Rank]
FROM campaigns
GROUP BY CampaignChannel
ORDER BY [Rank];

-- Query 5: Campaign type and channel combination by cost efficiency
-- Result: Conversion & PPC is #1 overall ($5,137.65 per conversion); Conversion campaigns rank first in every channel 

WITH CostEfficiency AS
(SELECT
	CampaignChannel,
	CampaignType,
	COUNT(*) AS [Customers], 
	SUM(Conversion) AS [Conversions],
	ROUND(SUM(AdSpend), 2) AS [TotalAdSpend], 
	ROUND(SUM(AdSpend) * 1.0 / SUM(Conversion), 2) AS [CostPerConversion],
	SUM(Conversion) * 1.0 / COUNT(*) AS [ConversionRate]
FROM campaigns
GROUP BY 
	CampaignChannel, CampaignType) 
	
SELECT
	RANK() OVER (ORDER BY CostPerConversion ASC) AS [OverallRank],
	RANK() OVER (PARTITION BY CampaignType ORDER BY CostPerConversion ASC) AS [RankWithinType],
	CampaignChannel, CampaignType, Customers, 
    Conversions, TotalAdSpend, CostPerConversion, 
	ROUND(ConversionRate * 100, 2) || '%' AS [ActualConversionRate] 
FROM CostEfficiency
ORDER BY OverallRank; 
	
-- Query 6: Ad spend quartiles by conversion rate and cost efficiency
-- Result: Conversion rate jumps from 83.25% (Q2) to 92.15% (Q3), then only 92.40% in Q4 while cost per conversion rises about $2,660
	
WITH SpendCategory AS 
	(SELECT
		AdSpend, 
		Conversion, 
		NTILE(4) OVER (ORDER BY AdSpend ASC) AS SpendQuartile
	 FROM campaigns)
	 
SELECT SpendQuartile, COUNT(*) AS [Customers], 
ROUND(MIN(AdSpend), 2) AS [MinAdSpend], 
ROUND(MAX(AdSpend), 2) AS [MaxAdSpend],
ROUND(AVG(AdSpend), 2) AS [AvgAdSpend], 
SUM(Conversion) AS [Conversions],
ROUND(SUM(Conversion) * 100.0 / COUNT(*), 2) || '%' AS [ActualConversionRate], 
ROUND(SUM(AdSpend) / SUM(Conversion), 2) AS [CostPerConversion]
FROM SpendCategory
GROUP BY
	SpendQuartile
ORDER BY
	SpendQuartile;
	
-- Query 7: Purchase history by conversions and cost efficiency
-- Result: Customers with 3+ previous purchases convert at approximately 90% vs 81% for 0 to 2, at a lower cost per conversion

SELECT
	(CASE
		WHEN PreviousPurchases BETWEEN 0 AND 2 THEN 'Low (0-2)'
		WHEN PreviousPurchases BETWEEN 3 AND 5 THEN 'Medium (3-5)'
		WHEN PreviousPurchases BETWEEN 6 AND 7 THEN 'High (6-7)'
		ELSE 'Elite (8+)'
	END) AS [PurchaseSegment], 
	COUNT(*) AS [Customers],
	SUM(Conversion) AS [Conversions],
	ROUND(SUM(Conversion) * 100.0 / COUNT(*), 2) || '%' AS [ActualConversionRate],
	ROUND(SUM(AdSpend) / SUM(Conversion), 2) AS [CostPerConversion]
FROM campaigns
GROUP BY
	PurchaseSegment
ORDER BY 
	MIN(PreviousPurchases);
