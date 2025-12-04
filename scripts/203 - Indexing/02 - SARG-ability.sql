-------------------------------------------------------------------------------------
-- SARG-ability examples: making predicates SARG-able
-------------------------------------------------------------------------------------

--------- Example 1 ------------

CREATE INDEX IX_SellStartDate ON Production.Product(SellStartDate)

SELECT SellStartDate
FROM Production.Product
WHERE YEAR(SellStartDate) = 2008

SELECT SellStartDate
FROM Production.Product
WHERE SellStartDate >= '20080101' AND SellStartDate <  '20090101'


--------- Example 2 ------------

CREATE INDEX IX_ProductLine ON Production.Product(ProductLine)

SELECT ProductLine
FROM Production.Product
WHERE ISNULL(ProductLine,'M') = 'M'

SELECT ProductLine
FROM Production.Product
WHERE ProductLine = 'M' OR ProductLine IS NULL

--------- Example 3 ------------

SELECT ProductNumber
FROM Production.Product
WHERE LEFT(ProductNumber,2) = 'BK'


SELECT ProductNumber
FROM Production.Product
WHERE ProductNumber LIKE 'BK%'




-------------------------------------------------------------------------------------
-- SARG-ability examples: implicit conversion vs SARG-able predicates
-------------------------------------------------------------------------------------

IF OBJECT_ID('SalesOrderDetailCopy') IS NOT NULL DROP TABLE SalesOrderDetailCopy;

SELECT SalesOrderID, 
	SalesOrderDetailID, 
	CAST(CarrierTrackingNumber AS varchar(25)) AS CarrierTrackingNumber,
	OrderQty, 
	ProductID, 
	SpecialOfferID, 
	UnitPrice, 
	UnitPriceDiscount, 
	LineTotal, 
	rowguid, 
	ModifiedDate
INTO Sales.SalesOrderDetailCopy
FROM Sales.SalesOrderDetail;


CREATE INDEX IX_CarrierTrackingNumber ON Sales.SalesOrderDetailCopy(CarrierTrackingNumber);


-- show execution plan: seek
SELECT CarrierTrackingNumber 
FROM Sales.SalesOrderDetailCopy 
WHERE CarrierTrackingNumber = '8924-465B-BE';



-- show execution plan: scan
-- there is a warning
SELECT CarrierTrackingNumber 
FROM Sales.SalesOrderDetailCopy 
WHERE CarrierTrackingNumber = N'8924-465B-BE';

