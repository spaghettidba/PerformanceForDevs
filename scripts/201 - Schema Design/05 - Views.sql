USE AdventureWorks2016
GO

SELECT *
FROM [HumanResources].[vEmployee] 
WHERE BusinessEntityID = 219;

-- Can update a single table
UPDATE [HumanResources].[vEmployee] 
SET Title = 'Mr.'
WHERE BusinessEntityID = 219;


-- No updating multiple tables
UPDATE [HumanResources].[vEmployee] 
SET Title = 'Mr.', PhoneNumber = '328939283'
WHERE BusinessEntityID = 219;