#!/bin/bash

#===============================================================================
#                              配置区域（请修改以下配置）
#===============================================================================
# 用户名（必填）
USERNAME="readonly_user"

# 密码（必填）
PASSWORD="your-password"

# SSH公钥（可选，不填则使用密码登录）
SSH_KEY=""

# 项目配置列表（支持多个项目）
# 格式: "项目路径|日志文件1,日志文件2,...|jar文件1,jar文件2,..."
# 说明:
#   - 项目路径: 项目所在的目录
#   - 日志文件: 只读用户可查看的日志文件（逗号分隔，相对路径）
PROJECTS=(
    # 添加更多项目示例:
    # "/home/project1|app.log,error.log|app.jar",
    # "/home/project2|app.log,error.log|app.jar"
)

# Arthas安装路径（可选，默认会自动查找）
ARTHAS_PATH="/home"

#===============================================================================
#                              以下内容无需修改
#===============================================================================

set -e

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# 检查是否以root运行
if [[ $EUID -ne 0 ]]; then
    log_error "此脚本必须以 root 权限运行"
    log_error "请使用: sudo bash $0"
    exit 1
fi

# 验证必填项
if [[ -z "${USERNAME}" ]]; then
    log_error "错误: 请在脚本开头设置 USERNAME"
    exit 1
fi

if [[ -z "${PASSWORD}" ]]; then
    log_error "错误: 请在脚本开头设置 PASSWORD"
    exit 1
fi

