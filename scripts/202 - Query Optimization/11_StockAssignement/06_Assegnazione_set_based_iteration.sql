/*****************************************************************************
*   FileName:  06_Assegnazione_set_based_iteration.sql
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


SET NOCOUNT ON;
SET ANSI_WARNINGS OFF;

IF OBJECT_ID('tempdb..#assegnazioni') IS NOT NULL
	DROP TABLE #assegnazioni;
GO

CREATE TABLE #assegnazioni (
	rowid int, 
	SalesOrderID int, 
	SalesOrderDetailID int, 
	DueDate datetime, 
	ProductID int, 
	OrderQty int, 
	rowid_product int, 
	LocationID int,
	rowid_inventory int,
	qta_assegnata int
);


/*
 * REGOLE:
 * Consegno prima gli ordini con DueDate precedente
 * Consegno solo righe ordine complete
 */

DECLARE @rows_affected int = 1;

WHILE @rows_affected > 0
BEGIN

	WITH ordini AS (
		SELECT 
			 rowid = ROW_NUMBER() OVER (ORDER BY SalesOrderDetailId)
			,SH.SalesOrderID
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
		WHERE NOT EXISTS (
			-- escludo le righe già assegnate
			SELECT 1
			FROM #assegnazioni AS A
			WHERE A.SalesOrderDetailID = SD.SalesOrderDetailID
		)
		AND EXISTS (
			-- prendo solo gli ordini con giacenza sufficiente
			SELECT 1
			FROM Production.ProductInventory
			WHERE Quantity > 0
				AND ProductID = SD.ProductID
			GROUP BY ProductID
			HAVING SUM(Quantity) - (SELECT ISNULL(SUM(qta_assegnata),0) FROM #assegnazioni WHERE ProductID = SD.ProductID) >= SD.OrderQty
		)
	),
	giacenza AS (
		SELECT 
			 rowid = ROW_NUMBER() OVER(
				ORDER BY ProductId, LocationId
			 )
			,ProductId
			,LocationId
			,Shelf
			,Bin
			,Quantity - A.assegnate AS Quantity
			,rowid_product = ROW_NUMBER() OVER (
				PARTITION BY ProductId
				ORDER BY Quantity DESC
			)
		FROM Production.ProductInventory AS PV
		OUTER APPLY (
			-- sottraggo la quantità già assegnata
			SELECT ISNULL(SUM(qta_assegnata),0) AS assegnate
			FROM #assegnazioni AS A
			WHERE PV.ProductID = A.ProductID
				AND PV.LocationID = A.LocationID
		) AS A
		INNER JOIN Tally AS T
			ON PV.Quantity - A.assegnate >= T.n
		WHERE EXISTS (
			-- prendo solo la giacenza relativa agli ordini
			SELECT 1
			FROM Sales.SalesOrderDetail
			WHERE ProductID = PV.ProductID
		)
	),
	assegnazioni AS (
		SELECT ORD.*, 
			INV.LocationID, INV.rowid AS rowid_inventory, 
			qta_assegnata = 1 * ISNULL(mult,0)
		FROM ordini AS ORD	
		INNER JOIN giacenza AS INV
			ON ORD.ProductID = INV.ProductID
			AND ORD.rowid_product = INV.rowid_product
		CROSS APPLY (
			-- righe ordine complete
			SELECT CASE WHEN COUNT(INV1.LocationID) = COUNT(*) THEN 1 ELSE 0 END AS mult
			FROM ordini AS ORD1
			LEFT JOIN giacenza AS INV1
				ON ORD1.ProductID = INV1.ProductID
				AND ORD1.rowid_product = INV1.rowid_product
			GROUP BY ORD1.SalesOrderDetailID
			HAVING ORD1.SalesOrderDetailID = ORD.SalesOrderDetailID
		) AS OA
	)
	INSERT INTO #assegnazioni
	SELECT *
	FROM assegnazioni


SET @rows_affected = @@ROWCOUNT

PRINT @rows_affected
--RAISERROR('%i righe interessate',2,1,@rows_affected) WITH NOWAIT

END

SELECT SalesOrderID, SalesOrderDetailID, ProductID, COUNT(*) AS OrderQty
FROM #assegnazioni
WHERE qta_assegnata <> 0
GROUP BY SalesOrderID, SalesOrderDetailID, ProductID
ORDER BY  SalesOrderDetailID, ProductID;
