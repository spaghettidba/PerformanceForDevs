/*****************************************************************************
*   FileName:  02_Top.sql
*
*   Summary:   Demonstrates the use of the APPLY operator combined with
*              the non-relational operator TOP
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

SET STATISTICS TIME ON;
SET STATISTICS IO ON;


-- Query 1
--------------------------------------------------------
-- Last order date by customer
-- and date of last order

-- for a single customer I can use ORDER BY
SELECT TOP(1) CustomerID
	, orderDate
	, SalesOrderID
FROM Sales.SalesOrderHeader
WHERE CustomerId = 11015
ORDER BY orderDate DESC, SalesOrderID DESC



-- Query 2
--------------------------------------------------------
-- For all customers
-- I can use a correlated subquery
-- to extract max date

SELECT C.CustomerID
	, M.maxSalesOrderId
	, M.maxOrderDate
FROM Sales.Customer AS C
INNER JOIN (
	SELECT CustomerID
		, maxOrderDate = MAX(orderDate)
		, maxSalesOrderId = (
			SELECT MAX(SalesOrderID) 
			FROM Sales.SalesOrderHeader
			WHERE OrderDate = MAX(SH.orderDate)
				AND CustomerID = SH.CustomerID
		  )
	FROM Sales.SalesOrderHeader AS SH
	GROUP BY CustomerID
) AS M
	ON C.CustomerID = M.CustomerID
ORDER BY C.CustomerID;



-- Query 3
--------------------------------------------------------
-- or a JOIN
SELECT C.CustomerID
	, M1.maxSalesOrderId
	, M.maxOrderDate
FROM Sales.Customer AS C
INNER JOIN (
	SELECT CustomerID
		, maxOrderDate = MAX(orderDate)
	FROM Sales.SalesOrderHeader AS SH
	GROUP BY CustomerID
) AS M
	ON C.CustomerID = M.CustomerID
INNER JOIN (
	SELECT CustomerId
		, orderDate
		, maxSalesOrderId = MAX(salesOrderId)
	FROM Sales.SalesOrderHeader AS SH
	GROUP BY CustomerId
		, orderDate
) AS M1
	ON  C.CustomerID = M1.CustomerID
	AND M.maxOrderDate = M1.OrderDate
ORDER BY C.CustomerID;




-- Query 4
--------------------------------------------------------
-- Now I also wanto the order amount

SELECT C.CustomerID
	, M.maxSalesOrderId
	, M.maxOrderDate
	, TotalDue = (
		SELECT TotalDue
		FROM Sales.SalesOrderHeader
		WHERE CustomerID = C.CustomerID
			AND SalesOrderID = M.maxSalesOrderId
			AND OrderDate = M.maxOrderDate
	)
FROM Sales.Customer AS C
INNER JOIN (
	SELECT CustomerID
		, maxOrderDate = MAX(orderDate)
		, maxSalesOrderId = (
			SELECT MAX(SalesOrderID) 
			FROM Sales.SalesOrderHeader
			WHERE OrderDate = MAX(SH.orderDate)
				AND CustomerID = SH.CustomerID
		  )
	FROM Sales.SalesOrderHeader AS SH
	GROUP BY CustomerID
) AS M
	ON C.CustomerID = M.CustomerID
ORDER BY C.CustomerID;




-- Query 5
--------------------------------------------------------
-- Now also the date of the last order


SELECT C.CustomerID
	, M.maxSalesOrderId
	, M.maxOrderDate
	, TotalDue = (
		SELECT TotalDue
		FROM Sales.SalesOrderHeader
		WHERE CustomerID = C.CustomerID
			AND SalesOrderID = M.maxSalesOrderId
			AND OrderDate = M.maxOrderDate
	)
	, ShipDate = (
		SELECT ShipDate
		FROM Sales.SalesOrderHeader
		WHERE CustomerID = C.CustomerID
			AND SalesOrderID = M.maxSalesOrderId
			AND OrderDate = M.maxOrderDate
	)
FROM Sales.Customer AS C
INNER JOIN (
	SELECT CustomerID
		, maxOrderDate = MAX(orderDate)
		, maxSalesOrderId = (
			SELECT MAX(SalesOrderID) 
			FROM Sales.SalesOrderHeader
			WHERE OrderDate = MAX(SH.orderDate)
				AND CustomerID = SH.CustomerID
		  )
	FROM Sales.SalesOrderHeader AS SH
	GROUP BY CustomerID
) AS M
	ON C.CustomerID = M.CustomerID
ORDER BY C.CustomerID;




-- Query 6
--------------------------------------------------------
-- Also, status of the last order


SELECT C.CustomerID
	, M.maxSalesOrderId
	, M.maxOrderDate
	, TotalDue = (
		SELECT TotalDue
		FROM Sales.SalesOrderHeader
		WHERE CustomerID = C.CustomerID
			AND SalesOrderID = M.maxSalesOrderId
			AND OrderDate = M.maxOrderDate
	)
	, ShipDate = (
		SELECT ShipDate
		FROM Sales.SalesOrderHeader
		WHERE CustomerID = C.CustomerID
			AND SalesOrderID = M.maxSalesOrderId
			AND OrderDate = M.maxOrderDate
	)
	, Status = (
		SELECT Status
		FROM Sales.SalesOrderHeader
		WHERE CustomerID = C.CustomerID
			AND SalesOrderID = M.maxSalesOrderId
			AND OrderDate = M.maxOrderDate
	)
FROM Sales.Customer AS C
INNER JOIN (
	SELECT CustomerID
		, maxOrderDate = MAX(orderDate)
		, maxSalesOrderId = (
			SELECT MAX(SalesOrderID) 
			FROM Sales.SalesOrderHeader
			WHERE OrderDate = MAX(SH.orderDate)
				AND CustomerID = SH.CustomerID
		  )
	FROM Sales.SalesOrderHeader AS SH
	GROUP BY CustomerID
) AS M
	ON C.CustomerID = M.CustomerID
ORDER BY C.CustomerID;





-- Query 7
--------------------------------------------------------
-- WHERE EXISTS to filter rows
-- and only 1 JOIN

SELECT C.CustomerID
	, SH.salesOrderId AS maxSalesOrderId
	, SH.OrderDate AS maxOrderDate
	, SH.TotalDue
	, SH.ShipDate
	, SH.Status
FROM Sales.Customer AS C
INNER JOIN Sales.SalesOrderHeader AS SH
	ON C.CustomerID = SH.CustomerID
WHERE EXISTS (
	SELECT *
	FROM (
		SELECT CustomerID
			, maxOrderDate = MAX(orderDate)
			, maxSalesOrderId = (
				SELECT MAX(SalesOrderID) 
				FROM Sales.SalesOrderHeader
				WHERE OrderDate = MAX(SH.orderDate)
					AND CustomerID = SH.CustomerID
			  )
		FROM Sales.SalesOrderHeader AS SH
		GROUP BY CustomerID
		HAVING CustomerId = SH.CustomerID
	) AS agg_row
	WHERE maxSalesOrderId = SH.SalesOrderID
		AND maxOrderDate = SH.OrderDate
)
ORDER BY C.CustomerID;




-- Query 8
--------------------------------------------------------
-- CROSS APPLY to extract all columns
-- in a single pass
-- JOIN strategy: nested loops

SELECT C.CustomerID
	, A.maxSalesOrderId
	, A.maxOrderDate
	, A.TotalDue
	, A.ShipDate
	, A.Status
FROM Sales.Customer AS C
OUTER APPLY ( 
	SELECT TOP(1) 
		 SalesOrderID AS maxSalesOrderId
		,orderdate AS maxOrderDate
		,TotalDue
		,ShipDate
		,Status
    FROM Sales.SalesOrderHeader AS O
    WHERE O.CustomerID = C.CustomerID
    ORDER BY orderdate DESC, SalesOrderID DESC
) AS A
ORDER BY C.CustomerID




-- Query 9
--------------------------------------------------------
-- ROW_NUMBER() instead of TOP
-- please note the position of the predicate "WHERE RN = 1"
-- JOIN strategy: nested loops

SELECT C.CustomerID
	, A.maxSalesOrderId
	, A.maxOrderDate
	, A.TotalDue
	, A.ShipDate
	, A.Status
FROM Sales.Customer AS C
CROSS APPLY ( 
	SELECT * 
	FROM (
		SELECT RN = ROW_NUMBER() OVER(ORDER BY orderdate DESC, SalesOrderID DESC)
			,SalesOrderID AS maxSalesOrderId
			,orderdate AS maxOrderDate
			,TotalDue
			,ShipDate
			,Status
		FROM Sales.SalesOrderHeader AS O
		WHERE O.CustomerID = C.CustomerID
	) AS B
	WHERE RN = 1
) AS A
ORDER BY C.CustomerID



-- Query 10
--------------------------------------------------------
-- ROW_NUMBER() instead of TOP
-- Uses PARTITION BY to group
-- Filters after grouping
-- JOIN strategy: Merge Join

SELECT C.CustomerID
	, A.maxSalesOrderId
	, A.maxOrderDate
	, A.TotalDue
	, A.ShipDate
	, A.Status
FROM Sales.Customer AS C
CROSS APPLY ( 
	SELECT * 
	FROM (
		SELECT CustomerId
			,RN = ROW_NUMBER() OVER(
				PARTITION BY CustomerId 
				ORDER BY orderdate DESC, SalesOrderID DESC
			 )
			,SalesOrderID AS maxSalesOrderId
			,orderdate AS maxOrderDate
			,TotalDue
			,ShipDate
			,Status
		FROM Sales.SalesOrderHeader AS O
	) AS B
	WHERE RN = 1
		AND B.CustomerID = C.CustomerID
) AS A
ORDER BY C.CustomerID



