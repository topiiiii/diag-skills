# diag-skills Plugin

Server error diagnosis skill for Claude Code.

**Version**: 1.0.0
**Author**: liuxin
**License**: MIT

## What This Plugin Provides

- **diag skill**: Diagnose server errors by checking logs first, then locating code and database issues.

## Prerequisites

This plugin requires two MCP servers to function:

### 1. MySQL MCP Server

Install:
```bash
npm install -g @anthropic-ai/mcp-server-mysql
```

Configure in your project's `.mcp.json`:
```json
{
  "mcpServers": {
    "mysql": {
      "command": "mcp-server-mysql",
      "args": [],
      "env": {
        "MYSQL_HOST": "your-mysql-host",
        "MYSQL_PORT": "3306",
        "MYSQL_USER": "mcp_readonly",
        "MYSQL_PASS": "your-password",
        "MYSQL_DB": "your-database"
      }
    }
  }
}
```

Use a read-only MySQL account for safety. To create one, see `scripts/create_mysql_readonly_user.sql`.

### 2. SSH MCP Server

Install:
```bash
npm install -g @anthropic-ai/mcp-server-ssh
```

Configure in your project's `.mcp.json`:
```json
{
  "mcpServers": {
    "ssh": {
      "command": "mcp-server-ssh",
      "args": [],
      "env": {
        "SSH_HOST": "your-server-host",
        "SSH_PORT": "22",
        "SSH_USER": "readonly_user",
        "SSH_PASS": "your-password"
      }
    }
  }
}
```

Use a restricted read-only SSH account for safety. To create one, see `scripts/create_readonly_user.sh`.

## Usage

When you encounter a server error, say:

- "服务器报错了"
- "帮我diag一下"
- "线上有问题"

The diag skill will:
1. Connect to the server via SSH
2. Check server logs for errors
3. Locate relevant code based on stack traces
4. Query database if needed
5. Output a diagnosis report

## Security Notes

- Always use read-only database accounts
- Always use restricted SSH accounts
- Never commit real credentials to git
- Use environment variables or local config for sensitive values
