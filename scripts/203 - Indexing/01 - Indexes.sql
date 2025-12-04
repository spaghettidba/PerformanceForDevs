

CREATE TABLE #Test (
    column1 int,
    column2 int,
    column3 int
)


INSERT INTO #Test
VALUES 
    (1,1,1),
    (2,2,2),
    (3,3,3),
    (4,4,4),
    (5,5,5);
    

-- Clustered index
CREATE CLUSTERED INDEX CI_Test ON #Test(column1);


-- Nonclustered index
CREATE NONCLUSTERED INDEX IX_Test ON #Test(column2);


-- Compound nonclustered index
CREATE INDEX IX_Test_2 ON #Test(column3, column2);


-- Nonclustered index with INCLUDE
CREATE INDEX IX_Test_3 ON #Test(column3) INCLUDE (column2);

-- Filtered index 
CREATE INDEX IX_Test_4 ON #Test(column3) 
WHERE column2 > 1;



-- Columnstore index
CREATE COLUMNSTORE INDEX CI_Test3 ON #Test(column2)


-- Clustered Columnstore index
CREATE CLUSTERED COLUMNSTORE INDEX CCI_Test3 ON #Test


