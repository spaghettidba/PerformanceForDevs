USE AdventureWorks2016;
GO

ALTER INDEX [PK_SalesOrderHeader_SalesOrderID] ON [Sales].[SalesOrderHeader]
REBUILD WITH (DATA_COMPRESSION = ROW)



ALTER INDEX [PK_SalesOrderHeader_SalesOrderID] ON [Sales].[SalesOrderHeader]
REBUILD WITH (DATA_COMPRESSION = PAGE)