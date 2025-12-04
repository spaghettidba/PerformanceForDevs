-- Generate 1 million rows using a numbers CTE
;WITH N AS 
(
    SELECT TOP (1000000)
           ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects a
    CROSS JOIN sys.all_objects b
),
RandomData AS
(
    SELECT
        n AS RowNum,
        FirstName = 'FN_' + CAST(ABS(CHECKSUM(NEWID())) % 50000 AS varchar(10)),
        LastName  = 'LN_' + CAST(ABS(CHECKSUM(NEWID())) % 50000 AS varchar(10)),
        DateJoined = DATEADD(DAY, - (ABS(CHECKSUM(NEWID())) % 2000), GETDATE()),
        DateLeft =
            CASE WHEN ABS(CHECKSUM(NEWID())) % 4 = 0     -- 25% chance of NULL
                 THEN NULL
                 ELSE DATEADD(DAY,
                              ABS(CHECKSUM(NEWID())) % 2000,
                              DATEADD(DAY, - (ABS(CHECKSUM(NEWID())) % 2000), GETDATE()))
            END
    FROM N
)
INSERT INTO dbo.Registrations (FirstName, LastName, DateJoined, DateLeft)
SELECT FirstName,
       LastName,
       DateJoined,
       DateLeft
FROM RandomData;
