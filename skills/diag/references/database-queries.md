# Database Queries for Diagnosis

Common MySQL queries for diagnosing server issues.

## Connection and Status

### Check MySQL Status

```sql
-- Check if MySQL is running
SHOW STATUS LIKE 'Uptime';

-- Check connection count
SHOW STATUS LIKE 'Threads_connected';

-- Check max connections
SHOW VARIABLES LIKE 'max_connections';

-- Check connection errors
SHOW STATUS LIKE 'Connection_errors%';
```

### Check Active Processes

```sql
-- Show all active processes
SHOW PROCESSLIST;

-- Show only active processes
SHOW FULL PROCESSLIST;

-- Kill a specific process
KILL <process_id>;
```

## Performance Analysis

### Query Performance

```sql
-- Show slow queries
SHOW STATUS LIKE 'Slow_queries';

-- Show queries per second
SHOW STATUS LIKE 'Queries';

-- Show questions (client queries)
SHOW STATUS LIKE 'Questions';
```

### Index Usage

```sql
-- Show index usage statistics
SHOW STATUS LIKE 'Handler_read%';

-- Show table statistics
SHOW TABLE STATUS;

-- Analyze table performance
ANALYZE TABLE <table_name>;
```

## Lock Analysis

### Check for Locks

```sql
-- Show current locks
SHOW ENGINE INNODB STATUS\G

-- Show metadata locks
SELECT * FROM information_schema.PROCESSLIST WHERE STATE LIKE '%lock%';

-- Show InnoDB locks
SELECT * FROM information_schema.INNODB_LOCKS;
```

### Deadlock Detection

```sql
-- Check for deadlocks
SHOW ENGINE INNODB STATUS\G

-- Look for LATEST DETECTED DEADLOCK section
```

## Memory Analysis

### Buffer Pool Usage

```sql
-- Show buffer pool status
SHOW STATUS LIKE 'Innodb_buffer_pool%';

-- Show buffer pool hit rate
SELECT 
  (Innodb_buffer_pool_reads / Innodb_buffer_pool_read_requests) * 100 AS hit_rate
FROM (
  SELECT 
    VARIABLE_VALUE AS Innodb_buffer_pool_reads
  FROM performance_schema.global_status 
  WHERE VARIABLE_NAME = 'Innodb_buffer_pool_reads'
) AS reads,
(
  SELECT 
    VARIABLE_VALUE AS Innodb_buffer_pool_read_requests
  FROM performance_schema.global_status 
  WHERE VARIABLE_NAME = 'Innodb_buffer_pool_read_requests'
) AS requests;
```

### Memory Usage

```sql
-- Show memory usage
SHOW STATUS LIKE 'Memory%';

-- Show thread memory
SHOW STATUS LIKE 'Thread%';
```

## Table Analysis

### Table Statistics

```sql
-- Show table sizes
SELECT 
  table_name,
  table_rows,
  data_length,
  index_length,
  (data_length + index_length) AS total_length
FROM information_schema.TABLES
WHERE table_schema = DATABASE()
ORDER BY total_length DESC;
```

### Index Analysis

```sql
-- Show index statistics
SELECT 
  table_name,
  index_name,
  cardinality,
  sub_part,
  nullable
FROM information_schema.STATISTICS
WHERE table_schema = DATABASE();
```

## Replication Status

### Check Replication

```sql
-- Show slave status
SHOW SLAVE STATUS\G

-- Check replication lag
SHOW SLAVE STATUS\G | grep Seconds_Behind_Master
```

### Check Binary Log

```sql
-- Show binary log status
SHOW MASTER STATUS;

-- Show binary logs
SHOW BINARY LOGS;
```

## Error Analysis

### Check Error Logs

```sql
-- Show last error
SHOW LAST ERROR;

-- Show warnings
SHOW WARNINGS;
```

### Check Error Statistics

```sql
-- Show error counts
SHOW STATUS LIKE 'Com_%';

-- Show statement errors
SHOW STATUS LIKE 'Statement%';
```

## Custom Diagnosis Queries

### Find Large Tables

```sql
SELECT 
  table_name,
  ROUND(data_length / 1024 / 1024, 2) AS data_size_mb,
  ROUND(index_length / 1024 / 1024, 2) AS index_size_mb
FROM information_schema.TABLES
WHERE table_schema = DATABASE()
ORDER BY data_length + index_length DESC
LIMIT 10;
```

### Find Slow Queries

```sql
-- Enable slow query log
SET GLOBAL slow_query_log = 'ON';
SET GLOBAL long_query_time = 2;

-- Check slow query log location
SHOW VARIABLES LIKE 'slow_query_log_file';
```

### Check Connection Usage

```sql
SELECT 
  user,
  COUNT(*) AS connection_count
FROM information_schema.PROCESSLIST
GROUP BY user
ORDER BY connection_count DESC;
```

## Best Practices

1. **Use LIMIT**: Always use LIMIT when querying large tables
2. **Check EXPLAIN**: Use EXPLAIN to analyze query execution plans
3. **Monitor trends**: Track query performance over time
4. **Index appropriately**: Ensure proper indexing for frequently queried columns
5. **Avoid SELECT ***: Only select columns you need
6. **Use prepared statements**: Prevent SQL injection
7. **Monitor connections**: Watch for connection leaks
8. **Regular maintenance**: Run ANALYZE TABLE and OPTIMIZE TABLE periodically
