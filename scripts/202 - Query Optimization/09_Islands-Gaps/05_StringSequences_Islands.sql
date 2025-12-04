/*****************************************************************************
*   FileName:  05_StringSequences_Islands.sql
*
*   Summary:   Finds the longest A-Z char sequence in the input using an 
*              "Islands" solution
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



WITH allowedChars AS (
	SELECT *
	FROM (
		VALUES ( 1,'A'), ( 2,'B'), ( 3,'C'), ( 4,'D'), ( 5,'E'), ( 6,'F'), ( 7,'G'), ( 8,'H'), ( 9,'I'), (10,'J'),
               (11,'K'), (12,'L'), (13,'M'), (14,'N'), (15,'O'), (16,'P'), (17,'Q'), (18,'R'), (19,'S'), (20,'T'),
               (21,'U'), (22,'V'), (23,'W'), (24,'X'), (25,'Y'), (26,'Z') 
	) AS chrs (I, C)
)
SELECT ID, result
FROM StringSequences AS data
CROSS APPLY (
		SELECT TOP (1) RNK, MIN(N) AS MIN_N, MAX(N) AS MAX_N, SUBSTRING(data.String, MIN(N), MAX(N) - MIN(N) + 1) AS result
		FROM (
			SELECT RNK = DENSE_RANK() OVER(ORDER BY RNK_1, RNK_2), *
			FROM (
				SELECT RNK_2 = ROW_NUMBER() OVER (ORDER BY N) - ROW_NUMBER() OVER (PARTITION BY RNK_1 ORDER BY N), *
				FROM (
					SELECT RNK_1 = N - DENSE_RANK() OVER (ORDER BY chr), *
					FROM (
						SELECT ISNULL(N,-1) AS N, 
							ISNULL(UPPER(SUBSTRING(data.string, N, 1)), AC.C) AS chr,
							AC.I
						FROM allowedChars AS AC
						FULL JOIN (
							SELECT N 
							FROM tally
							WHERE tally.N BETWEEN 1 AND LEN(data.String)
						) AS FJ
							ON SUBSTRING(data.string, N, 1) = AC.C
					) AS baseData
				) AS barelyRankedData
			) AS semiRankedData
			WHERE I IS NOT NULL
		) AS rankedData
		GROUP BY RNK
		HAVING MIN(N) > 0 
		ORDER BY MAX(N) - MIN(N) DESC, 4 ASC
) AS groupedData
ORDER BY ID