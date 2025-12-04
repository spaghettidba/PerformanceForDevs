/*****************************************************************************
*   FileName:  04_quirky_xml.sql
*
*   Summary:   Solution to the subscribers problem with the "quirky xml" 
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

DECLARE @monthly_joins int
DECLARE @monthly_leaves int
DECLARE @running_users int
DECLARE @current_month date
DECLARE @xchar nvarchar(max)
DECLARE @xml XML
DECLARE @now date
 
SELECT @xchar = '', @monthly_joins = 0, @monthly_leaves = 0, @current_month = NULL, @running_users = 0, @now = '20091101'
 
SELECT 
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
    	SELECT CAST(CONVERT(char(6), DateJoined, 112) + '01' AS DATE) AS eventDate, JOINS = 1, LEAVES = 0
    	FROM registrations
    	UNION ALL
    	SELECT CAST(CONVERT(char(6), DateLeft, 112) + '01' AS DATE) AS eventDate, JOINS = 0, LEAVES = CASE WHEN DateLeft IS NOT NULL THEN 1 ELSE 0 END
    	FROM registrations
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