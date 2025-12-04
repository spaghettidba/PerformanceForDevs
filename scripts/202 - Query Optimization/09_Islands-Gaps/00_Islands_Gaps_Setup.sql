/*****************************************************************************
*   FileName:  00_Islands_Gaps_Setup.sql
*
*   Summary:   Setup a numbers table with some random gaps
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

USE INSIDESQL2016;
GO

IF OBJECT_ID('Numbers') IS NOT NULL
	DROP TABLE Numbers;


CREATE TABLE Numbers (
	N int PRIMARY KEY
);

-- Insert all numbers between 1 and 10 million
INSERT INTO Numbers
SELECT TOP(10000000) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS N
FROM Tally AS T
CROSS JOIN Tally AS T1;

-- Delete some rows
-- Don't say "random" rows or Dejan Sarka will hunt you down and kill you :-)
WITH SomeRows AS (
	SELECT TOP(999) *
	FROM Numbers
	ORDER BY CHECKSUM(NEWID())
)
DELETE TOP(1000) 
FROM SomeRows;


DELETE 
FROM Numbers
WHERE N = 9;

-- We have some "holes" in the table
SELECT *
FROM Numbers;