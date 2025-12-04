USE master;
GO

-- Server collation
SELECT SERVERPROPERTY('Collation');

-- Database collation
SELECT DATABASEPROPERTYEX('master','Collation');

-- Column collation
SELECT 
	OBJECT_NAME(object_id) AS table_name, 
	name,
	collation_name
FROM sys.columns;

-- All supported collations
SELECT *
FROM sys.fn_helpcollations();



-- Create a test table
CREATE TABLE #test (
	-- case insensitive
	col1 nvarchar(100) COLLATE SQL_Latin1_General_CP1_CI_AS,
	-- case sensitive
	col2 nvarchar(100) COLLATE SQL_Latin1_General_CP1_CS_AS
)

-- Same value in both columns
INSERT INTO #test VALUES ('Test', 'Test');

-- Returns rows
SELECT * FROM #test WHERE col1 = 'test';
-- Does not return rows
SELECT * FROM #test WHERE col2 = 'test';

-- Collation conflict
SELECT * FROM #test WHERE col1 = col2;

-- Fix collation conflict
SELECT * FROM #test WHERE col1 COLLATE DATABASE_DEFAULT = col2;

