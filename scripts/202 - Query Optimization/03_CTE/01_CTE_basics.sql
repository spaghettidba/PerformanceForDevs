RETURN;

-- Basic Common Table Expression (CTE) example
WITH MonthlyOrderStats AS (
    SELECT 
        YEAR(SH.OrderDate) AS OrderYear,
        MONTH(SH.OrderDate) AS OrderMonth,
        COUNT(DISTINCT SH.SalesOrderID) AS CountOrders,
        SUM(SD.OrderQty) AS TotalOrderQty
    FROM Sales.SalesOrderDetail AS SD
    INNER JOIN Sales.SalesOrderHeader AS SH
        ON SH.SalesOrderID = SD.SalesOrderID
    GROUP BY 
        YEAR(SH.OrderDate),
        MONTH(SH.OrderDate)
)
SELECT *
FROM MonthlyOrderStats;


-- CTE with column aliases
WITH MonthlyOrderStats (
    OrderYear,
    OrderMonth,
    CountOrders,
    TotalOrderQty
) 
AS (
    SELECT 
        YEAR(SH.OrderDate),
        MONTH(SH.OrderDate),
        COUNT(DISTINCT SH.SalesOrderID),
        SUM(SD.OrderQty)
    FROM Sales.SalesOrderDetail AS SD
    INNER JOIN Sales.SalesOrderHeader AS SH
        ON SH.SalesOrderID = SD.SalesOrderID
    GROUP BY 
        YEAR(SH.OrderDate),
        MONTH(SH.OrderDate)
)
SELECT *
FROM MonthlyOrderStats;



-- Multiple CTEs
WITH Orders AS (
    SELECT *
    FROM Sales.SalesOrderDetail AS SD
    INNER JOIN Sales.SalesOrderHeader AS SH
        ON SH.SalesOrderID = SD.SalesOrderID
),
MonthlyOrderStats (
    OrderYear,
    OrderMonth,
    CountOrders,
    TotalOrderQty
) 
AS (
    SELECT 
        YEAR(O.OrderDate),
        MONTH(O.OrderDate),
        COUNT(DISTINCT O.SalesOrderID),
        SUM(O.OrderQty)
    FROM Orders AS O
    GROUP BY 
        YEAR(O.OrderDate),
        MONTH(O.OrderDate)
)
SELECT *
FROM MonthlyOrderStats;



-- Create a table to play with
SELECT 
	YEAR(SH.OrderDate) AS OrderYear,
	MONTH(SH.OrderDate) AS OrderMonth,
	COUNT(DISTINCT SH.SalesOrderID) AS CountOrders,
	SUM(SD.OrderQty) AS TotalOrderQty
INTO #OrderStats
FROM Sales.SalesOrderDetail AS SD
INNER JOIN Sales.SalesOrderHeader AS SH
	ON SH.SalesOrderID = SD.SalesOrderID
GROUP BY 
	YEAR(SH.OrderDate),
	MONTH(SH.OrderDate);


-- CTEs can be used for data modification as well:
-- Delete rows for January 2005
WITH StatsCTE AS (
    SELECT *
    FROM #OrderStats
)
DELETE FROM StatsCTE
WHERE OrderYear = 2005 AND OrderMonth = 1;



-- Note: Recursive CTEs are covered in a separate file

/*
-----------------------------------------------------
--                  CTE Topics                     --
-----------------------------------------------------
1. CTE Use Cases & Benefits
- When to choose a CTE over a subquery or temp table
- Readability + maintainability benefits
- Scope and lifetime of a CTE
- Using CTEs to break complex logic into steps (“query refactoring”)

2. CTEs vs. Derived Tables vs. Temp Tables vs. Table Variables
- Developers love knowing when to use each:
- Performance differences
- Reusability
- Memory usage
- Materialization behavior in execution plans
- When CTEs do not materialize (most cases)

3. Execution Plan Behavior
- CTEs do not guarantee caching/materialization
- When the optimizer inlines CTEs
- Common performance pitfalls
- Demonstrating via actual execution plans

4. CTEs with Window Functions
- Great synergy:
- Ranking (ROW_NUMBER, RANK, DENSE_RANK)
- Analytical aggregates (SUM OVER PARTITION, LAG, LEAD)
- Simplifying multi-step transformations

5. CTEs with Aggregation & Grouping
- Layering aggregations
- “Pre-aggregation” patterns
- Using CTEs to simplify multi-step GROUP BY queries

6. Using CTEs for Data Transformations
- CTEs to stage reshaped data
- Pivot / Unpivot pipelines
- Normalizing / denormalizing data in steps

7. Error Handling & Pitfalls
- The dreaded “maximum recursion 100 exceeded”
- Preventing runaway recursive CTEs
- Using OPTION (MAXRECURSION)
- Recursive CTE performance traps
- Name conflicts (with tables or columns)

8. Advanced Recursive CTE Patterns
- Hierarchical recursion (organizational trees)
- Graph traversal (parent-child, bill of materials)
- Date dimension generation
- Sequence generation
- Topological sorting style queries

9. CTEs in DML Contexts
- You can update/delete/insert via CTEs
- Using a CTE to calculate values inserted into another table

10. Modularity Patterns
- Using CTEs to structure multi-step calculations
- Named transformation steps (step1, step2, etc.)
- Chaining many CTEs to build an ETL pipeline inside a query

11. Performance Troubleshooting
- When a CTE makes performance worse
- When to rewrite as a temp table
- Cardinality estimation issues
- Predicate pushdown and how it interacts with CTE inlining
- Using indexes effectively with queries that contain CTEs

12. Readability & Style Recommendations
- Naming conventions
- Column aliasing best practices
- Keeping CTE definitions small and focused
- When to split long CTEs into multiple smaller ones


Hands-On Challenges:
- Build a hierarchical org chart with a recursive CTE
- Create a date dimension table using recursion
- Rewrite an ugly nested subquery using clean CTE layers
- Use a CTE to dedupe a table based on window functions
- Use a CTE pipeline to transform messy data into a clean result set
*/