---
name: diag
description: This skill should be used when the user reports server errors, says "服务器报错了", "帮我diag一下", "线上有问题", or mentions "diag", "server error", "production issue". It diagnoses server errors by checking logs first, then locating code and database issues.
version: 1.0.0
allowed-tools:
  - mcp__ssh__ssh_connect
  - mcp__ssh__ssh_list_connections
  - mcp__ssh__ssh_exec
  - mcp__mysql__mysql_query
  - Read
  - Grep
  - Bash
---

# Server Error Diagnosis

This skill follows a strict log-first approach to diagnose server errors: connect to server, check logs, locate code, query database if needed, and output a diagnosis report.

<CRITICAL>
Strictly follow the step sequence below. Never skip any step.
Never search for code without log evidence.
Never assume error reasons - must be based on logs.
</CRITICAL>

## Execution Steps

### Step 1: Connect to Server (Required)

1. **Check existing connections**: Call `mcp__ssh__ssh_list_connections`
2. **If no connection exists**:
   - Read `.mcp.json` from project root to get SSH connection info
   - If no `.mcp.json` exists, immediately ask user for server connection info (host, username, password/key)
   - Call `mcp__ssh__ssh_connect` to establish connection

### Step 2: Query Server Logs (Required)

Read configuration:

- Only read `.claude/Memory.md` from project root to get log directory
- If `.claude/Memory.md` doesn't exist, immediately ask user for log directory or related configuration

Connect to server and get errors from logs:

```bash
# View errors in specified log file (most common)
grep -A 30 "ERROR" /log-directory/log-file.log | tail -n 200

# View last 200 lines of log (understand latest state)
tail -n 200 /log-directory/log-file.log

# If log path is uncertain, list directory contents first
ls -la /log-directory/
```

Search for keywords when parameters are provided, search for recent errors when no parameters.

**Must display log content** to confirm the specific time and context of the error. Never proceed to the next step without displaying logs.

### Step 3: Locate Code

Locate files and line numbers in local code based on stack traces.

### Step 4: Query Database (If Needed)

Use `mcp__mysql__mysql_query` to query related data.

### Step 5: Output Diagnosis Report

Output a structured diagnosis report with the following sections:

1. **Error Summary**: Brief description of the error
2. **Root Cause**: Based on log evidence, explain why the error occurred
3. **Code Location**: File path and line number from stack trace
4. **Fix Recommendations**: Specific steps to resolve the issue

## Additional Resources

### Reference Files

For detailed patterns and techniques, consult:
- **`references/troubleshooting-patterns.md`** - Common troubleshooting patterns (consult when encountering unfamiliar error types)
- **`references/log-analysis.md`** - Log analysis techniques (consult when analyzing complex log patterns)
- **`references/database-queries.md`** - Common database queries for diagnosis (consult when querying database for diagnostic data)
