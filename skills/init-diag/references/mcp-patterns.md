# MCP Configuration Patterns

Common patterns for configuring MCP servers in Claude Code plugins.

## MySQL MCP Server

### Basic Configuration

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
    }
  }
}
```

### Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `MYSQL_HOST` | MySQL server hostname | Required |
| `MYSQL_PORT` | MySQL server port | 3306 |
| `MYSQL_USER` | MySQL username | Required |
| `MYSQL_PASS` | MySQL password | Required |
| `MYSQL_DB` | Database name | Required |

### Security Best Practices

1. **Use read-only accounts**: Create dedicated read-only MySQL users for diagnosis
2. **Never hardcode passwords**: Always use environment variables
3. **Limit permissions**: Grant only SELECT privileges
4. **Use SSL/TLS**: Enable encrypted connections for production

### Example Read-Only User Creation

```sql
-- Create read-only user
CREATE USER 'mcp_readonly'@'%' IDENTIFIED BY 'secure_password';

-- Grant read-only privileges
GRANT SELECT ON your_database.* TO 'mcp_readonly'@'%';

-- Apply changes
FLUSH PRIVILEGES;
```

## SSH MCP Server

### Basic Configuration

```json
{
  "mcpServers": {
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

### Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `SSH_HOST` | SSH server hostname | Required |
| `SSH_PORT` | SSH server port | 22 |
| `SSH_USER` | SSH username | Required |
| `SSH_PASS` | SSH password or key path | Required |

### Security Best Practices

1. **Use restricted accounts**: Create limited SSH users for diagnosis
2. **Never hardcode passwords**: Always use environment variables
3. **Use SSH keys**: Prefer key-based authentication over passwords
4. **Limit permissions**: Use rbash or restricted shell

### Example Restricted User Creation

```bash
#!/bin/bash
# Create restricted user
useradd -m -s /bin/rbash readonly_user

# Set password
echo "readonly_user:secure_password" | chpasswd

# Create limited PATH
mkdir -p /home/readonly_user/bin
ln -s /usr/bin/less /home/readonly_user/bin/
ln -s /usr/bin/grep /home/readonly_user/bin/
ln -s /usr/bin/cat /home/readonly_user/bin/
ln -s /usr/bin/tail /home/readonly_user/bin/
ln -s /usr/bin/head /home/readonly_user/bin/

# Set restricted PATH
echo 'export PATH=/home/readonly_user/bin' > /home/readonly_user/.bashrc
```

## Combined Configuration

### Full .mcp.json Example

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

### Environment Setup Script

```bash
#!/bin/bash
# setup-env.sh

# MySQL configuration
export MYSQL_HOST="your-mysql-host"
export MYSQL_PORT="3306"
export MYSQL_USER="mcp_readonly"
export MYSQL_PASS="your-secure-password"
export MYSQL_DB="your-database"

# SSH configuration
export SSH_HOST="your-server-host"
export SSH_PORT="22"
export SSH_USER="readonly_user"
export SSH_PASS="your-secure-password"

echo "Environment variables set successfully!"
```

## Troubleshooting

### Connection Issues

1. **MySQL connection refused**:
   - Check if MySQL service is running
   - Verify host and port
   - Check firewall rules

2. **SSH connection refused**:
   - Check if SSH service is running
   - Verify host and port
   - Check firewall rules

### Authentication Issues

1. **MySQL authentication failed**:
   - Verify username and password
   - Check user permissions
   - Verify host restrictions

2. **SSH authentication failed**:
   - Verify username and password
   - Check SSH key configuration
   - Verify user shell restrictions

### Permission Issues

1. **MySQL permission denied**:
   - Check user privileges
   - Verify database access
   - Check table permissions

2. **SSH permission denied**:
   - Check user permissions
   - Verify file access rights
   - Check directory restrictions
