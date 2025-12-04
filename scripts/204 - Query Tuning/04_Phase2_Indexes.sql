-- ============================================
-- INDEXES FOR PERFORMANCE TUNING DEMONSTRATION
-- ============================================

-- 1. PRIMARY SCAN REDUCTION - Address the multiple scans of SalesOrderHeader
-- This covering index helps all 5 subqueries in CustomerOrderStats CTE
CREATE NONCLUSTERED INDEX IX_SalesOrderHeader_CustomerID_OrderDate_Covering
ON Sales.SalesOrderHeader (CustomerID, OrderDate)
INCLUDE (TotalDue, SalesOrderID)
WITH (FILLFACTOR = 90);

-- 2. DATE RANGE OPTIMIZATION - Replace non-SARGable YEAR() function
-- Create filtered index for 2013 data specifically (if this is a common query pattern)
CREATE NONCLUSTERED INDEX IX_SalesOrderHeader_2013_Filtered
ON Sales.SalesOrderHeader (CustomerID, OrderDate)
INCLUDE (TotalDue, TerritoryID)
WHERE OrderDate >= '2013-01-01' AND OrderDate < '2014-01-01'
WITH (FILLFACTOR = 100);

-- 3. PRODUCT AGGREGATION OPTIMIZATION
CREATE NONCLUSTERED INDEX IX_SalesOrderDetail_ProductID_Covering
ON Sales.SalesOrderDetail (ProductID, SalesOrderID)
INCLUDE (OrderQty, LineTotal)
WITH (FILLFACTOR = 90);

-- 4. DISTINCT PRODUCTS CALCULATION
-- Helps the join between SalesOrderHeader and SalesOrderDetail
CREATE NONCLUSTERED INDEX IX_SalesOrderDetail_SalesOrderID_ProductID
ON Sales.SalesOrderDetail (SalesOrderID, ProductID)
WITH (FILLFACTOR = 90);

-- 5. CUSTOMER NAME LOOKUP OPTIMIZATION
-- For the CustomerName construction and filtering
CREATE NONCLUSTERED INDEX IX_Person_BusinessEntityID_Names
ON Person.Person (BusinessEntityID)
INCLUDE (FirstName, LastName)
WITH (FILLFACTOR = 90);

-- 6. PRODUCT CATEGORY LOOKUP
-- For the category name subquery
CREATE NONCLUSTERED INDEX IX_Product_SubcategoryID_Active
ON Production.Product (ProductSubcategoryID)
INCLUDE (ProductID, Name, ListPrice)
WHERE SellEndDate IS NULL  -- Filtered index for active products
WITH (FILLFACTOR = 90);

-- 7. TERRITORY LOOKUP OPTIMIZATION
CREATE NONCLUSTERED INDEX IX_SalesOrderHeader_CustomerID_TerritoryID
ON Sales.SalesOrderHeader (CustomerID, TerritoryID)
WITH (FILLFACTOR = 90);

-- ============================================
-- COMPUTED COLUMNS FOR NON-SARGABLE PREDICATES
-- ============================================

-- 8. Add computed column for year to make it indexable
ALTER TABLE Sales.SalesOrderHeader
ADD OrderYear AS YEAR(OrderDate) PERSISTED;

CREATE NONCLUSTERED INDEX IX_SalesOrderHeader_OrderYear_CustomerID
ON Sales.SalesOrderHeader (OrderYear, CustomerID)
INCLUDE (TotalDue, SalesOrderID, TerritoryID)
WITH (FILLFACTOR = 90);

-- 9. For the customer name first letter filtering
ALTER TABLE Person.Person
ADD FirstLetterLastName AS SUBSTRING(LastName, 1, 1) PERSISTED;

CREATE NONCLUSTERED INDEX IX_Person_FirstLetter
ON Person.Person (FirstLetterLastName, BusinessEntityID)
INCLUDE (FirstName, LastName)
WITH (FILLFACTOR = 90);

-- ============================================
-- INDEXED VIEW FOR COMPLEX AGGREGATIONS
-- ============================================

-- 10. Create an indexed view for customer order statistics
CREATE VIEW Sales.vw_CustomerOrderStats_2013
WITH SCHEMABINDING
AS
SELECT 
    soh.CustomerID,
    COUNT_BIG(*) as OrderCount,
    SUM(ISNULL(soh.TotalDue, 0)) as TotalRevenue,
    COUNT_BIG(DISTINCT sod.ProductID) as DistinctProductCount
FROM Sales.SalesOrderHeader soh
INNER JOIN Sales.SalesOrderDetail sod ON soh.SalesOrderID = sod.SalesOrderID
WHERE soh.OrderDate >= CONVERT(datetime, '2013-01-01', 120) 
  AND soh.OrderDate < CONVERT(datetime, '2014-01-01', 120)
GROUP BY soh.CustomerID;

CREATE UNIQUE CLUSTERED INDEX IX_vw_CustomerOrderStats_2013
ON Sales.vw_CustomerOrderStats_2013 (CustomerID);

-- ============================================
-- ADDITIONAL OPTIMIZATION STRATEGIES
-- ============================================

-- 11. Statistics update for better cardinality estimates
UPDATE STATISTICS Sales.SalesOrderHeader WITH FULLSCAN;
UPDATE STATISTICS Sales.SalesOrderDetail WITH FULLSCAN;
UPDATE STATISTICS Production.Product WITH FULLSCAN;
UPDATE STATISTICS Sales.Customer WITH FULLSCAN;

-- 12. Consider columnstore index for analytical queries (SQL Server 2012+)
-- This would be excellent for aggregation-heavy queries
CREATE NONCLUSTERED COLUMNSTORE INDEX IX_SalesOrderDetail_ColumnStore
ON Sales.SalesOrderDetail (ProductID, SalesOrderID, OrderQty, LineTotal);