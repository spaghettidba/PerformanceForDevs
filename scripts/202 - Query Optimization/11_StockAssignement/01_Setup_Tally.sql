/*****************************************************************************
*   FileName:  01_Setup_Tally.sql
*
*   Summary: Creates a tally table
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

USE AdventureWorks2012
GO

IF OBJECT_ID('Tally') IS NOT NULL
	DROP TABLE Tally;

CREATE TABLE Tally (
	n int PRIMARY KEY CLUSTERED
);

WITH TenRows AS (
	SELECT *
	FROM (VALUES(1),(2),(3),(4),(5),(6),(7),(8),(9),(10)) AS V(n)
),
ThousandRows AS (
	SELECT n = ROW_NUMBER() OVER(ORDER BY (SELECT NULL))
	FROM TenRows AS A
	CROSS JOIN TenRows AS B
	CROSS JOIN TenRows AS C
)
INSERT INTO Tally 
SELECT *
FROM ThousandRows;


