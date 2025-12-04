/*****************************************************************************
*   FileName:  02_Assegnazione_set_based.sql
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

USE AdventureWorks2012;
GO


/*
 * RULES:
 * Orders are shipped following DueDate precedence
 * Only complete rows are shipped
 */

WITH ordini AS (
	SELECT SH.SalesOrderID
		,SD.SalesOrderDetailID
		,SH.DueDate
		,SD.ProductID
		,SD.OrderQty
		,rowid_product = ROW_NUMBER() OVER (
			PARTITION BY SD.ProductId
			ORDER BY SH.DueDate
				,SH.SalesOrderID
				,SD.SalesOrderDetailID
		)
	FROM Sales.SalesOrderHeader AS SH
	INNER JOIN Sales.SalesOrderDetail AS SD
		ON SH.SalesOrderID = SD.SalesOrderID
	INNER JOIN Tally AS T
		ON SD.OrderQty >= T.n
),
giacenza AS (
	SELECT ProductId
		,LocationId
		,Shelf
		,Bin
		,Quantity
		,rowid_product = ROW_NUMBER() OVER (
			PARTITION BY ProductId
			ORDER BY Quantity DESC
		)
	FROM Production.ProductInventory AS PV
	INNER JOIN Tally AS T
		ON PV.Quantity >= T.n
),
assegnazioni AS (
	SELECT ORD.*, INV.LocationID
	FROM ordini AS ORD	
	INNER JOIN giacenza AS INV
		ON ORD.ProductID = INV.ProductID
		AND ORD.rowid_product = INV.rowid_product
	WHERE ORD.SalesOrderDetailID IN (

		-- complete rows only

		SELECT ORD1.SalesOrderDetailID
		FROM ordini AS ORD1
		LEFT JOIN giacenza AS INV1
			ON ORD1.ProductID = INV1.ProductID
			AND ORD1.rowid_product = INV1.rowid_product
		GROUP BY ORD1.SalesOrderDetailID
		HAVING COUNT(INV1.LocationID) = COUNT(*)
	)
),
assegnazioni_aggregate AS (
	SELECT SalesOrderID, SalesOrderDetailID, ProductID, LocationID, SUM(OrderQty) AS OrderQuantity
	FROM assegnazioni
	GROUP BY SalesOrderID, SalesOrderDetailID, ProductID, LocationID
)
SELECT SalesOrderID, SalesOrderDetailID, ProductID, SUM(OrderQuantity) AS OrderQuantity
FROM assegnazioni_aggregate
GROUP BY SalesOrderID, SalesOrderDetailID, ProductID
ORDER BY SalesOrderID, SalesOrderDetailID, ProductID

