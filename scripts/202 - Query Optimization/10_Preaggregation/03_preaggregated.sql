/*****************************************************************************
*   FileName:  03_preaggregated.sql
*
*   Summary:   Solution to the subscribers problem with preaggregation
*              Original credit to Peter Larsson (swePeso)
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

SET STATISTICS IO ON;
SET STATISTICS TIME ON;



WITH regs AS (
	SELECT CAST(DATEADD(MONTH,theMonth,0) AS date) AS theMonth,
		SUM(CASE type WHEN  1 THEN Registrations END) AS PeopleJoined,
		SUM(CASE type WHEN -1 THEN Registrations END) AS PeopleLeft
	FROM (
		SELECT DATEDIFF(MONTH, 0, DateJoined) AS DateJoined
			,DATEDIFF(MONTH, 0, DateLeft) AS DateLeft
			,COUNT(*) AS Registrations
		FROM dbo.Registrations
		GROUP BY DATEDIFF(MONTH, 0, DateJoined)
			,DATEDIFF(MONTH, 0, DateLeft)
	) AS d
	CROSS APPLY (
		VALUES (DateJoined, 1), 
			   (DateLeft, -1)
	) AS months(theMonth,type)
	GROUP BY theMonth
	HAVING SUM(CASE type WHEN 1 THEN 1 END) > 0
)
SELECT *,
	Subscribers = SUM(PeopleJoined - PeopleLeft) 
		OVER(ORDER BY TheMonth ROWS UNBOUNDED PRECEDING) 
FROM regs