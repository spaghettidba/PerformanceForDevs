/*****************************************************************************
*   FileName:  06_Assignement_noupdate.sql
*
*   Summary: Assigns orders to warehouse inventory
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

USE AdventureWorks2012
GO

SET STATISTICS TIME OFF;
SET STATISTICS IO ON;
SET NOCOUNT ON;
SET ANSI_WARNINGS OFF;


-- Raise quantities to make the calculation more complex
-- UPDATE Sales.SalesOrderDetail SET OrderQty = OrderQty * ((ABS(CHECKSUM(NEWID()))%4) + 1)


-- Create temporary tables for orders and stock

IF OBJECT_ID('tempdb..#orders') IS NOT NULL	
	DROP TABLE #orders;

IF OBJECT_ID('tempdb..#inventory') IS NOT NULL	
	DROP TABLE #inventory;

-- Create a temp table to hold results 

IF OBJECT_ID('tempdb..#assignment') IS NOT NULL	
	DROP TABLE #assignment;


-- Insert in the temp table all the order rows 
-- multiplying rows by the quantity

SELECT 
	 rowid = ROW_NUMBER() OVER (ORDER BY SalesOrderDetailId)
	,SH.SalesOrderID
	,SD.SalesOrderDetailID
	,SH.DueDate
	,SD.ProductID
	,SD.OrderQty
INTO #orders
FROM Sales.SalesOrderHeader AS SH
INNER JOIN Sales.SalesOrderDetail AS SD
	ON SH.SalesOrderID = SD.SalesOrderID
INNER JOIN Tally AS T
	ON SD.OrderQty >= T.n
ORDER BY SD.ProductId
	,SH.DueDate
	,SD.SalesOrderDetailID;

	
-- Insert in the temp table all the stock 
-- multiplying rows by the quantity

SELECT 
	 rowid = ROW_NUMBER() OVER(
		ORDER BY ProductId, LocationId
	 )
	,ProductId
	,LocationId
	,Shelf
	,Bin
	,Quantity
INTO #inventory
FROM Production.ProductInventory AS PV
INNER JOIN Tally AS T
	ON PV.Quantity >= T.n
WHERE ProductID IN (
	SELECT ProductID
	FROM #orders 
);




CREATE TABLE #assignment (
	rowid int,
	SalesOrderID int,
	SalesOrderDetailID int,
	ProductID int,
	LocationID int,
	inventory_rowid int
)



DECLARE @rows_affected int = 1;


WHILE @rows_affected > 0
BEGIN

	-- Delete order rows with insufficient stock
	DELETE 
	FROM #orders
	WHERE SalesOrderDetailID IN (
		SELECT SalesOrderDetailID
		FROM #orders AS ORD
		GROUP BY SalesOrderDetailID, ProductID
		HAVING COUNT(*) > (
				SELECT COUNT(*)
				FROM #inventory
				WHERE ProductID = ORD.ProductID
			)
	);


	WITH orders AS (
		SELECT *,
			rowid_product = ROW_NUMBER() OVER (
				PARTITION BY ProductId
				ORDER BY DueDate
					,SalesOrderID
					,SalesOrderDetailID
			)
		FROM #orders
	),
	inventory AS (
		SELECT *,
			rowid_product = ROW_NUMBER() OVER (
				PARTITION BY ProductId
				ORDER BY Quantity DESC
			)
		FROM #inventory
	)
	INSERT INTO #assignment
	SELECT 
		 ORD.rowid
		,ORD.SalesOrderID
		,ORD.SalesOrderDetailID
		,ORD.ProductID
		,INV.LocationID
		,INV.rowid
	FROM orders AS ORD
	INNER JOIN inventory AS INV
		ON ORD.ProductID = INV.ProductID
		AND ORD.rowid_product = INV.rowid_product
	WHERE ORD.SalesOrderDetailID IN (

		-- complete order rows only

		SELECT ORD1.SalesOrderDetailID
		FROM orders AS ORD1
		LEFT JOIN inventory AS INV1
			ON ORD1.ProductID = INV1.ProductID
			AND ORD1.rowid_product = INV1.rowid_product
		GROUP BY ORD1.SalesOrderDetailID
		HAVING COUNT(INV1.LocationID) = COUNT(*)
	);
	
	

	SET @rows_affected = @@ROWCOUNT;


	PRINT CAST(@rows_affected AS varchar(10)) + ' righe interessate';


	-- Delete incomplete rows (will never be assigned)

	WITH orders AS (
		SELECT *,
			rowid_product = ROW_NUMBER() OVER (
				PARTITION BY ProductId
				ORDER BY DueDate
					,SalesOrderID
					,SalesOrderDetailID
			)
		FROM #orders
	),
	inventory AS (
		SELECT *,
			rowid_product = ROW_NUMBER() OVER (
				PARTITION BY ProductId
				ORDER BY Quantity DESC
			)
		FROM #inventory
	)
	DELETE 
	FROM orders 
	WHERE SalesOrderDetailID IN (
		SELECT ORD1.SalesOrderDetailID
		FROM orders AS ORD1
		LEFT JOIN inventory AS INV1
			ON ORD1.ProductID = INV1.ProductID
			AND ORD1.rowid_product = INV1.rowid_product
		GROUP BY ORD1.SalesOrderDetailID
		HAVING COUNT(INV1.LocationID) <> COUNT(*)
			AND COUNT(INV1.LocationID) > 0
	);


	
	-- Delete the rows already assigned
	DELETE 
	FROM #orders
	WHERE rowid IN (
		SELECT rowid
		FROM #assignment
	);



	-- Delete from inventory the rows already assigned
	DELETE 
	FROM #inventory
	WHERE rowid IN (
		SELECT inventory_rowid 
		FROM #assignment
	);




END -- End While




-- Results: order assigned to stock inventory
SELECT SalesOrderID, SalesOrderDetailID, ProductID, COUNT(*) AS OrderQty
FROM #assignment
GROUP BY SalesOrderID, SalesOrderDetailID, ProductID
ORDER BY  SalesOrderDetailID, ProductID;

