/*****************************************************************************
*   FileName:  01_OVER_basics.sql
*
*   Summary:   Demonstrates the basics of the OVER clause 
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

USE AdventureWorks2016;
GO


-- Ranking functions
SELECT SalesOrderID
	,ProductId
	,OrderQty
	,RowNumByQuantity    = ROW_NUMBER() OVER(ORDER BY OrderQty)
	,RankByQuantity      = RANK()       OVER(ORDER BY OrderQty)
	,DenseRankByQuantity = DENSE_RANK() OVER(ORDER BY OrderQty)
FROM Sales.SalesOrderDetail
WHERE SalesOrderID = 51836
ORDER BY OrderQty;



-- Grouped Ranking functions
SELECT SalesOrderID
	,ProductId
	,OrderQty
	,RowNumByQuantity    = ROW_NUMBER() OVER(PARTITION BY SalesOrderId ORDER BY OrderQty)
	,RankByQuantity      = RANK()       OVER(PARTITION BY SalesOrderId ORDER BY OrderQty)
	,DenseRankByQuantity = DENSE_RANK() OVER(PARTITION BY SalesOrderId ORDER BY OrderQty)
FROM Sales.SalesOrderDetail
WHERE SalesOrderID IN (
	 66296
	,57646
	,59371
	,72798
	,49852
)
ORDER BY SalesOrderId, OrderQty;




-- Windowed aggregates
SELECT SalesOrderID
	,ProductId
	,OrderQty
	,AvgQuantity = AVG(OrderQty) OVER(PARTITION BY SalesOrderId)
	,TotQuantity = SUM(OrderQty) OVER(PARTITION BY SalesOrderId)
	,MaxQuantity = MAX(OrderQty) OVER(PARTITION BY SalesOrderId)
	,CountRows   = COUNT(*)      OVER(PARTITION BY SalesOrderId)
FROM Sales.SalesOrderDetail
WHERE SalesOrderID IN (
	 66296
	,57646
	,59371
	,72798
	,49852
)
ORDER BY SalesOrderId, SalesOrderDetailID;




-- Example: find row with max quantity per order
WITH RankedOrders AS (
	SELECT SalesOrderID
		,SalesOrderDetailID
		,ProductId
		,OrderQty
		,RowNum = ROW_NUMBER() OVER(
			PARTITION BY SalesOrderId 
			ORDER BY OrderQty DESC
		 )
	FROM Sales.SalesOrderDetail
	WHERE SalesOrderID IN (
		 65234
		,53492
		,63237
		,63181
		,44797
	)
)
SELECT *
FROM RankedOrders
WHERE RowNum = 1
ORDER BY SalesOrderId;



-- Without OVER


SELECT SalesOrderID
	,SalesOrderDetailID
	,ProductId
	,OrderQty
FROM Sales.SalesOrderDetail AS SOD
WHERE SalesOrderID IN (
	 65234
	,53492
	,63237
	,63181
	,44797
)
AND SalesOrderDetailID = (
	SELECT TOP(1) SalesOrderDetailID
	FROM Sales.SalesOrderDetail
	WHERE SalesOrderID = SOD.SalesOrderID
	ORDER BY OrderQty DESC
)
ORDER BY SalesOrderId;


