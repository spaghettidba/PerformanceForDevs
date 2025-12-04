/*****************************************************************************
*   FileName:  05_quirky_xml_preaggregated.sql
*
*   Summary:   Solution to the subscribers problem with the "quirky xml" 
*              and preaggregation
*              Original concept by RBarry Young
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

DECLARE @monthly_joins int
DECLARE @monthly_leaves int
DECLARE @running_users int
DECLARE @current_month date
DECLARE @xchar nvarchar(max)
DECLARE @xml XML
DECLARE @now date
 
SELECT @xchar = '', @monthly_joins = 0, @monthly_leaves = 0, @current_month = NULL, @running_users = 0, @now = '20091101'
 
SELECT TOP (2147483647)
    @xchar = 
    	CASE 
    		WHEN eventDate = ISNULL(@current_month, eventDate) 
    			THEN @xchar 
    		ELSE 
    			CASE
    				WHEN @current_month < @now 
    					THEN @xchar + '<A MONTH="'+ CONVERT(char(8),ISNULL(@current_month,eventDate),112) +'" JOINS="'+ CAST(@monthly_joins AS varchar(10)) +'" LEAVES="'+ CAST(@monthly_leaves AS varchar(10)) +'" TOT="'+ CAST(@running_users AS varchar(10)) +'"/>' 
    					ELSE @xchar
    				END
    	END,
    @monthly_joins = 
    	CASE 
    		WHEN eventDate = ISNULL(@current_month,eventDate) 
    			THEN @monthly_joins + JOINS 
    		ELSE JOINS 
    	END,
    @monthly_leaves = 
    	CASE 
    		WHEN eventDate = ISNULL(@current_month,eventDate) 
    			THEN @monthly_leaves + LEAVES
    		ELSE LEAVES 
    	END,
    @running_users = @running_users + JOINS - LEAVES,
    @current_month = eventDate
FROM (
	SELECT CONVERT(char(6), DATEADD(MONTH,theMonth,0), 112) + '01' AS eventDate,
		SUM(CASE type WHEN  1 THEN Registrations END) AS JOINS,
		SUM(CASE type WHEN -1 THEN Registrations END) AS LEAVES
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
) AS Data
ORDER BY eventDate
 
IF @current_month < @now
    SELECT @xchar = @xchar + '<A MONTH="'+ CONVERT(char(8), @current_month, 112) +'" JOINS="'+ CAST(@monthly_joins AS varchar(10)) +'" LEAVES="'+ CAST(@monthly_leaves AS varchar(10)) +'" TOT="'+ CAST(@running_users AS varchar(10)) +'"/>'
SELECT @xml = CAST('<R>' + @xchar + '</R>' AS XML)
 

 
SELECT DISTINCT CONVERT(date, T.results.value('@MONTH[1]','char(6)') + '01', 112) as [month],
    T.results.value('@JOINS[1]','int') as PeopleJoined,
    T.results.value('@LEAVES[1]','int') as PeopleLeft,
    T.results.value('@TOT[1]','int') as Subscriptions
FROM @xml.nodes('/R/A') AS T(results)