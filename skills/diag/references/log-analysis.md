# Log Analysis Techniques

Techniques for analyzing server logs to diagnose issues.

## Log Types

### Application Logs

Application-specific logs that record application events and errors.

**Common patterns**:
- Timestamp + Level + Message
- Timestamp + Level + Thread + Message
- Timestamp + Level + Class + Message

**Example**:
```
2024-01-15 10:30:45 ERROR [main] com.example.App - Failed to process request
java.lang.NullPointerException: Cannot invoke method on null object
    at com.example.App.process(App.java:45)
    at com.example.App.main(App.java:20)
```

### System Logs

Operating system logs that record system events.

**Common locations**:
- `/var/log/syslog` (Ubuntu/Debian)
- `/var/log/messages` (CentOS/RHEL)
- `/var/log/auth.log` (authentication)

### Web Server Logs

Web server logs that record HTTP requests and responses.

**Common formats**:
- Apache: `/var/log/apache2/access.log`
- Nginx: `/var/log/nginx/access.log`

## Log Analysis Commands

### Basic Commands

```bash
# Search for errors
grep -i "error" /path/to/logfile.log

# Search with context
grep -A 5 -B 5 "error" /path/to/logfile.log

# View last N lines
tail -n 100 /path/to/logfile.log

# View first N lines
head -n 100 /path/to/logfile.log

# Count occurrences
grep -c "error" /path/to/logfile.log
```

### Advanced Commands

```bash
# Search for patterns
grep -E "ERROR|WARN|FATAL" /path/to/logfile.log

# Search by time range
awk '/2024-01-15 10:00/,/2024-01-15 11:00/' /path/to/logfile.log

# Extract specific fields
awk '{print $1, $2, $5}' /path/to/logfile.log

# Sort by frequency
grep "error" /path/to/logfile.log | sort | uniq -c | sort -rn

# Follow log in real-time
tail -f /path/to/logfile.log
```

## Error Pattern Analysis

### Stack Trace Analysis

1. **Identify the exception type**: NullPointerException, IOException, etc.
2. **Find the root cause**: Look at the first line of the stack trace
3. **Trace the execution path**: Follow the stack trace from bottom to top
4. **Identify the failing line**: Find the line number in your code

### Time-Based Analysis

1. **Correlate timestamps**: Match error times with system events
2. **Identify patterns**: Look for recurring errors at specific times
3. **Check resource usage**: Monitor CPU, memory, disk during errors
4. **Review changes**: Check for deployments or configuration changes

### Frequency Analysis

1. **Count error occurrences**: How often does the error occur?
2. **Identify trends**: Is the error frequency increasing?
3. **Correlate with load**: Does the error occur under high load?
4. **Check dependencies**: Is the error related to external services?

## Common Log Patterns

### HTTP Errors

```
500 Internal Server Error
502 Bad Gateway
503 Service Unavailable
504 Gateway Timeout
```

### Database Errors

```
Connection refused
Too many connections
Deadlock detected
Query timeout
```

### Memory Errors

```
OutOfMemoryError
Heap space exhausted
GC overhead limit exceeded
```

## Log Configuration

### Log Levels

- **ERROR**: Errors that prevent normal operation
- **WARN**: Potential issues that don't prevent operation
- **INFO**: Normal operation events
- **DEBUG**: Detailed debugging information
- **TRACE**: Most detailed logging

### Log Rotation

Configure log rotation to prevent disk space issues:

```bash
# /etc/logrotate.d/app
/path/to/logfile.log {
    daily
    rotate 7
    compress
    delaycompress
    missingok
    notifempty
}
```

## Tools for Log Analysis

### Command Line Tools

- `grep`: Pattern matching
- `awk`: Text processing
- `sed`: Stream editing
- `sort`: Sorting
- `uniq`: Filtering duplicates
- `wc`: Word count

### GUI Tools

- `lnav`: Log file navigator
- `glogg`: Log viewer
- `Logscape`: Log analysis platform

### Programmatic Tools

- `Python`: Custom log parsing scripts
- `Go`: High-performance log processing
- `Java`: Log analysis frameworks
