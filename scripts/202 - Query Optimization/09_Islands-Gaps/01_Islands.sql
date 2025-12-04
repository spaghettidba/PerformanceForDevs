/*****************************************************************************
*   FileName:  01_Islands.sql
*
*   Summary:   Solutions to the islands problem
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


SELECT TOP(10000)
	 N
	,DENSE_RANK() OVER(ORDER BY N) AS theRank
	,N - DENSE_RANK() OVER(ORDER BY N) AS grp
FROM Numbers;



WITH C AS
(
	SELECT N, N - DENSE_RANK() OVER(ORDER BY N) AS grp
	FROM Numbers
)
SELECT MIN(N) AS rangestart, MAX(N) AS rangeend
FROM C
GROUP BY grp
ORDER BY rangestart;