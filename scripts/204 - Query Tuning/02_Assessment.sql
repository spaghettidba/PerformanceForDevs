-- ------------------------------------------------------------ --
-- How do I assess query performance before and after tuning?   --
-- ------------------------------------------------------------ --


-- Gives detailed IO statistics
SET STATISTICS TIME, IO ON; 

-- Analyze with statisticsparser.com
-- Copy and paste the results before and after tuning for comparison
-- Keep the original results for reference
-- Assess CPU time, elapsed time, logical reads, physical reads, etc.
-- What matters most is logical reads
-- Elapsed time is important, but can vary based on server load
-- CPU time is important for CPU-bound queries



-- ------------------------------------------------------------ --
-- What to look for in the execution plan?                      --
-- ------------------------------------------------------------ --
-- Look for scans vs seeks --> not always bad, but often is
-- Look for expensive operators (sorts, hashes, key lookups)
-- Look for missing index suggestions
-- Look for warnings (missing statistics, spills to tempdb, etc.)
-- Look for high estimated vs actual row count discrepancies
-- Look for high cost operators (relative to the whole query)
-- Look for parallelism (may be good or bad depending on context)
-- Look for index usage (are the right indexes being used?)
-- Look for wait stats (may indicate blocking or resource contention)
-- Look for spills to tempdb (indicates insufficient memory grants)
-- Look for high compile time (may indicate complex query or plan issues)
-- Look for parameter sniffing issues (may require testing with different parameters)
-- Look for excessive recompilations (may indicate plan instability)
-- Look for missing statistics (may require creating statistics on certain columns)
-- Look for high I/O operations (may indicate inefficient data access patterns)
-- Look for high CPU usage (may indicate inefficient query logic)
-- Look for high memory grants (may indicate inefficient query plans)
-- Look for high network I/O (may indicate large result sets being sent to the client)
-- Look for high tempdb usage (may indicate excessive use of temp tables or table variables)
-- Look for high logical reads (may indicate inefficient data access patterns)
-- Look for high physical reads (may indicate insufficient memory or inefficient data access patterns)
-- Look for 