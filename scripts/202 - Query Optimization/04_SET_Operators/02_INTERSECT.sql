

-- distinct rows which appear in all sets
SELECT TerritoryID FROM Sales.SalesPerson
INTERSECT
SELECT TerritoryID FROM Sales.Customer


-- also works with multiple tables
SELECT TerritoryID FROM Sales.SalesPerson
INTERSECT
SELECT TerritoryID FROM Sales.Customer
INTERSECT
SELECT TerritoryID FROM Sales.SalesTerritory

