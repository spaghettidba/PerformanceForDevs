/*****************************************************************************
*   FileName:  02_Top.sql
*
*   Summary:   Demonstrates the use of the APPLY operator combined with VALUES
*              to produce the same results as UNPIVOT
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
USE SQLC2014;
GO

SET STATISTICS TIME ON;

SELECT TOP(1000) *
FROM Registrations;



-- Soluzione "classica" con UNPIVOT

SELECT TOP(1000) 
	 Registration_ID
	,FirstName
	,LastName
	,event_date
	,event_type
FROM registrations
UNPIVOT (
	event_date 
	FOR event_type IN (DateJoined, DateLeft)
) AS u


-- CROSS APPLY VALUES come alternativa a UNPIVOT

SELECT TOP(1000) 
	 Registration_ID
	,FirstName
	,LastName
	,event_date
	,event_type
FROM registrations
CROSS APPLY (
	VALUES   (DateJoined,'Joined') 
			,(DateLeft,'Left')
) AS months(event_date,event_type);


