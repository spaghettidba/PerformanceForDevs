RETURN
GO

IF OBJECT_ID('SalesByPersonId') IS NOT NULL
    DROP PROCEDURE SalesByPersonId;
GO


CREATE PROCEDURE SalesByPersonId @SalesPersonId int
AS
SELECT 
     soh.[SalesPersonID]
    ,p.[FirstName] + ' ' + COALESCE(p.[MiddleName], '') + ' ' + p.[LastName] AS [FullName]
    ,e.[JobTitle]
    ,st.[Name] AS [SalesTerritory]
    ,YEAR(DATEADD(m, 6, soh.[OrderDate])) AS [FiscalYear] 
    ,SUM(soh.[SubTotal]) AS SubTotal
	,COUNT(*) AS Order_Count
FROM [Sales].[SalesPerson] sp 
INNER JOIN [Sales].[SalesOrderHeader] soh 
    ON sp.[BusinessEntityID] = soh.[SalesPersonID]
INNER JOIN [Sales].[SalesTerritory] st 
    ON sp.[TerritoryID] = st.[TerritoryID] 
INNER JOIN [HumanResources].[Employee] e 
    ON soh.[SalesPersonID] = e.[BusinessEntityID] 
INNER JOIN [Person].[Person] p
	ON p.[BusinessEntityID] = sp.[BusinessEntityID]
WHERE soh.SalesPersonID = @SalesPersonId
GROUP BY 
    soh.[SalesPersonID]
    ,p.[FirstName] + ' ' + COALESCE(p.[MiddleName], '') + ' ' + p.[LastName] 
    ,e.[JobTitle]
    ,st.[Name] 
    ,YEAR(DATEADD(m, 6, soh.[OrderDate]))
GO

EXECUTE SalesByPersonId 275;


SELECT qs.plan_handle, 
    t.text, p.query_plan
FROM sys.dm_exec_query_stats AS qs
CROSS APPLY sys.dm_exec_sql_text(qs.plan_handle) AS t
CROSS APPLY sys.dm_exec_query_plan(qs.plan_handle) AS p
WHERE t.objectid = OBJECT_ID('SalesByPersonId')






-- Execute again with actual execution plan
-- show the compiled value and runtime value
EXECUTE SalesByPersonId 280;



-- Execute without parameterizing
-- Query plan is different!!
SELECT 
     soh.[SalesPersonID]
    ,p.[FirstName] + ' ' + COALESCE(p.[MiddleName], '') + ' ' + p.[LastName] AS [FullName]
    ,e.[JobTitle]
    ,st.[Name] AS [SalesTerritory]
    ,YEAR(DATEADD(m, 6, soh.[OrderDate])) AS [FiscalYear] 
    ,SUM(soh.[SubTotal]) AS SubTotal
	,COUNT(*) AS Order_Count
FROM [Sales].[SalesPerson] sp 
INNER JOIN [Sales].[SalesOrderHeader] soh 
    ON sp.[BusinessEntityID] = soh.[SalesPersonID]
INNER JOIN [Sales].[SalesTerritory] st 
    ON sp.[TerritoryID] = st.[TerritoryID] 
INNER JOIN [HumanResources].[Employee] e 
    ON soh.[SalesPersonID] = e.[BusinessEntityID] 
INNER JOIN [Person].[Person] p
	ON p.[BusinessEntityID] = sp.[BusinessEntityID]
WHERE soh.SalesPersonID = 280  -- hardcoded 
GROUP BY 
    soh.[SalesPersonID]
    ,p.[FirstName] + ' ' + COALESCE(p.[MiddleName], '') + ' ' + p.[LastName] 
    ,e.[JobTitle]
    ,st.[Name] 
    ,YEAR(DATEADD(m, 6, soh.[OrderDate]))



-- How do I make sure I get the best 
-- plan for the parameters?

-- 1 -- sp_recompile
EXEC sp_recompile 'SalesByPersonId'
EXEC SalesByPersonId 280

-- let's get back to the original plan
EXEC sp_recompile 'SalesByPersonId'
EXEC SalesByPersonId 275


-- 2 -- EXEC WITH RECOMPILE
EXEC SalesByPersonId 280 WITH RECOMPILE


-- 3 -- CHANGE STORED PROCEDURE --> CREATE PROC WITH RECOMPILE
GO

-- 4 -- CHANGE STORED PROCEDURE --> OPTION (OPTIMIZE FOR)
IF OBJECT_ID('SalesByPersonId_Optimize') IS NOT NULL
    DROP PROCEDURE SalesByPersonId_Optimize;
GO

CREATE PROCEDURE SalesByPersonId_Optimize @SalesPersonId int
AS
SELECT 
     soh.[SalesPersonID]
    ,p.[FirstName] + ' ' + COALESCE(p.[MiddleName], '') + ' ' + p.[LastName] AS [FullName]
    ,e.[JobTitle]
    ,st.[Name] AS [SalesTerritory]
    ,YEAR(DATEADD(m, 6, soh.[OrderDate])) AS [FiscalYear] 
    ,SUM(soh.[SubTotal]) AS SubTotal
	,COUNT(*) AS Order_Count
FROM [Sales].[SalesPerson] sp 
INNER JOIN [Sales].[SalesOrderHeader] soh 
    ON sp.[BusinessEntityID] = soh.[SalesPersonID]
INNER JOIN [Sales].[SalesTerritory] st 
    ON sp.[TerritoryID] = st.[TerritoryID] 
INNER JOIN [HumanResources].[Employee] e 
    ON soh.[SalesPersonID] = e.[BusinessEntityID] 
INNER JOIN [Person].[Person] p
	ON p.[BusinessEntityID] = sp.[BusinessEntityID]
WHERE soh.SalesPersonID = @SalesPersonId
GROUP BY 
    soh.[SalesPersonID]
    ,p.[FirstName] + ' ' + COALESCE(p.[MiddleName], '') + ' ' + p.[LastName] 
    ,e.[JobTitle]
    ,st.[Name] 
    ,YEAR(DATEADD(m, 6, soh.[OrderDate]))
--OPTION (OPTIMIZE FOR UNKNOWN)
OPTION (OPTIMIZE FOR (@SalesPersonId = 280)) 
GO


-- Show the execution plan optimized for 280
EXEC SalesByPersonId_Optimize 275;


-- 5 -- Disable Parameter sniffing at database level
--      (Not recommended)
USE [AdventureWorks2016]
GO
ALTER DATABASE SCOPED CONFIGURATION SET PARAMETER_SNIFFING = OFF;
GO
