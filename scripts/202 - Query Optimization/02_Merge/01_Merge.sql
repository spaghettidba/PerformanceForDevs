-- Don't run the whole script
RETURN;
-- Populate a table with orders by month

IF OBJECT_ID('tempdb..#OrderStats') IS NOT NULL DROP TABLE #OrderStats;

CREATE TABLE #OrderStats (
	OrderYear int,
	OrderMonth int,
	CountOrders int,
	TotalOrderQty int,
	LastUpdate datetime,
	IsDeleted bit NOT NULL DEFAULT 0
)

-- The target table is initially empty: let's fill it with data

INSERT INTO #OrderStats
SELECT 
	YEAR(SH.OrderDate) AS OrderYear,
	MONTH(SH.OrderDate) AS OrderMonth,
	COUNT(DISTINCT SH.SalesOrderID) AS CountOrders,
	SUM(SD.OrderQty) AS TotalOrderQty,
	DATEADD(day,-1,GETDATE()) AS LastUpdate, -- Yesterday
	0 AS IsDeleted
FROM Sales.SalesOrderDetail AS SD
INNER JOIN Sales.SalesOrderHeader AS SH
	ON SH.SalesOrderID = SD.SalesOrderID
GROUP BY 
	YEAR(SH.OrderDate),
	MONTH(SH.OrderDate);

-- Let's have a look inside the table
SELECT * FROM #OrderStats;


-- Create a staging table to update from the source
IF OBJECT_ID('tempdb..#Staging') IS NOT NULL DROP TABLE #Staging;

CREATE TABLE #Staging (
	OrderYear int,
	OrderMonth int,
	CountOrders int,
	TotalOrderQty int
)


-- Copy all stats in staging to have something to work on
INSERT INTO #Staging 
SELECT OrderYear, OrderMonth, CountOrders, TotalOrderQty
FROM #OrderStats;

-- Delete three random rows
WITH RandomRows AS (
	SELECT TOP(3) *
	FROM #Staging
	ORDER BY CHECKSUM(NEWID())
)
DELETE FROM RandomRows;

-- Insert some new rows
INSERT INTO #Staging 
VALUES 
	(2025, 1, 15, 1234),
	(2025, 2, 15, 1234),
	(2025, 3, 15, 1234),
	(2025, 4, 15, 1234),
	(2025, 5, 15, 1234);

-- Update some random rows
WITH RandomRows AS (
	SELECT TOP(3) *
	FROM #Staging
	ORDER BY CHECKSUM(NEWID())
)
UPDATE RandomRows
SET CountOrders = 15, TotalOrderQty = 1234;


-- Insert and update in one go
MERGE INTO #OrderStats AS dest
USING #Staging AS src
	ON src.OrderYear = dest.OrderYear
	AND src.OrderMonth = dest.OrderMonth

-- rows only in the source:
-- add to the destination
WHEN NOT MATCHED THEN
	INSERT (
		OrderYear,
		OrderMonth,
		CountOrders,
		TotalOrderQty,
		LastUpdate,
		IsDeleted
	)
	VALUES (
		src.OrderYear,
		src.OrderMonth,
		src.CountOrders,
		src.TotalOrderQty,
		GETDATE(),
		0
	)

-- rows in both source and destination: update
WHEN MATCHED 
		AND (
			src.CountOrders <> dest.CountOrders
			OR src.TotalOrderQty <> dest.TotalOrderQty
		)
	THEN UPDATE 
		SET dest.CountOrders = src.CountOrders,
			dest.TotalOrderQty = src.TotalOrderQty,
			dest.LastUpdate = GETDATE()

-- rows in the destination but not in the source:
-- mark as soft deleted
WHEN NOT MATCHED BY SOURCE
	THEN UPDATE 
		SET dest.LastUpdate = GETDATE(),
			IsDeleted = 1
OUTPUT INSERTED.*, $ACTION;


--SELECT *
--FROM #OrderStats
--WHERE LastUpdate > DATEADD(day,-1,GETDATE())