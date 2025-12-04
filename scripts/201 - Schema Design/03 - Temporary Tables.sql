


-- Temporary table: scoped to current session
CREATE TABLE #Test
(
	column1 int,
    column2 int
);





-- Gloabel Temporary table: visible in all sessions 
-- until it goes out of scope
CREATE TABLE ##Test
(
	column1 int,
    column2 int
);



-- Table variable: scoped to a single batch
DECLARE @Test TABLE
(
	column1 int,
    column2 int
);
-- Batch separator
GO

-- SELECT fails
SELECT * FROM @Test;