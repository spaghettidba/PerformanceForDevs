-- Complex AdventureWorks Query with Multiple Performance Issues
-- This query analyzes sales performance, customer behavior, and product trends
-- It contains multiple anti-patterns for demonstration purposes

WITH CustomerOrderStats AS (
    -- Inefficient: Multiple scans of the same table
    SELECT 
        c.CustomerID,
        c.PersonID,
        c.StoreID,
        -- Non-SARGable: Function on column in WHERE clause later
        UPPER(ISNULL(p.FirstName, '') + ' ' + ISNULL(p.LastName, '')) AS CustomerName,
        
        -- Subquery 1: Total orders (could be aggregated together)
        (SELECT COUNT(*) 
         FROM Sales.SalesOrderHeader soh1 
         WHERE soh1.CustomerID = c.CustomerID 
           AND YEAR(soh1.OrderDate) = 2013) AS Orders2013,
        
        -- Subquery 2: Total revenue (scanning same table again)
        (SELECT SUM(soh2.TotalDue) 
         FROM Sales.SalesOrderHeader soh2 
         WHERE soh2.CustomerID = c. CustomerID 
           AND YEAR(soh2.OrderDate) = 2013) AS Revenue2013,
        
        -- Subquery 3: Average order value (another scan)
        (SELECT AVG(soh3.TotalDue) 
         FROM Sales. SalesOrderHeader soh3 
         WHERE soh3.CustomerID = c.CustomerID 
           AND YEAR(soh3.OrderDate) = 2013) AS AvgOrderValue2013,
        
        -- Subquery 4: Last order date (yet another scan)
        (SELECT MAX(soh4.OrderDate) 
         FROM Sales.SalesOrderHeader soh4 
         WHERE soh4.CustomerID = c.CustomerID) AS LastOrderDate,
        
        -- Subquery 5: Distinct products purchased (expensive distinct)
        (SELECT COUNT(DISTINCT sod.ProductID)
         FROM Sales.SalesOrderHeader soh5
         INNER JOIN Sales.SalesOrderDetail sod ON soh5.SalesOrderID = sod.SalesOrderID
         WHERE soh5.CustomerID = c.CustomerID 
           AND DATEPART(YEAR, soh5.OrderDate) = 2013) AS DistinctProducts2013

    FROM Sales.Customer c
    LEFT JOIN Person.Person p ON c.PersonID = p.BusinessEntityID
),
ProductPerformance AS (
    -- Another set of inefficient aggregations
    SELECT 
        p.ProductID,
        p. Name AS ProductName,
        -- Non-SARGable: Math operation on column
        p.ListPrice * 1.0 AS ListPrice,
        
        -- Correlated subquery for each product (inefficient)
        (SELECT TOP 1 pc.Name 
         FROM Production. ProductSubcategory ps
         INNER JOIN Production.ProductCategory pc ON ps.ProductCategoryID = pc.ProductCategoryID
         WHERE ps.ProductSubcategoryID = p.ProductSubcategoryID) AS CategoryName,
        
        -- Multiple aggregations that could be combined
        (SELECT SUM(sod1.OrderQty)
         FROM Sales.SalesOrderDetail sod1
         INNER JOIN Sales.SalesOrderHeader soh ON sod1.SalesOrderID = soh.SalesOrderID
         WHERE sod1.ProductID = p.ProductID
           -- Non-SARGable: Function wrapping column
           AND CONVERT(VARCHAR(10), soh. OrderDate, 120) LIKE '2013%') AS TotalQuantity2013,
        
        (SELECT SUM(sod2.LineTotal)
         FROM Sales.SalesOrderDetail sod2
         INNER JOIN Sales.SalesOrderHeader soh ON sod2. SalesOrderID = soh. SalesOrderID
         WHERE sod2.ProductID = p. ProductID
           -- Non-SARGable: YEAR function
           AND YEAR(soh.OrderDate) = 2013) AS TotalRevenue2013,
        
        (SELECT COUNT(DISTINCT soh. CustomerID)
         FROM Sales.SalesOrderDetail sod3
         INNER JOIN Sales.SalesOrderHeader soh ON sod3.SalesOrderID = soh.SalesOrderID
         WHERE sod3. ProductID = p.ProductID
           -- Non-SARGable: Date calculation
           AND soh.OrderDate >= DATEADD(YEAR, -2, '2014-01-01')
           AND soh.OrderDate < '2014-01-01') AS UniqueCustomers2013

    FROM Production.Product p
    WHERE p.SellEndDate IS NULL  -- Current products only
)
SELECT 
    cos.CustomerID,
    cos. CustomerName,
    cos.Orders2013,
    cos.Revenue2013,
    cos.AvgOrderValue2013,
    -- Non-SARGable: Function on column in WHERE
    DATEDIFF(DAY, cos. LastOrderDate, GETDATE()) AS DaysSinceLastOrder,
    cos. DistinctProducts2013,
    pp.ProductName,
    pp.CategoryName,
    pp.TotalQuantity2013,
    pp.TotalRevenue2013,
    pp.UniqueCustomers2013,
    
    -- Inefficient: Calculating rank in SELECT instead of using window function properly
    (SELECT COUNT(*) + 1
     FROM CustomerOrderStats cos2
     WHERE cos2. Revenue2013 > cos.Revenue2013) AS CustomerRevenueRank,
    
    -- Another correlated subquery
    (SELECT TOP 1 st.Name
     FROM Sales.SalesOrderHeader soh
     INNER JOIN Sales.SalesTerritory st ON soh.TerritoryID = st.TerritoryID
     WHERE soh.CustomerID = cos.CustomerID
     GROUP BY st.Name
     ORDER BY COUNT(*) DESC) AS TopTerritory

FROM CustomerOrderStats cos
CROSS JOIN ProductPerformance pp  -- Cartesian product!  Should be filtered
WHERE 
    -- Non-SARGable predicates
    ISNULL(cos.Revenue2013, 0) > 1000
    AND SUBSTRING(cos.CustomerName, 1, 1) IN ('A', 'B', 'C')
    AND pp.ListPrice + 0 > 50  -- Unnecessary math operation
    AND CAST(pp.TotalQuantity2013 AS VARCHAR(20)) != '0'  -- Type conversion instead of simple comparison
    AND cos.CustomerID IN (
        -- Expensive IN clause with subquery
        SELECT soh.CustomerID
        FROM Sales.SalesOrderHeader soh
        INNER JOIN Sales.SalesOrderDetail sod ON soh.SalesOrderID = sod.SalesOrderID
        WHERE sod. ProductID = pp.ProductID
    )
ORDER BY 
    -- Ordering by calculation instead of indexed column
    cos.Revenue2013 / NULLIF(cos.Orders2013, 0) DESC,
    LEN(cos.CustomerName) DESC;