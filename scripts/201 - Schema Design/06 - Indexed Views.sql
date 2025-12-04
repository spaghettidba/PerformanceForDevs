SET NOCOUNT,
    XACT_ABORT,
    QUOTED_IDENTIFIER,
    ANSI_NULLS,
    ANSI_PADDING,
    ANSI_WARNINGS,
    ARITHABORT,
    CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
GO

IF OBJECT_ID('IXView_Sales') IS NOT NULL
    DROP VIEW IXView_Sales;
GO

CREATE VIEW IXView_Sales
WITH SCHEMABINDING
AS
SELECT 
        soh.[SalesPersonID]
        ,p.[FirstName] + ' ' + COALESCE(p.[MiddleName], '') + ' ' + p.[LastName] AS [FullName]
        ,e.[JobTitle]
        ,st.[Name] AS [SalesTerritory]
        ,YEAR(DATEADD(m, 6, soh.[OrderDate])) AS [FiscalYear] 
        ,SUM(soh.[SubTotal]) AS SubTotal
		,COUNT_BIG(*) AS CB
    FROM [Sales].[SalesPerson] sp 
        INNER JOIN [Sales].[SalesOrderHeader] soh 
        ON sp.[BusinessEntityID] = soh.[SalesPersonID]
        INNER JOIN [Sales].[SalesTerritory] st 
        ON sp.[TerritoryID] = st.[TerritoryID] 
        INNER JOIN [HumanResources].[Employee] e 
        ON soh.[SalesPersonID] = e.[BusinessEntityID] 
		INNER JOIN [Person].[Person] p
		ON p.[BusinessEntityID] = sp.[BusinessEntityID]
	GROUP BY 
        soh.[SalesPersonID]
        ,p.[FirstName] + ' ' + COALESCE(p.[MiddleName], '') + ' ' + p.[LastName] 
        ,e.[JobTitle]
        ,st.[Name] 
        ,YEAR(DATEADD(m, 6, soh.[OrderDate])) 
GO


-- The view becomes indexed
CREATE UNIQUE CLUSTERED INDEX IX_IXView_Sales ON IXView_Sales ([SalesPersonID], FiscalYear)
GO


-- Can be used to avoid reading source tables
-- But the optimizer can skip it (show execution plan)
SELECT 
    pvt.[SalesPersonID]
    ,pvt.[FullName]
    ,pvt.[JobTitle]
    ,pvt.[SalesTerritory]
    ,pvt.[2012]
    ,pvt.[2013]
    ,pvt.[2014] 
FROM (
	SELECT * FROM IXView_Sales
) AS src
PIVOT 
(
    SUM([SubTotal]) 
    FOR [FiscalYear] 
    IN ([2012], [2013], [2014])
) AS pvt



-- Can be forced with the hint NOEXPAND
-- (show execution plan)
SELECT 
    pvt.[SalesPersonID]
    ,pvt.[FullName]
    ,pvt.[JobTitle]
    ,pvt.[SalesTerritory]
    ,pvt.[2012]
    ,pvt.[2013]
    ,pvt.[2014] 
FROM (
	SELECT * FROM IXView_Sales WITH (NOEXPAND)
) AS src
PIVOT 
(
    SUM([SubTotal]) 
    FOR [FiscalYear] 
    IN ([2012], [2013], [2014])
) AS pvt;




-- updating one of the tables in the 
-- indexed view requires updating the
-- indexed view as well (expected)
BEGIN TRAN
    UPDATE soh
    SET SubTotal = SubTotal*1.01
    FROM [Sales].[SalesOrderHeader] AS soh;
ROLLBACK




-- updating one of the tables in the 
-- indexed view requires respecting the
-- SET options required for creating 
-- the indexed view (unexpected!!)
BEGIN TRAN
    -- let's change ANSI_NULLS
    SET ANSI_NULLS OFF;
    -- update the table
    UPDATE soh
    SET SubTotal = SubTotal*1.01
    FROM [Sales].[SalesOrderHeader] AS soh;
ROLLBACK