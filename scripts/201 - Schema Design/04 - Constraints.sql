USE tempdb;
GO

-- NULL and NOT NULL
CREATE TABLE testDefault (
    column1 int NOT NULL DEFAULT(0),
    column2 int NOT NULL,
    column3 int NULL DEFAULT(0),
    column4 int NULL
)

-- Fails
INSERT INTO testDefault (column1) VALUES (1);

-- Taken care by defaults
INSERT INTO testDefault (column2) VALUES (1);
SELECT * FROM testDefault;

-- Default on column3 overridden
INSERT INTO testDefault (column2, column3) VALUES (1,1);
SELECT * FROM testDefault;

-- Default on column3 overridden with NULL
INSERT INTO testDefault (column2, column3) VALUES (1,NULL);
SELECT * FROM testDefault;


-----------------------
-- CHECK CONSTRAINTS --
-----------------------


-- Single column
ALTER TABLE testDefault ADD CONSTRAINT CK_test1 CHECK (column2 > 0);

-- Multi column
ALTER TABLE testDefault ADD CONSTRAINT CK_test2 CHECK (column2 > column3);

-- NOCHECK
ALTER TABLE testDefault WITH NOCHECK ADD CONSTRAINT CK_test2 CHECK (column2 > column3);

UPDATE testDefault SET column2 = ISNULL(column3,0) + 1;

-- CHECK
ALTER TABLE testDefault WITH CHECK CHECK CONSTRAINT CK_test2;