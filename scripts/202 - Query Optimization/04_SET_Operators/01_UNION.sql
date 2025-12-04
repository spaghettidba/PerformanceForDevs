-- only distinct rows from both queries are returned
SELECT TerritoryID FROM Sales.SalesPerson
UNION
SELECT TerritoryID FROM Sales.Customer;



-- all rows from both queries are returned
SELECT TerritoryID FROM Sales.SalesPerson
UNION ALL
SELECT TerritoryID FROM Sales.Customer;



-- performance considerations: UNION requires a sort to remove duplicates
-- while UNION ALL simply appends the results together
-- show execution plans for both queries above to compare

-- 99% of the time, when you write UNION, you actually want UNION ALL