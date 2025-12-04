

SET STATISTICS TIME ON;


-- Fast!
-- Show estimated plan
-- Show actual plan
SELECT sd.UnitPrice, dbo.ufnGetProductListPrice(sd.ProductID, sh.OrderDate) AS ListPrice
FROM Sales.SalesOrderDetail AS sd
INNER JOIN Sales.SalesOrderHeader AS sh
	ON sd.SalesOrderID = sh.SalesOrderID
GO



ALTER DATABASE CURRENT SET COMPATIBILITY_LEVEL = 130;


-- Slow!
-- Show estimated plan
-- Show actual plan
SELECT sd.UnitPrice, dbo.ufnGetProductListPrice(sd.ProductID, sh.OrderDate) AS ListPrice
FROM Sales.SalesOrderDetail AS sd
INNER JOIN Sales.SalesOrderHeader AS sh
	ON sd.SalesOrderID = sh.SalesOrderID
GO


-- Restore compat level
ALTER DATABASE CURRENT SET COMPATIBILITY_LEVEL = 150;
