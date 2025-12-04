

-- basic unpivot

-- basic unpivot

-- let's create a base table to unpivot
IF OBJECT_ID('tempdb..#Orders') IS NOT NULL DROP TABLE #Orders;

SELECT 
    [2011] = SUM(CASE WHEN YEAR(OrderDate) = 2011 THEN TotalDue ELSE 0 END),   
    [2012] = SUM(CASE WHEN YEAR(OrderDate) = 2012 THEN TotalDue ELSE 0 END),   
    [2013] = SUM(CASE WHEN YEAR(OrderDate) = 2013 THEN TotalDue ELSE 0 END),   
    [2014] = SUM(CASE WHEN YEAR(OrderDate) = 2014 THEN TotalDue ELSE 0 END),   
    [2015] = SUM(CASE WHEN YEAR(OrderDate) = 2015 THEN TotalDue ELSE 0 END)
INTO #Orders
FROM Sales.SalesOrderHeader;


SELECT *
FROM (
    SELECT [2011], [2012], [2013], [2014], [2015]
    FROM #Orders
) AS src
UNPIVOT (
    TotalDue FOR OrderYear IN ([2011],[2012],[2013],[2014],[2015])
) AS unpvt;


SELECT ca.*
FROM (
    SELECT [2011], [2012], [2013], [2014], [2015]
    FROM #Orders
) AS src
CROSS APPLY (VALUES
    ([2011], 2011),
    ([2012], 2012),
    ([2013], 2013),
    ([2014], 2014),
    ([2015], 2015)
) AS ca(TotalDue, OrderYear)