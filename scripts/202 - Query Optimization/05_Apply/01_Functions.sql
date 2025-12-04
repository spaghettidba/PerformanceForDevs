/*****************************************************************************
*   FileName:  01_Functions.sql
*
*   Summary:   Demonstrates the use of the APPLY operator with ITVFs compared
*              to the execution of scalar functions.
*
******************************************************************************
*   Copyright (C) 2014 Gianluca Sartori - sqlconsulting.it
*   All rights reserved. 
*
*   For more scripts and sample code, check out 
*      http://spaghettidba.com
*
*   You may alter this code for your own *non-commercial* purposes. You may
*   republish altered code as long as you include this copyright and give 
*	due credit. 
*
*
*   THIS CODE AND INFORMATION ARE PROVIDED "AS IS" WITHOUT WARRANTY OF 
*   ANY KIND, EITHER EXPRESSED OR IMPLIED, INCLUDING BUT NOT LIMITED 
*   TO THE IMPLIED WARRANTIES OF MERCHANTABILITY AND/OR FITNESS FOR A
*   PARTICULAR PURPOSE. 
*
******************************************************************************/


USE [AdventureWorks2016]
GO


-- Query with scalar function ufnGetProductListPrice
-- 9 seconds
SELECT sd.UnitPrice, dbo.ufnGetProductListPrice(sd.ProductID, sh.OrderDate) AS ListPrice
FROM Sales.SalesOrderDetail AS sd
INNER JOIN Sales.SalesOrderHeader AS sh
	ON sd.SalesOrderID = sh.SalesOrderID
GO



-- Inline Table Valued Function with same code
IF OBJECT_ID('ufnGetProductListPriceITVF') IS NULL
	EXEC('CREATE FUNCTION ufnGetProductListPriceITVF() RETURNS TABLE AS RETURN (SELECT 1 AS one)')
GO

ALTER FUNCTION [dbo].[ufnGetProductListPriceITVF](@ProductID [int], @OrderDate [datetime])
RETURNS TABLE
AS 
RETURN (

    SELECT plph.[ListPrice] 
    FROM [Production].[Product] p 
        INNER JOIN [Production].[ProductListPriceHistory] plph 
        ON p.[ProductID] = plph.[ProductID] 
            AND p.[ProductID] = @ProductID 
            AND @OrderDate BETWEEN plph.[StartDate] AND COALESCE(plph.[EndDate], CONVERT(datetime, '99991231', 112)) -- Make sure we get all the prices!
)
GO



SET STATISTICS TIME ON

-- Query with ITVF ufnGetProductListPrice and CROSS APPLY
-- 70 milliseconds !!!!
SELECT sd.UnitPrice, prices.listprice
FROM Sales.SalesOrderDetail AS sd
INNER JOIN Sales.SalesOrderHeader AS sh
	ON sd.SalesOrderID = sh.SalesOrderID
CROSS APPLY dbo.ufnGetProductListPriceITVF(sd.ProductID, sh.OrderDate) AS prices;
