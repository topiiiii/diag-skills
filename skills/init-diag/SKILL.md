---
name: init-diag
description: This skill should be used when the user says "初始化 diag", "初始化配置", "配置 diag", "setup diag", "init mcp", or needs to set up MySQL, SSH, and log configuration for a new project. It initializes .mcp.json and .claude/Memory.md files with database and server connection settings.
version: 1.0.0
allowed-tools:
  - Read
  - Write
  - Bash
  - AskUserQuestion
---

# Initialize Diag Configuration

Initialize MySQL, SSH, and log configuration for a new project.

<CRITICAL>
Never create .mcp.json or .claude/Memory.md without user confirmation.
Always use environment variables for sensitive values in .mcp.json.
Always validate configuration before creating files.
</CRITICAL>

## Execution Steps

### Step 1: Check Existing Configuration

1. **Check if .mcp.json exists**: Read `.mcp.json` from project root
2. **Check if .claude/Memory.md exists**: Read `.claude/Memory.md` from project root
3. **Report current state**: Inform user what configuration already exists

### Step 2: Gather MySQL Configuration

Ask user for MySQL connection details:

1. **Host**: MySQL server hostname or IP
2. **Port**: MySQL server port (default: 3306)
3. **Username**: MySQL username (recommend read-only account)
4. **Password**: MySQL password
5. **Database**: Database name

<CRITICAL>
Never hardcode passwords in .mcp.json.
Always use environment variables like `${MYSQL_PASSWORD}`.
</CRITICAL>

### Step 3: Gather SSH Configuration

Ask user for SSH connection details:

1. **Host**: SSH server hostname or IP
2. **Port**: SSH server port (default: 22)
3. **Username**: SSH username (recommend restricted account)
4. **Password**: SSH password or key path

<CRITICAL>
Never hardcode passwords in .mcp.json.
Always use environment variables like `${SSH_PASSWORD}`.
</CRITICAL>

### Step 4: Gather Log Configuration

Ask user for log file information:

1. **Log directory**: Path to log files on server
2. **Log file name**: Name of the main log file
3. **Log pattern**: Pattern for log files (if multiple)

### Step 5: Create Configuration Files

#### Create .mcp.json

Create `.mcp.json` with MySQL and SSH configurations:

```json
{
  "mcpServers": {
    "mysql": {
      "command": "mcp-server-mysql",
      "args": [],
      "env": {
        "MYSQL_HOST": "${MYSQL_HOST}",
        "MYSQL_PORT": "${MYSQL_PORT}",
        "MYSQL_USER": "${MYSQL_USER}",
        "MYSQL_PASS": "${MYSQL_PASS}",
        "MYSQL_DB": "${MYSQL_DB}"
      }
    },
    "ssh": {
      "command": "mcp-server-ssh",
      "args": [],
      "env": {
        "SSH_HOST": "${SSH_HOST}",
        "SSH_PORT": "${SSH_PORT}",
        "SSH_USER": "${SSH_USER}",
        "SSH_PASS": "${SSH_PASS}"
      }
    }
  }
}
```

#### Create .claude/Memory.md

Create `.claude/Memory.md` with log configuration:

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

### Step 6: Validate Configuration

1. **Check .mcp.json syntax**: Validate JSON format
2. **Check .claude/Memory.md format**: Validate markdown format
3. **Test MCP connections** (optional): If user requests, test MySQL and SSH connections

### Step 7: Provide Next Steps

Inform user about:

1. **Environment variables**: How to set required environment variables
2. **Testing the setup**: How to test the configuration
3. **Using the diag skill**: How to use the initialized configuration

## Common Environment Variables

### MySQL

```bash
export MYSQL_HOST="your-mysql-host"
export MYSQL_PORT="3306"
export MYSQL_USER="mcp_readonly"
export MYSQL_PASS="your-password"
export MYSQL_DB="your-database"
```

### SSH

```bash
export SSH_HOST="your-server-host"
export SSH_PORT="22"
export SSH_USER="readonly_user"
export SSH_PASS="your-password"
```

## Validation Checklist

Before completing initialization:

- [ ] .mcp.json created with valid JSON syntax
- [ ] .claude/Memory.md created with log configuration
- [ ] All sensitive values use environment variables
- [ ] No hardcoded passwords in configuration files
- [ ] Configuration files are in .gitignore (if needed)

## Additional Resources

### Reference Files

For detailed configuration patterns, consult:
- **`references/mcp-patterns.md`** - Common MCP configuration patterns
- **`references/log-setup.md`** - Log configuration best practices

### Example Files

Working examples in `examples/`:
- **`mcp.json.example`** - Example .mcp.json configuration
- **`Memory.md.example`** - Example .claude/Memory.md configuration
