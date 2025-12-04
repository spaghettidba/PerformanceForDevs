/*****************************************************************************
*   FileName:  03_StringSequences.sql
*
*   Summary:   Creates a table with string sequences of A-Z characters mixed
*              with non alphabetic chars.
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


IF OBJECT_ID('StringSequences','U') IS NOT NULL BEGIN
	DROP TABLE StringSequences
END
GO

CREATE TABLE StringSequences(
	ID INT IDENTITY,
	String VARCHAR(4000)
)
GO

INSERT INTO StringSequences(String)
SELECT 'ASDFKIJKLMNAXDBABCIJKPPSRNK' UNION ALL
SELECT 'XYZABCPPCKLMIDB *)(3 xxABC' UNION ALL
SELECT 'ASDF;LKJQWERPOIUNMLKSTUVABC' 

SELECT * FROM StringSequences
GO
