/*****************************************************************************
*   FileName:  02_Gaps.sql
*
*   Summary:   Solutions to the gaps problem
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

SET STATISTICS TIME ON;
SET STATISTICS IO ON;

-- Get gaps with subqueries
-- Itzik Ben-Gan's solution

SELECT 
	rangestart = N + 1 , 
	rangeend = (
		SELECT MIN(B.N)
		FROM Numbers AS B
		WHERE B.N > A.N
	) - 1
FROM Numbers AS A
WHERE NOT EXISTS (
		SELECT *
		FROM Numbers AS B
		WHERE B.N = A.N + 1
	)
	AND N < (SELECT MAX(N) FROM Numbers);




-- Get gaps with LEAD: slow

WITH RankedRows AS (
	SELECT N, LEAD(N) OVER (ORDER BY N) AS Next_N
	FROM Numbers 
)
SELECT 
	 rangestart = N + 1
	,rangeend = Next_N - 1
FROM RankedRows
WHERE Next_N - N > 1;



-- Dwain Camps solution: fast!

WITH Islands AS
(
    SELECT 
		rangestart = MIN(N) - 1, 
		rangeend = MAX(N) + 1
    FROM (
        SELECT 
			 N
            ,RN = N - ROW_NUMBER() OVER (ORDER BY N)
        FROM Numbers
	) AS a
    GROUP BY RN
	-- ORDER BY rangestart
)
SELECT rangestart = MIN(N), rangeend = MAX(N)
FROM (
    SELECT 
		 N
        ,M = ROW_NUMBER() OVER (ORDER BY N)/2
    FROM Islands
    CROSS APPLY (VALUES (rangestart),(rangeend)) a(N)
) AS a
GROUP BY M
HAVING COUNT(*) = 2
ORDER BY rangestart;

