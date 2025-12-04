 -- basic pivot

SELECT *
FROM (
	SELECT YEAR(OrderDate) AS OrderYear, TotalDue
	FROM Sales.SalesOrderHeader
) AS src
PIVOT (
	SUM(TotalDue)
	FOR OrderYear IN ([2011],[2012],[2013],[2014],[2015])
) AS p;

----------------------------------------------------------------

-- cross tabulation without PIVOT
-- beautiful but verbose
-- allows multiple complex aggregations

SELECT 
    [2011] = SUM(CASE WHEN YEAR(OrderDate) = 2011 THEN TotalDue ELSE 0 END),   
    [2012] = SUM(CASE WHEN YEAR(OrderDate) = 2012 THEN TotalDue ELSE 0 END),   
    [2013] = SUM(CASE WHEN YEAR(OrderDate) = 2013 THEN TotalDue ELSE 0 END),   
    [2014] = SUM(CASE WHEN YEAR(OrderDate) = 2014 THEN TotalDue ELSE 0 END),   
    [2015] = SUM(CASE WHEN YEAR(OrderDate) = 2015 THEN TotalDue ELSE 0 END)
FROM Sales.SalesOrderHeader





----------------------------------------------------------------

-- dynamic pivot via dynamic SQL
DECLARE @cols AS NVARCHAR(MAX),
        @query AS NVARCHAR(MAX);

-- get distinct years to build the column list
SELECT @cols = STRING_AGG(OrderYears, ',')
FROM (
    SELECT DISTINCT QUOTENAME(YEAR(OrderDate)) AS OrderYears
    FROM Sales.SalesOrderHeader
) AS o;

-- build the dynamic query
SET @query = '
SELECT * FROM (
    SELECT YEAR(OrderDate) AS OrderYear, TotalDue
    FROM Sales.SalesOrderHeader
) AS src
PIVOT (
	SUM(TotalDue)
	FOR OrderYear IN (' + @cols + ')
) AS p;';
-- execute the dynamic query
EXEC sp_executesql @query;