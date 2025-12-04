/*****************************************************************************
*   FileName:  01_10_ways_to_count_to_10.sql
*
*   Summary: Demonstrates 10 ways to produce ten rows of integer values 
*            ranging from 1 to 10
*
******************************************************************************
*   Copyright (C) 2014 Gianluca Sartori - sqlconsulting.it
*   All rights reserved. 
*
*   For more scripts and sample code, check out 
*      http://spaghettidba.com
*
*   You may alter this code for your own *non-commercial* purposes. You may
*   republish altered code as long as you include this copyright and give 
*	due credit. 
*
*
*   THIS CODE AND INFORMATION ARE PROVIDED "AS IS" WITHOUT WARRANTY OF 
*   ANY KIND, EITHER EXPRESSED OR IMPLIED, INCLUDING BUT NOT LIMITED 
*   TO THE IMPLIED WARRANTIES OF MERCHANTABILITY AND/OR FITNESS FOR A
*   PARTICULAR PURPOSE. 
*
******************************************************************************/

USE SQLC2014
GO


-- Method 1: UNION ALL
SELECT 1 AS n
UNION ALL
SELECT 2
UNION ALL
SELECT 3
UNION ALL
SELECT 4
UNION ALL
SELECT 5
UNION ALL
SELECT 6
UNION ALL
SELECT 7
UNION ALL
SELECT 8
UNION ALL
SELECT 9
UNION ALL
SELECT 10;




-- Method 2: VALUES() 
SELECT *
FROM (
	VALUES 
	(1),
	(2),
	(3),
	(4),
	(5),
	(6),
	(7),
	(8),
	(9),
	(10)
) AS v(n);




-- Method 3: FROM spt_values


SELECT number AS n
FROM master.dbo.spt_values
WHERE number BETWEEN 1 AND 10
	AND type = 'P';



-- Method 4: FROM system table

SELECT TOP(10) ROW_NUMBER() OVER(ORDER BY (SELECT NULL)) AS n
FROM sys.all_columns;




-- Method 5: UNPIVOT
SELECT n
FROM (
	VALUES(1,2,3,4,5,6,7,8,9,10)
) AS v(a,b,c,d,e,f,g,h,i,j)
UNPIVOT (n FOR col IN (a,b,c,d,e,f,g,h,i,j)) AS u;



-- Method 6: XQUERY

SELECT node.value('(ID/text())[1]','bigint') AS n
FROM (
	SELECT CONVERT(xml,'').query('
		for $i in (1,2,3,4,5,6,7,8,9,10) 
			return <A><ID>{ $i }</ID></A>
	') TYPE) AS xmldata(list)
CROSS APPLY list.nodes('A') AS rows(node)



-- Method 7: Recursive CTE

WITH TenRows AS (
	SELECT 1 AS n
	UNION ALL
	SELECT n + 1
	FROM TenRows
)
SELECT TOP (10) *
FROM TenRows;



-- Method 8: CLR procedure 

USE SQLC2014
GO

EXEC sp_configure 'advanced',1;
RECONFIGURE WITH OVERRIDE;
GO


EXEC sp_configure 'clr enabled',1;
RECONFIGURE WITH OVERRIDE;
GO



EXEC CountTo 10
GO




-- Method 9: WHILE LOOP

DECLARE @numbers TABLE (n int);
DECLARE @n int = 1;

WHILE @n <= 10
BEGIN
	INSERT INTO @numbers VALUES(@n)
	SET @n += 1
END

SELECT *
FROM @numbers;

GO




-- Method 10: Tally Table

SELECT TOP(10) *
FROM Tally
ORDER BY n