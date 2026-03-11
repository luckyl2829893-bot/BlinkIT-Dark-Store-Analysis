CREATE DATABASE dark_store_data_project;
USE dark_store_data_project;
SELECT*FROM dark_store_data;
-- In each Outlet Type, who are the Top 3 Item Types contributing the most sales?
WITH RankedSales AS (
    SELECT 
        `Outlet Type`, 
        `Item Type`, 
        SUM(`Total Sales`) as Category_Revenue,
        DENSE_RANK() OVER(PARTITION BY `Outlet Type` ORDER BY SUM(`Total Sales`) DESC) as Sales_Rank
    FROM dark_store_data
    GROUP BY `Outlet Type`, `Item Type`
)
SELECT * FROM RankedSales WHERE Sales_Rank <= 3;

-- 2) : Find items that are "Underperforming" — Items with high visibility but below-average sales in their tier.
SELECT 
    `Item Identifier`, 
    `Item Type`, 
    `Item Visibility`, 
    `Total Sales`,
    (`Total Sales` / `Item Visibility`) AS Revenue_Per_Exposure_Unit
FROM dark_store_data
WHERE `Item Visibility` > (SELECT AVG(`Item Visibility`) FROM dark_store_data)
AND `Total Sales` < (SELECT AVG(`Total Sales`) FROM dark_store_data)
ORDER BY Revenue_Per_Exposure_Unit ASC
LIMIT 10;

-- 3) Calculate the percentage revenue contribution of each Item Fat Content group within each Outlet Location Type (Tier)
SELECT 
    `Outlet Location Type`, 
    `Item Fat Content`, 
    SUM(`Total Sales`) AS Total_Fat_Sales,
    ROUND(SUM(`Total Sales`) * 100.0 / SUM(SUM(`Total Sales`)) OVER(PARTITION BY `Outlet Location Type`), 2) AS Sales_Percentage_Share
FROM dark_store_data
GROUP BY `Outlet Location Type`, `Item Fat Content`;

-- 4) Find items that are selling 2 standard deviations above the average. These are your "Viral" products that need more inventory.
SELECT 
    `Item Identifier`, 
    `Item Type`, 
    `Total Sales`,
    (SELECT AVG(`Total Sales`) FROM dark_store_data) as Avg_Sales,
    (SELECT STDDEV(`Total Sales`) FROM dark_store_data) as Std_Dev
FROM dark_store_data
WHERE `Total Sales` > (
    (SELECT AVG(`Total Sales`) FROM dark_store_data) + (2 * (SELECT STDDEV(`Total Sales`) FROM dark_store_data))
)
ORDER BY `Total Sales` DESC;

-- 5) Compare the average sales of a specific store against the average sales of its entire Tier. This identifies high-performing managers/stores.
WITH TierAverages AS (
    SELECT `Outlet Location Type`, AVG(`Total Sales`) as Global_Tier_Avg
    FROM dark_store_data
    GROUP BY `Outlet Location Type`
),
StorePerformance AS (
    SELECT 
        `Outlet Identifier`, 
        `Outlet Location Type`, 
        `Outlet Type`, 
        AVG(`Total Sales`) as Store_Avg
    FROM dark_store_data
    GROUP BY `Outlet Identifier`, `Outlet Location Type`, `Outlet Type`
)
SELECT 
    S.*, 
    T.Global_Tier_Avg,
    (S.Store_Avg - T.Global_Tier_Avg) as Performance_Vs_Tier
FROM StorePerformance S
JOIN TierAverages T ON S.`Outlet Location Type` = T.`Outlet Location Type`
ORDER BY Performance_Vs_Tier DESC;

-- 6) Are our best-rated products actually getting enough visibility?
SELECT 
    CASE 
        WHEN Rating >= 4.5 THEN 'Excellent'
        WHEN Rating >= 3.5 THEN 'Satisfactory'
        ELSE 'Poor'
    END AS Quality_Buckets,
    AVG(`Item Visibility`) as Avg_Visibility,
    SUM(`Total Sales`) as Total_Revenue
FROM dark_store_data
GROUP BY Quality_Buckets
ORDER BY Avg_Visibility DESC;

-- view dashboard 
CREATE VIEW VW_Executive_Dashboard_Live AS
SELECT 
    `Item Identifier`, 
    `Item Type`, 
    `Item Fat Content`, 
    `Total Sales`, 
    `Rating`, 
    `Outlet Location Type`,
    `Outlet Type`,
    (`Total Sales` / `Item Visibility`) as Visibility_Index
FROM dark_store_data;

-- 7)  The "Data Integrity" Audit
SELECT 
    `Item Identifier`, 
    COUNT(DISTINCT `Item Weight`) as Weight_Conflicts,
    COUNT(DISTINCT `Item Fat Content`) as Fat_Conflicts
FROM dark_store_data
GROUP BY `Item Identifier`
HAVING Weight_Conflicts > 1 OR Fat_Conflicts > 1;

-- 8)  Identify which stores are responsible for the top 50% of the company's total revenue. (The "Pareto Principle").
WITH StoreRevenue AS (
    SELECT `Outlet Identifier`, SUM(`Total Sales`) as Store_Total
    FROM dark_store_data
    GROUP BY `Outlet Identifier`
),
CumulativeRevenue AS (
    SELECT 
        `Outlet Identifier`, 
        Store_Total,
        SUM(Store_Total) OVER (ORDER BY Store_Total DESC) as Running_Total,
        SUM(Store_Total) OVER () as Global_Total
    FROM StoreRevenue
)
SELECT 
    `Outlet Identifier`, 
    Store_Total, 
    (Running_Total / Global_Total) * 100.0 as Cumulative_Percentage
FROM CumulativeRevenue
WHERE (Running_Total / Global_Total) <= 0.50;

