/*****************************************************************************
*   FileName:  01_DelimitedSplit8K.sql
*
*   Summary:   String split function. Original credit to Jeff Moden
*              http://www.sqlservercentral.com/articles/Tally+Table/72993/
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


IF OBJECT_ID('DelimitedSplit8K') IS NOT NULL
	DROP FUNCTION DelimitedSplit8K;
GO

/*
 * Original code witten by Jeff Moden
 * http://www.sqlservercentral.com/articles/Tally+Table/72993/
 */
CREATE FUNCTION [dbo].[DelimitedSplit8K]
        (@pString VARCHAR(8000), @pDelimiter CHAR(1))
RETURNS TABLE WITH SCHEMABINDING AS
RETURN
	WITH cteTally(N) AS (
		SELECT N
		FROM dbo.getTally(ISNULL(DATALENGTH(@pString),0))
	),
	cteStart(N1) AS (--==== This returns N+1 (starting position of each "element" just once for each delimiter)
        SELECT 1 
		UNION ALL
        SELECT t.N+1 
		FROM cteTally t 
		WHERE SUBSTRING(@pString,t.N,1) = @pDelimiter
	),
	cteLen(N1,L1) AS(--==== Return start and length (for use in substring)
		SELECT s.N1,
			ISNULL(NULLIF(CHARINDEX(@pDelimiter,@pString,s.N1),0)-s.N1,8000)
		FROM cteStart s
	)
	--===== Do the actual split. The ISNULL/NULLIF combo handles the length for the final element when no delimiter is found.
	SELECT ItemNumber = ROW_NUMBER() OVER(ORDER BY l.N1),
        Item = SUBSTRING(@pString, l.N1, l.L1)
	FROM cteLen l
;
GO





WITH SampleData AS (
	SELECT *
	FROM (
		VALUES
			(1,'String1,String2,String3,String4,String5,String6,String7'),
			(2,'String1,String2,String3,String4,String5,String6,String7'),
			(3,'String1,String2,String3,String4,String5,String6,String7'),
			(4,'String1,String2,String3,String4,String5,String6,String7'),
			(5,'String1,String2,String3,String4,String5,String6,String7'),
			(6,'String1,String2,String3,String4,String5,String6,String7')
	) AS v(id,string)
)
SELECT *
FROM SampleData
CROSS APPLY DelimitedSplit8K(string, ',')
ORDER BY id, ItemNumber;




-- Since SQL Server 2016 we also have STRING_SPLIT
WITH SampleData AS (
	SELECT *
	FROM (
		VALUES
			(1,'String1,String2,String3,String4,String5,String6,String7'),
			(2,'String1,String2,String3,String4,String5,String6,String7'),
			(3,'String1,String2,String3,String4,String5,String6,String7'),
			(4,'String1,String2,String3,String4,String5,String6,String7'),
			(5,'String1,String2,String3,String4,String5,String6,String7'),
			(6,'String1,String2,String3,String4,String5,String6,String7')
	) AS v(id,string)
)
SELECT *
FROM SampleData
CROSS APPLY STRING_SPLIT(SampleData.string, ',')