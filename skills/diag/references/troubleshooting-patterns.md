# Troubleshooting Patterns

Common patterns for diagnosing server errors.

## Connection Issues

### SSH Connection Failed

**Symptoms**: Cannot connect to server via SSH

**Common causes**:
- Server is down or unreachable
- SSH service not running
- Firewall blocking connection
- Authentication failed

**Diagnosis steps**:
1. Check if server is reachable: `ping server-host`
2. Check SSH service: `systemctl status sshd`
3. Check firewall: `iptables -L`
4. Verify credentials

### MySQL Connection Failed

**Symptoms**: Cannot connect to MySQL database

**Common causes**:
- MySQL service not running
- Connection limit reached
- Authentication failed
- Network issues

**Diagnosis steps**:
1. Check MySQL service: `systemctl status mysql`
2. Check connection count: `SHOW STATUS LIKE 'Threads_connected';`
3. Verify credentials and permissions
4. Check network connectivity

## Application Errors

### NullPointerException

**Symptoms**: Java application throws NullPointerException

**Common causes**:
- Uninitialized object references
- Missing configuration values
- Database returning null values

**Diagnosis steps**:
1. Check stack trace for exact location
2. Verify object initialization
3. Check configuration files
4. Query database for missing data

### OutOfMemoryError

**Symptoms**: Java application throws OutOfMemoryError

**Common causes**:
- Memory leak in application
- Insufficient heap space
- Large data processing

**Diagnosis steps**:
1. Check JVM heap settings
2. Analyze memory usage patterns
3. Review recent code changes
4. Check for memory leaks

## Performance Issues

### Slow Response Time

**Symptoms**: Application responses are slow

**Common causes**:
- Database queries taking too long
- Network latency
- Resource contention
- Inefficient code

**Diagnosis steps**:
1. Check database query performance
2. Monitor network latency
3. Analyze resource usage
4. Review code for inefficiencies

### High CPU Usage

**Symptoms**: Server CPU usage is high

**Common causes**:
- Infinite loops
- Resource contention
- Inefficient algorithms
- External service calls

**Diagnosis steps**:
1. Check which process is consuming CPU
2. Analyze thread dumps
3. Review code for loops
4. Check external service calls

## Database Issues

### Deadlock

**Symptoms**: Database deadlock detected

**Common causes**:
- Multiple transactions locking same resources
- Inconsistent lock ordering
- Long-running transactions

**Diagnosis steps**:
1. Check deadlock logs
2. Analyze transaction patterns
3. Review lock ordering
4. Optimize transaction scope

### Slow Queries

**Symptoms**: Database queries are slow

**Common causes**:
- Missing indexes
- Full table scans
- Large result sets
- Complex joins

**Diagnosis steps**:
1. Analyze query execution plan
2. Check index usage
3. Review query structure
4. Optimize database schema

## Configuration Issues

### Missing Configuration

**Symptoms**: Application fails to start due to missing config

**Common causes**:
- Missing environment variables
- Incorrect file paths
- Invalid configuration values

**Diagnosis steps**:
1. Check configuration files
2. Verify environment variables
3. Review application logs
4. Validate configuration schema

### Permission Issues

**Symptoms**: Application cannot access resources

**Common causes**:
- Insufficient file permissions
- Database permission denied
- Network access blocked

**Diagnosis steps**:
1. Check file permissions
2. Verify database user permissions
3. Review firewall rules
4. Check SELinux/AppArmor policies
