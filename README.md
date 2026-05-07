# diag-skills

用于沉淀和维护诊断类技能的项目，当前主要包含 `diag` 技能，以及配套的 MCP 配置与只读数据库账号初始化脚本。

## 项目用途

`diag` 技能面向线上问题排查场景，核心流程是：

1. 先连接服务器。
2. 先查日志，确认错误时间与上下文。
3. 再定位本地代码。
4. 必要时查询数据库辅助诊断。
5. 输出诊断结论和修复建议。

这个约束的重点是：**没有日志证据时，不直接猜测代码问题。**

## 安装

### 从 Marketplace 安装

```bash
/plugin marketplace add liuxin/diag-skills
```

### 本地安装

```bash
# 克隆仓库
git clone https://github.com/liuxin/diag-skills.git

# 进入插件目录
cd diag-skills

# 安装插件
/plugin install .
```

## 目录结构

```text
.
├─.claude-plugin/
│  ├─marketplace.json      # 插件市场清单
│  └─plugin.json           # 插件元数据
├─CLAUDE.md                # 插件加载指引（含 MCP 配置说明）
├─scripts/
│  ├─create_mysql_readonly_user.sql
│  └─create_readonly_user.sh
└─skills/
   ├─diag/
   │  ├─SKILL.md           # 诊断技能定义
   │  └─references/        # 参考文档
   │     ├─troubleshooting-patterns.md
   │     ├─log-analysis.md
   │     └─database-queries.md
   └─init-diag/
      ├─SKILL.md           # 初始化配置技能定义
      ├─references/        # 参考文档
      │  ├─mcp-patterns.md
      │  └─log-setup.md
      └─examples/          # 示例文件
         ├─mcp.json.example
         └─Memory.md.example
```

## 主要内容

### `skills/diag`

诊断技能定义文件，约束了排障顺序：

- 先检查 SSH 连接。
- 先读取服务器日志。
- 根据日志堆栈定位代码。
- 必要时查询 MySQL。
- 最后输出诊断报告。

### `skills/init-diag`

初始化配置技能，用于在新项目中配置：

- `.mcp.json` 中的 MySQL 和 SSH 连接信息
- `.claude/Memory.md` 中的日志文件配置

### `mcp/.mcp.json`

当前项目使用的 MCP Server 配置，包括：

- `mysql`：只读数据库查询
- `ssh`：远程服务器连接
- `puppeteer`：浏览器自动化能力

仓库中提交的是脱敏模板，不包含真实账号密码。

### `scripts`

用于初始化只读账号的辅助脚本：

- `create_mysql_readonly_user.sql`
- `create_readonly_user.sh`

## 使用说明

### 安装插件

```bash
/plugin marketplace add liuxin/diag-skills
```

安装后 `diag` 技能会自动可用。

### 配置 MCP 环境

插件需要 MySQL 和 SSH 两个 MCP Server。安装后查看 `CLAUDE.md` 获取详细配置指引。

### 使用 `diag` 技能

当出现以下场景时使用：

- 用户反馈服务器报错
- 需要排查线上异常
- 需要基于日志、代码、数据库做完整诊断

技能说明见 [skills/diag/SKILL.md]

### 3. 维护只读权限

如需在数据库或服务器上创建诊断专用只读账号，可参考：

- [scripts/create_mysql_readonly_user.sql]
- [scripts/create_readonly_user.sh]

## 安全说明

当前仓库的 [mcp/.mcp.json]仅保留脱敏模板。实际使用时，建议：

- 不在公开仓库中提交真实账号密码。
- 优先通过本地环境变量或私有配置文件注入敏感信息。
- 定期轮换只读账号密码。

## 后续建议

如果你准备长期维护这个项目，下一步建议补充：

- 更明确的环境初始化说明
- `diag` 技能的示例输入与示例诊断报告
- 替换 `liuxin@example.com` 为真实邮箱