/*****************************************************************************
*   FileName:  00_registrations-create-table.sql
*
*   Summary:   Creates the table for the registrations problem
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

IF OBJECT_ID('Registrations') IS NULL
BEGIN

	CREATE TABLE [dbo].[Registrations]
		(
		 [Registration_ID] [int] IDENTITY(1, 1)
								 NOT NULL,
		 [FirstName] [varchar](80) NOT NULL,
		 [LastName] [varchar](80) NOT NULL,
		 [DateJoined] [datetime] NOT NULL,
		 [DateLeft] [datetime] NULL,
		 CONSTRAINT [PK_Registrations] PRIMARY KEY CLUSTERED 
    		([DateJoined], [LastName], [FirstName])
		);
	CREATE INDEX idxDateJoined 
		ON Registrations (DateJoined, DateLeft, Registration_ID)


END