-- First rewrite of Phase 1 Query using multiple aggregations and CROSS APPLY
-- to improve SARGability and reduce scans
-- removed Cartesian product
-- removed unnecessary type conversions
-- removed unnecessary math operations
-- pushed predicates into CROSS APPLY where possible

WITH CustomerOrderStats AS (
    -- Inefficient: Multiple scans of the same table
    SELECT 
        c.CustomerID,
        c.PersonID,
        c.StoreID,
        -- Non-SARGable: Function on column in WHERE clause later
        UPPER(ISNULL(p.FirstName, '') + ' ' + ISNULL(p.LastName, '')) AS CustomerName,
        
        -- Optimization 1:
        -- Multiple aggregations together
        calculations.*,
                
        -- Subquery 5: Distinct products purchased (expensive distinct)
        -- Optimization 2: SARG-able date
        (SELECT COUNT(DISTINCT sod.ProductID)
         FROM Sales.SalesOrderHeader soh5
         INNER JOIN Sales.SalesOrderDetail sod ON soh5.SalesOrderID = sod.SalesOrderID
         WHERE soh5.CustomerID = c.CustomerID 
           AND OrderDate >= '20130101' AND OrderDate < '20140101') AS DistinctProducts2013

    FROM Sales.Customer c
    LEFT JOIN Person.Person p ON c.PersonID = p.BusinessEntityID
    CROSS APPLY (
         SELECT MAX(soh.OrderDate) AS LastOrderDate,
                AVG(CASE WHEN OrderDate >= '20130101' AND OrderDate < '20140101' THEN soh.TotalDue END) AS AvgOrderValue2013,
                SUM(CASE WHEN OrderDate >= '20130101' AND OrderDate < '20140101' THEN 1 END) AS Orders2013,
                SUM(CASE WHEN OrderDate >= '20130101' AND OrderDate < '20140101' THEN soh.TotalDue END) AS Revenue2013
         FROM Sales.SalesOrderHeader soh
         WHERE soh.CustomerID = c.CustomerID
    ) AS calculations
    -- Optimization 3: pushed predicate manually
    -- apparently makes the query worse... WHY?
    --WHERE p.FirstName LIKE '[ABC]%' -- SARG-able LIKE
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
        
       calculations.*

    FROM Production.Product p
    CROSS APPLY (
         SELECT 
            SUM(CASE WHEN OrderDate >= '20130101' AND OrderDate < '20140101' THEN sod1.OrderQty END) AS TotalQuantity2013,
            SUM(CASE WHEN OrderDate >= '20130101' AND OrderDate < '20140101' THEN sod1.LineTotal END) AS TotalRevenue2013,
            COUNT(DISTINCT CASE WHEN OrderDate >= '20120101' AND OrderDate < '20140101' THEN sod1.LineTotal END) AS UniqueCustomers2013
         FROM Sales.SalesOrderDetail sod1
         INNER JOIN Sales.SalesOrderHeader soh ON sod1.SalesOrderID = soh.SalesOrderID
         WHERE sod1.ProductID = p.ProductID
    ) AS calculations
    WHERE p.SellEndDate IS NULL  -- Current products only
)
SELECT 
    cos.CustomerID,
    cos. CustomerName,
    cos.Orders2013,
    cos.Revenue2013,
    cos.AvgOrderValue2013,
    
    DATEDIFF(DAY, cos. LastOrderDate, GETDATE()) AS DaysSinceLastOrder,
    cos. DistinctProducts2013,
    pp.ProductName,
    pp.CategoryName,
    pp.TotalQuantity2013,
    pp.TotalRevenue2013,
    pp.UniqueCustomers2013,
    
    -- efficient: Calculating rank in without subquery
    RANK() OVER (PARTITION BY cos.CustomerID ORDER BY pp.TotalRevenue2013 DESC) AS ProductRevenueRank,
    
    -- Another correlated subquery
    (SELECT TOP 1 st.Name
     FROM Sales.SalesOrderHeader soh
     INNER JOIN Sales.SalesTerritory st ON soh.TerritoryID = st.TerritoryID
     WHERE soh.CustomerID = cos.CustomerID
     GROUP BY st.Name
     ORDER BY COUNT(*) DESC) AS TopTerritory

FROM CustomerOrderStats cos
CROSS APPLY (
    SELECT *
    FROM ProductPerformance pp  -- Cartesian product removed
    WHERE EXISTS (
        SELECT *
        FROM Sales.SalesOrderHeader soh
        INNER JOIN Sales.SalesOrderDetail sod ON soh.SalesOrderID = sod.SalesOrderID
        -- introduced productperfomance from outer query
        WHERE sod.ProductID = pp.ProductID
            AND pp.ListPrice > 50  -- Unnecessary math operation removed
            AND pp.TotalQuantity2013 != '0'  -- Type conversion instead of simple comparison removed
            AND cos.CustomerId = soh.CustomerId
    )
) AS pp
WHERE 
    -- Non-SARGable predicate removed
    cos.Revenue2013 > 1000
    -- customername predicate should be moved down
    -- but it makes things slower.. WHY?
    AND cos.CustomerName LIKE '[ABC]%' -- SARG-able LIKE
ORDER BY 
    -- Ordering by calculation instead of indexed column
    -- sadly has to stay
    -- consider sorting in the application
    cos.Revenue2013 / NULLIF(cos.Orders2013, 0) DESC,
    LEN(cos.CustomerName) DESC;