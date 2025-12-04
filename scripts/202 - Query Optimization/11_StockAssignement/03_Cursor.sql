/*****************************************************************************
*   FileName:  03_Cursor.sql
*
*   Summary: Assigns orders to warehouse inventory
*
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
SET STATISTICS IO OFF;
SET NOCOUNT ON;
SET ANSI_WARNINGS OFF;

-- Raise quantities to make the calculation more complex
-- UPDATE Sales.SalesOrderDetail SET OrderQty = OrderQty * ((ABS(CHECKSUM(NEWID()))%4) + 1)


-- Create temporary tables for orders and stock

IF OBJECT_ID('tempdb..#orders') IS NOT NULL	
	DROP TABLE #orders;

IF OBJECT_ID('tempdb..#inventory') IS NOT NULL	
	DROP TABLE #inventory;

IF OBJECT_ID('tempdb..#assegnate') IS NOT NULL	
	DROP TABLE #assegnate;


-- Insert all orders in the temp table

SELECT 
	 SH.SalesOrderID
	,SD.SalesOrderDetailID
	,SH.DueDate
	,SD.ProductID
	,SD.OrderQty
INTO #orders
FROM Sales.SalesOrderHeader AS SH
INNER JOIN Sales.SalesOrderDetail AS SD
	ON SH.SalesOrderID = SD.SalesOrderID;



-- Insert in the temp table all the stock 

SELECT ProductId
	,LocationId
	,Shelf
	,Bin
	,SUM(Quantity) AS Quantity
INTO #inventory
FROM Production.ProductInventory AS PV
WHERE Quantity > 0
GROUP BY ProductId, LocationId, Shelf, Bin;



CREATE TABLE #assegnate (
	id int identity(1,1) PRIMARY KEY,
	SalesOrderDetailID int,
	ProductId int,
	Quantity int,
	LocationId int
)


DECLARE @SalesOrderDetailID int, @ProductID int, @OrderQty int
DECLARE @giacente int;

DECLARE ord CURSOR STATIC LOCAL FORWARD_ONLY READ_ONLY
FOR
SELECT SalesOrderDetailID, ProductID, OrderQty
FROM #orders
ORDER BY DueDate
	,SalesOrderID
	,SalesOrderDetailID


OPEN ord

FETCH NEXT FROM ord INTO @SalesOrderDetailID, @ProductID, @OrderQty


WHILE @@FETCH_STATUS = 0
BEGIN

	SELECT @giacente = SUM(Quantity) 
	FROM #inventory
	WHERE ProductID = @ProductID
		AND Quantity > 0

	IF @giacente >= @OrderQty 
	BEGIN

		DECLARE @updatedQuantity int;

		DECLARE @tmpQuantity TABLE (
			quantity int,
			LocationID int
		);
		
		SET @updatedQuantity = 0;
		DELETE FROM @tmpQuantity;

		WHILE @updatedQuantity < @OrderQty
		BEGIN

			DELETE FROM @tmpQuantity;

			WITH inventory AS (
				SELECT TOP(1) *
				FROM #inventory
				WHERE ProductId = @ProductID
					AND Quantity > 0
				ORDER BY Quantity DESC
			)
			UPDATE inventory
			SET Quantity = 
				CASE 
					WHEN Quantity >= (@OrderQty - @updatedQuantity) 
						THEN Quantity - (@OrderQty - @updatedQuantity) 
					ELSE 0 
				END
			OUTPUT (deleted.Quantity - inserted.Quantity), deleted.locationId INTO @tmpQuantity


			SELECT @updatedQuantity += quantity
			FROM @tmpQuantity; 


			INSERT INTO #assegnate (
				SalesOrderDetailID,
				ProductId,
				Quantity,
				LocationId
			)
			SELECT @SalesOrderDetailID,
				@ProductID,
				quantity,
				LocationID
			FROM @tmpQuantity;

		END
			
	END

	FETCH NEXT FROM ord INTO @SalesOrderDetailID, @ProductID, @OrderQty

END

CLOSE ord
DEALLOCATE ord






-- Lista degli ordini con relativa assegnazione a magazzino
SELECT SalesOrderDetailID, ProductID, SUM(Quantity) AS Quantity
FROM #assegnate
GROUP BY SalesOrderDetailID, ProductId;