if [[ ${#PROJECTS[@]} -eq 0 ]]; then
    log_error "错误: 请在脚本开头设置 PROJECTS 配置"
    exit 1
fi

log_info "=========================================="
log_info "开始创建受限只读账户: ${USERNAME}"
log_info "=========================================="

#-------------------------------------------------------------------------------
# 1. 创建用户
#-------------------------------------------------------------------------------
if id "${USERNAME}" &>/dev/null; then
    log_warn "用户 ${USERNAME} 已存在，将更新配置..."
    # 更新密码
    echo "${USERNAME}:${PASSWORD}" | chpasswd
    log_info "密码已更新"
else
    useradd -m -s /bin/bash "${USERNAME}"
    echo "${USERNAME}:${PASSWORD}" | chpasswd
    log_info "用户 ${USERNAME} 创建成功"
fi

#-------------------------------------------------------------------------------
# 2. 清理旧ACL权限（如果存在）
#-------------------------------------------------------------------------------
log_info "清理旧的ACL权限..."
for project_config in "${PROJECTS[@]}"; do
    project_dir=$(echo "$project_config" | cut -d'|' -f1)
    if [[ -d "$project_dir" ]]; then
        # 移除该用户的ACL权限
        setfacl -R -x u:${USERNAME} "$project_dir" 2>/dev/null || true
        setfacl -R -x d:u:${USERNAME} "$project_dir" 2>/dev/null || true
    fi
done

#-------------------------------------------------------------------------------
# 3. 设置父目录执行权限（关键！否则无法进入子目录）
#-------------------------------------------------------------------------------
log_info "设置父目录执行权限..."

# 给 /home 目录执行权限
setfacl -m u:${USERNAME}:--x /home 2>/dev/null || true
log_info "  - 父目录执行权限: /home"

# 收集所有项目的父目录（使用关联数组去重）
declare -A parent_dirs
for project_config in "${PROJECTS[@]}"; do
    project_dir=$(echo "$project_config" | cut -d'|' -f1)

    # 递归向上获取所有父目录（直到 /home）
    current=$(dirname "$project_dir")
    while [[ "$current" != "/" && "$current" != "/home" ]]; do
        parent_dirs["$current"]=1
        current=$(dirname "$current")
    done
done

# 设置父目录执行权限
for dir in "${!parent_dirs[@]}"; do
    if [[ -d "$dir" ]]; then
        setfacl -m u:${USERNAME}:--x "$dir" 2>/dev/null || true
        log_info "  - 父目录执行权限: $dir"
    fi
done

#-------------------------------------------------------------------------------
# 4. 设置精细化ACL权限
#-------------------------------------------------------------------------------
log_info "配置精细化ACL权限..."

# 存储所有允许访问的路径（用于生成帮助信息）
ALLOWED_LOGS=""
ALLOWED_JARS=""

for project_config in "${PROJECTS[@]}"; do
    IFS='|' read -r project_dir log_files jar_files <<< "$project_config"

    if [[ ! -d "$project_dir" ]]; then
        log_warn "项目目录不存在: $project_dir，跳过"
        continue
    fi

    log_info "处理项目: $project_dir"

    # 4.1 给项目目录设置执行权限（进入目录需要）
    setfacl -m u:${USERNAME}:--x "$project_dir" 2>/dev/null || true
    log_info "  - 目录执行权限: $project_dir"

    # 4.2 给日志文件设置只读权限
    if [[ -n "$log_files" ]]; then
        IFS=',' read -ra logs <<< "$log_files"
        for log_file in "${logs[@]}"; do
            log_path="${project_dir}/${log_file}"
            if [[ -f "$log_path" ]]; then
                setfacl -m u:${USERNAME}:r-- "$log_path" 2>/dev/null || true
                ALLOWED_LOGS="${ALLOWED_LOGS}  - ${log_path}\n"
                log_info "  - 日志只读: $log_file"
            else
                log_warn "  - 日志文件不存在: $log_path"
            fi
        done
    fi

    # 4.3 给jar文件设置只读权限（Arthas需要读取jar）
    if [[ -n "$jar_files" ]]; then
        IFS=',' read -ra jars <<< "$jar_files"
        for jar_file in "${jars[@]}"; do
            jar_path="${project_dir}/${jar_file}"
            if [[ -f "$jar_path" ]]; then
                setfacl -m u:${USERNAME}:r-- "$jar_path" 2>/dev/null || true
                ALLOWED_JARS="${ALLOWED_JARS}  - ${jar_path}\n"
                log_info "  - JAR只读: $jar_file"
            else
                log_warn "  - JAR文件不存在: $jar_path"
            fi
        done
    fi
done

#-------------------------------------------------------------------------------
# 5. 配置受限Shell环境（使用 rbash）
#-------------------------------------------------------------------------------
log_info "配置受限Shell环境..."

# 使用系统的 rbash（受限 bash）
if [[ ! -x /bin/rbash ]]; then
    log_info "创建 rbash 链接..."
    ln -sf /bin/bash /bin/rbash
fi

# 设置用户 shell 为 rbash
usermod -s /bin/rbash "${USERNAME}"
log_info "用户 Shell 已设置为 /bin/rbash"

#-------------------------------------------------------------------------------
# 6. 配置用户环境（限制 PATH）
#-------------------------------------------------------------------------------
log_info "配置用户环境..."
USER_HOME="/home/${USERNAME}"

# 创建受限的 PATH 环境，只允许基本查看命令
cat > "${USER_HOME}/.bashrc" << 'BASHRC'
# 受限环境 - 仅允许文件查看命令
export PATH=/usr/local/bin:/usr/bin:/bin
export HOME=/home/readonly_user
unset HISTFILE
PS1='[\u@\h \W]\$ '

# 安全别名
alias ll='ls -la'
alias la='ls -A'
alias l='ls -CF'
BASHRC

cat > "${USER_HOME}/.bash_profile" << 'BASH_PROFILE'
[[ -f ~/.bashrc ]] && . ~/.bashrc
BASH_PROFILE

chown -R ${USERNAME}:${USERNAME} "${USER_HOME}"
chmod 700 "${USER_HOME}"

#-------------------------------------------------------------------------------
# 7. 配置 SSH 公钥
#-------------------------------------------------------------------------------
if [[ -n "${SSH_KEY}" ]]; then
    log_info "配置 SSH 公钥..."
    mkdir -p "${USER_HOME}/.ssh"
    echo "${SSH_KEY}" > "${USER_HOME}/.ssh/authorized_keys"
    chmod 700 "${USER_HOME}/.ssh"
    chmod 600 "${USER_HOME}/.ssh/authorized_keys"
    chown -R ${USERNAME}:${USERNAME} "${USER_HOME}/.ssh"
fi

#-------------------------------------------------------------------------------
# 8. 完成
#-------------------------------------------------------------------------------
log_info "=========================================="
log_info "账户创建完成！"
log_info "=========================================="
echo ""
log_info "用户名: ${USERNAME}"
log_info "密码: ${PASSWORD}"
echo ""
log_info "权限范围:"
echo -e "${ALLOWED_LOGS}"
echo -e "${ALLOWED_JARS}"
echo ""
log_info "测试命令:"
echo "  ssh ${USERNAME}@<服务器IP>"
echo ""
log_info "删除用户:"
echo "  sudo userdel -r ${USERNAME}"
echo "  sudo rm -f /etc/sudoers.d/${USERNAME}"
echo ""
log_info "清理ACL权限命令:"
for project_config in "${PROJECTS[@]}"; do
    project_dir=$(echo "$project_config" | cut -d'|' -f1)
    echo "  setfacl -R -x u:${USERNAME} $project_dir"
done