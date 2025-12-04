/*****************************************************************************
*   FileName:  02_Running_Aggregates.sql
*
*   Summary:   Demonstrates the OVER clause with running aggregates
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


-- Windowed SUM (SQL Server 2005)
SELECT SalesOrderID
	,SalesOrderDetailID
	,ProductId
	,OrderQty
	,SumQty = SUM(OrderQty) OVER()
FROM Sales.SalesOrderDetail
WHERE SalesOrderID IN (
	 66296
	,57646
	,59371
	,72798
	,49852
)
ORDER BY SalesOrderId, SalesOrderDetailID;




-- Running SUM (SQL Server 2012)
SELECT SalesOrderID
	,SalesOrderDetailID
	,ProductId
	,OrderQty
	,RunningSum = SUM(OrderQty) OVER(
		ORDER BY SalesOrderDetailID
	 )
FROM Sales.SalesOrderDetail
WHERE SalesOrderID IN (
	 66296
	,57646
	,59371
	,72798
	,49852
)
ORDER BY SalesOrderId, SalesOrderDetailID;




-- Running SUM
SELECT SalesOrderID
	,SalesOrderDetailID
	,ProductId
	,OrderQty
	,RunningSum = SUM(OrderQty) OVER(
        --PARTITION BY SalesOrderID
		ORDER BY SalesOrderDetailID
		ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW  --default
	 )
FROM Sales.SalesOrderDetail
WHERE SalesOrderID IN (
	 66296
	,57646
	,59371
	,72798
	,49852
)
ORDER BY SalesOrderId, SalesOrderDetailID;




-- Running SUM - SQL Server < 2012
WITH Ordini AS (
	SELECT *
	FROM Sales.SalesOrderDetail AS SD
	WHERE SalesOrderID IN (
		 66296
		,57646
		,59371
		,72798
		,49852
	)
)
SELECT SalesOrderID
	,SalesOrderDetailID
	,ProductId
	,OrderQty
	,RunningSum = (
		SELECT SUM(OrderQty) 
		FROM ordini
		WHERE SalesOrderDetailID <= SD.SalesOrderDetailID 
	 )
FROM ordini AS SD
ORDER BY SalesOrderId, SalesOrderDetailID;

