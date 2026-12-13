
/* ============================================================================
   PROJECT: US Superstore Sales & Profitability Analysis
   DATABASE: SQL Server (SSMS) | TABLE: dbo.SuperstoreSales
   DESCRIPTION: Validation and exploratory queries supporting the 3-page 
                Power BI executive dashboard (Sales, Customer, Product).
   ============================================================================ */

-- 1. Executive KPI Audit (Validates Headline Cards Across All 3 Dashboard Pages)

SELECT 
    COUNT(*) AS TotalLineItems,
    COUNT(DISTINCT Customer_ID) AS TotalCustomers,
    COUNT(DISTINCT Order_ID) AS TotalOrders,
    COUNT(DISTINCT Product_ID) AS TotalProducts,
    SUM(Quantity) AS TotalQuantitySold,
    ROUND(SUM(Sales), 2) AS TotalSales,
    ROUND(SUM(Profit), 2) AS TotalProfit,
    ROUND((SUM(Profit) / NULLIF(SUM(Sales), 0)) * 100, 2) AS ProfitMargin,
    ROUND(AVG(Discount) * 100, 2) AS Average_Discount
FROM dbo.SuperstoreSales;


-- 2. Data Quality & Integrity Check

SELECT 
    COUNT(DISTINCT Row_ID) AS Unique_Row_IDs,
    SUM(CASE WHEN Order_Date IS NULL OR Ship_Date IS NULL THEN 1 ELSE 0 END) AS Missing_Dates,
    SUM(CASE WHEN Ship_Date < Order_Date THEN 1 ELSE 0 END) AS Invalid_Ship_Dates,
	SUM(CASE WHEN Order_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Orders,
	SUM(CASE WHEN Customer_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Customers,
	SUM(CASE WHEN Product_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Products,
	SUM(CASE WHEN Quantity IS NULL THEN 1 ELSE 0 END) AS Missing_Quantity,
    SUM(CASE WHEN Sales IS NULL OR Profit IS NULL THEN 1 ELSE 0 END) AS Missing_Financials
FROM dbo.SuperstoreSales;


-- 3. Sales & Profitability by Product Category, Region and Year (Page 1: Sales Overview)

SELECT 
    Category,
    COUNT(DISTINCT Order_ID) AS Total_Orders,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND((SUM(Profit) / NULLIF(SUM(Sales), 0)) * 100, 2) AS Profit_Margin
FROM dbo.SuperstoreSales
GROUP BY Category
ORDER BY Total_Profit DESC;


SELECT
    Region,
    COUNT(DISTINCT Order_ID) AS Total_Orders,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM dbo.SuperstoreSales
GROUP BY Region
ORDER BY Total_Sales DESC;


SELECT
    YEAR(Order_Date) AS Order_Year,
    COUNT(DISTINCT Order_ID) AS Total_Orders,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM dbo.SuperstoreSales
GROUP BY YEAR(Order_Date)
ORDER BY YEAR(Order_Date);


-- 4. Order Volume by Shipping Mode

SELECT
    Ship_Mode,
    COUNT(DISTINCT Order_ID) AS Total_Orders
FROM dbo.SuperstoreSales
GROUP BY Ship_Mode
ORDER BY Total_Orders DESC;


-- 5. New vs. Returning Customer Cohort Analysis by Year (Page 2: Customer Analysis)

WITH Customer_First_Order AS (
    SELECT 
        Customer_ID,
        MIN(YEAR(Order_Date)) AS First_Order_Year
    FROM dbo.SuperstoreSales
    GROUP BY Customer_ID
),
Yearly_Activity AS (
    SELECT DISTINCT
        YEAR(s.Order_Date) AS Order_Year,
        s.Customer_ID,
        CASE 
            WHEN YEAR(s.Order_Date) = c.First_Order_Year THEN 'New Customer'
            ELSE 'Returning Customer'
        END AS Customer_Type
    FROM dbo.SuperstoreSales s
    JOIN Customer_First_Order c ON s.Customer_ID = c.Customer_ID
)
SELECT 
    Order_Year,
    Customer_Type,
    COUNT(DISTINCT Customer_ID) AS Customer_Count
FROM Yearly_Activity
GROUP BY Order_Year, Customer_Type
ORDER BY Order_Year, Customer_Type;


-- 6. Profit Per Customer by Segment 

SELECT
    Segment,
    COUNT(DISTINCT Customer_ID) AS Total_Customers,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND(SUM(Profit) / COUNT(DISTINCT Customer_ID), 2) AS Profit_Per_Customer
FROM dbo.SuperstoreSales
GROUP BY Segment
ORDER BY Profit_Per_Customer DESC;


-- 7. Non-profitable Customer Share by Segment (Page 2: Loss-Making Customers)

WITH Customer_Profitability AS (
    SELECT 
        Segment,
        Customer_ID,
        SUM(Profit) AS Net_Profit
    FROM dbo.SuperstoreSales
    GROUP BY Segment, Customer_ID
)
SELECT 
    Segment,
    COUNT(Customer_ID) AS Total_Customers,
    SUM(CASE WHEN Net_Profit < 0 THEN 1 ELSE 0 END) AS Loss_Making_Customers,
    ROUND((SUM(CASE WHEN Net_Profit < 0 THEN 1 ELSE 0 END) * 1.0 / COUNT(Customer_ID)) * 100, 1) AS Loss_Making_Pct
FROM Customer_Profitability
GROUP BY Segment
ORDER BY Loss_Making_Pct DESC;



-- 8. Top 10 Customers by Total Profit

SELECT TOP 10 
    Customer_Name,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND((SUM(Profit) / NULLIF(SUM(Sales), 0)) * 100, 2) AS Profit_Margin
FROM dbo.SuperstoreSales
GROUP BY Customer_ID, Customer_Name
ORDER BY Total_Profit DESC;


-- 9. Top 10 Products by Sales & Profit (Page 3: Product Performance)

SELECT TOP 10 
    Product_Name,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    RANK() OVER(ORDER BY SUM(Sales) DESC) AS Product_Rank 
FROM dbo.SuperstoreSales
GROUP BY Product_Name
ORDER BY Total_Sales DESC;


-- 10. Top 3 Most Profitable Products per Region

WITH Regional_Product_Profit AS (
    SELECT 
        Region,
        Category,
        Product_Name,
        ROUND(SUM(Profit), 2) AS Total_Profit,
        DENSE_RANK() OVER(PARTITION BY Region ORDER BY SUM(Profit) DESC) AS Product_Rank
    FROM dbo.SuperstoreSales
    GROUP BY Region, Category, Product_Name
)
SELECT * 
FROM Regional_Product_Profit
WHERE Product_Rank <= 3;


-- 11. Cumulative Revenue Contribution by Sub-Category

WITH SubCategory_Totals AS (
    SELECT 
        Sub_Category,
        ROUND(SUM(Sales), 2) AS SubCat_Sales
    FROM dbo.SuperstoreSales
    GROUP BY Sub_Category
)
SELECT 
    Sub_Category,
    SubCat_Sales,
    SUM(SubCat_Sales) OVER(ORDER BY SubCat_Sales DESC ROWS UNBOUNDED PRECEDING) AS Running_Sales,
    ROUND(
        (SUM(SubCat_Sales) OVER(ORDER BY SubCat_Sales DESC ROWS UNBOUNDED PRECEDING) / SUM(SubCat_Sales) OVER()) * 100, 
    2) AS Cumulative_Sales_Pct
FROM SubCategory_Totals
ORDER BY SubCat_Sales DESC;



-- 12. Top 10 Sub-Categories by Order Volume, Profitability & Discount Impact

SELECT TOP 10
    Sub_Category,
    COUNT(DISTINCT Order_ID) AS Total_Orders,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND((SUM(Profit) / NULLIF(SUM(Sales), 0)) * 100, 2) AS Profit_Margin,
    ROUND(AVG(Discount) * 100, 2) AS Avg_Discount_Pct
FROM dbo.SuperstoreSales
GROUP BY Sub_Category
ORDER BY Total_Orders DESC;
