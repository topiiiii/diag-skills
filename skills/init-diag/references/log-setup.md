# Log Configuration Best Practices

Best practices for configuring log files in Claude Code plugins.

## Log Configuration Structure

### .claude/Memory.md Format

```markdown
# 项目 Memory

## 服务器配置

### 开发环境服务器

- **服务器路径**: /var/log/
- **日志文件**: application.log

### 生产环境服务器

- **服务器路径**: /var/log/
- **日志文件**: application.log
```

### Configuration Fields

| Field | Description | Example |
|-------|-------------|---------|
| `服务器路径` | Directory containing log files | `/var/log/` |
| `日志文件` | Name of the main log file | `application.log` |

## Common Log Locations

### Linux/Unix

| Application | Default Log Location |
|-------------|---------------------|
| Apache | `/var/log/apache2/` |
| Nginx | `/var/log/nginx/` |
| MySQL | `/var/log/mysql/` |
| PostgreSQL | `/var/log/postgresql/` |
| System | `/var/log/syslog` or `/var/log/messages` |
| Application | `/var/log/<app-name>/` |

### Windows

| Application | Default Log Location |
|-------------|---------------------|
| IIS | `C:\inetpub\logs\LogFiles\` |
| SQL Server | `C:\Program Files\Microsoft SQL Server\MSSQLXX.MSSQLSERVER\MSSQL\Log\` |
| Application | `C:\ProgramData\<app-name>\logs\` |

## Log File Patterns

### Single Log File

```markdown
- **服务器路径**: /var/log/
- **日志文件**: application.log
```

### Multiple Log Files

```markdown
- **服务器路径**: /var/log/myapp/
- **日志文件**: 
  - application.log (main application log)
  - error.log (error log)
  - access.log (access log)
```

### Rotated Log Files

```markdown
- **服务器路径**: /var/log/myapp/
- **日志文件**: application.log
- **日志轮转**: application.log.1, application.log.2, etc.
```

## Log Analysis Patterns

### Finding Errors

```bash
# Search for errors in log file
grep -i "error" /var/log/application.log

# Search for errors with context
grep -i "error" -A 10 -B 5 /var/log/application.log

# Search for specific error type
grep "NullPointerException" /var/log/application.log
```

### Analyzing Timestamps

```bash
# Find errors in specific time range
awk '/2024-01-15 10:00/,/2024-01-15 11:00/' /var/log/application.log

# Find recent errors (last hour)
grep "$(date -d '1 hour ago' '+%Y-%m-%d %H')" /var/log/application.log
```

### Counting Errors

```bash
# Count errors by type
grep -i "error" /var/log/application.log | awk '{print $5}' | sort | uniq -c | sort -rn

# Count errors by time
grep -i "error" /var/log/application.log | awk '{print $1, $2}' | cut -d: -f1,2 | sort | uniq -c
```

## Security Considerations

### Sensitive Information

1. **Never log sensitive data**: Passwords, tokens, personal information
2. **Sanitize user input**: Remove potentially dangerous content
3. **Limit log retention**: Configure log rotation and deletion
4. **Restrict access**: Limit who can read log files

### Log File Permissions

```bash
# Set appropriate permissions
chmod 640 /var/log/application.log
chown root:adm /var/log/application.log

# For application logs
chmod 644 /var/log/myapp/*.log
chown myapp:myapp /var/log/myapp/*.log
```

## Log Rotation

### logrotate Configuration

```bash
# /etc/logrotate.d/myapp
/var/log/myapp/*.log {
    daily
    rotate 30
    compress
    delaycompress
    missingok
    notifempty
    create 644 myapp myapp
    postrotate
        /usr/bin/systemctl reload myapp > /dev/null 2>&1 || true
    endscript
}
```

### Configuration Options

| Option | Description |
|--------|-------------|
| `daily` | Rotate logs daily |
| `weekly` | Rotate logs weekly |
| `monthly` | Rotate logs monthly |
| `rotate N` | Keep N rotated logs |
| `compress` | Compress rotated logs |
| `delaycompress` | Delay compression by one rotation |
| `missingok` | Don't error if log file is missing |
| `notifempty` | Don't rotate empty log files |

## Troubleshooting

### Common Issues

1. **Log file not found**:
   - Check file path
   - Verify file permissions
   - Check if log rotation moved the file

2. **Cannot read log file**:
   - Check user permissions
   - Verify file ownership
   - Check SELinux/AppArmor policies

3. **Log file is empty**:
   - Check application logging configuration
   - Verify application is running
   - Check disk space

### Debug Commands

```bash
# Check log file existence
ls -la /var/log/application.log

# Check file permissions
stat /var/log/application.log

# Check disk space
df -h /var/log

# Check application status
systemctl status myapp
```

## Best Practices Summary

1. **Use consistent naming**: Standardize log file names across environments
2. **Centralize logs**: Consider using a centralized logging system
3. **Monitor log size**: Set up alerts for large log files
4. **Archive old logs**: Keep historical logs for analysis
5. **Document configuration**: Maintain clear documentation of log setup
6. **Test log access**: Verify log access before deploying to production
