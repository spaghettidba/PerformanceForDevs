/*****************************************************************************
*   FileName:  01_CreateTally.sql
*
*   Summary:   Creates a tally table and a virtual tally table with an ITVF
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

USE AdventureWorks2016;
GO

IF OBJECT_ID('Tally') IS NOT NULL
	DROP TABLE Tally;


CREATE TABLE Tally (
	n int PRIMARY KEY CLUSTERED
);



WITH TenRows AS (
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
	) AS v(n)
)
INSERT INTO Tally
SELECT TOP 100000 ROW_NUMBER() OVER(ORDER BY (SELECT NULL))
FROM TenRows AS A
CROSS JOIN TenRows AS B
CROSS JOIN TenRows AS C
CROSS JOIN TenRows AS D
CROSS JOIN TenRows AS E;

GO





IF OBJECT_ID('getTally') IS NOT NULL
	DROP FUNCTION getTally;
GO


CREATE FUNCTION getTally(@n int) 
RETURNS TABLE
WITH SCHEMABINDING
AS RETURN (
	WITH TenRows AS (
		SELECT n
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
		) AS v(n)
	)
	SELECT TOP(@n) ROW_NUMBER() OVER(ORDER BY (SELECT NULL)) AS N
	FROM TenRows AS A
	CROSS JOIN TenRows AS B
	CROSS JOIN TenRows AS C
	CROSS JOIN TenRows AS D
	CROSS JOIN TenRows AS E
	CROSS JOIN TenRows AS F
	CROSS JOIN TenRows AS G
	CROSS JOIN TenRows AS H
);
GO



SELECT *
FROM getTally(10000);

---------------------------------------------------------------------

-- NEW SYNTAX IN SQL SERVER 2022+

SELECT * FROM GENERATE_SERIES(1, 10000);