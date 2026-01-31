#!/bin/bash

# YouTube Whisper MCP - GitHub 部署脚本
# 使用方法:
# 1. 先运行: gh auth login
# 2. 再运行: ./deploy-to-github.sh

set -e

echo "🚀 YouTube Whisper MCP - GitHub 部署脚本"
echo "========================================="
echo ""

# 颜色定义
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# 函数：打印彩色消息
print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# 检查是否在项目根目录
if [ ! -f "package.json" ]; then
    print_error "错误：请在 youtube-whisper-mcp 目录下运行此脚本"
    exit 1
fi

# 步骤 1: 检查 GitHub CLI
print_info "步骤 1: 检查 GitHub CLI..."
if ! command -v gh &> /dev/null; then
    print_warning "GitHub CLI 未安装，正在安装..."
    if [[ "$OSTYPE" == "darwin"* ]]; then
        brew install gh
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        # 安装 GitHub CLI
        curl -fsSL https://cli.github.com/packages/githubcli-archive-stable.deb -o /tmp/gh.deb
        sudo dpkg -i /tmp/gh.deb || apt install -f -y
        rm /tmp/gh.deb
    else
        print_error "不支持的操作系统，请手动安装 GitHub CLI"
        exit 1
    fi
fi
print_success "GitHub CLI 已安装"

# 步骤 2: GitHub 登录
print_info "步骤 2: GitHub 登录..."
if ! gh auth status &> /dev/null; then
    print_info "请登录 GitHub..."
    gh auth login -w
else
    print_success "已登录 GitHub: $(gh auth status | head -1)"
fi

# 步骤 3: 获取用户信息
print_info "步骤 3: 获取 GitHub 用户信息..."
GITHUB_USER=$(gh api user --jq '.login')
GITHUB_NAME=$(gh api user --jq '.name')
print_success "用户名: $GITHUB_USER"
print_success "全名: $GITHUB_NAME"

# 步骤 4: 创建 GitHub 仓库
REPO_NAME="youtube-whisper-mcp"
REPO_DESCRIPTION="YouTube Video Summarizer MCP Server using Whisper for speech-to-text. Supports videos without captions."

print_info "步骤 4: 创建 GitHub 仓库 ($REPO_NAME)..."

# 检查仓库是否已存在
if gh repo view "$GITHUB_USER/$REPO_NAME" &> /dev/null; then
    print_warning "仓库已存在: $GITHUB_USER/$REPO_NAME"
    READ_EXISTS=true
else
    # 创建仓库（私有）
    gh repo create "$REPO_NAME" \
        --description "$REPO_DESCRIPTION" \
        --public \
        --template=default \
        --clone=false
    
    print_success "仓库创建成功: https://github.com/$GITHUB_USER/$REPO_NAME"
    READ_EXISTS=false
fi

# 步骤 5: 初始化 Git
print_info "步骤 5: 初始化 Git 仓库..."
if [ ! -d ".git" ]; then
    git init
    print_success "Git 仓库已初始化"
else
    print_warning "Git 仓库已存在"
fi

# 步骤 6: 配置 Git
print_info "步骤 6: 配置 Git..."
git config user.name "$GITHUB_NAME"
git config user.email "$GITHUB_USER@users.noreply.github.com"
print_success "Git 配置完成"

# 步骤 7: 创建初始提交
print_info "步骤 7: 创建初始提交..."

# 添加所有文件（排除 .gitignore 中的文件）
git add .

# 创建提交
COMMIT_MSG="Initial commit: YouTube Whisper MCP Server

Features:
- YouTube video summarization using Whisper speech-to-text
- Works even without video captions
- Supports Chinese and English
- MCP protocol integration
- Complete cross-platform setup guide

Files:
- server.js: MCP server core
- SETUP-GUIDE.md: Cross-platform deployment guide
- README.md: Documentation
- package.json: Node.js dependencies

See SETUP-GUIDE.md for installation instructions."

git commit -m "$COMMIT_MSG"
print_success "提交已创建"

# 步骤 8: 添加远程仓库
print_info "步骤 8: 添加远程仓库..."
git remote remove origin 2>/dev/null || true
git remote add origin "https://github.com/$GITHUB_USER/$REPO_NAME.git"
print_success "远程仓库已添加: https://github.com/$GITHUB_USER/$REPO_NAME.git"

# 步骤 9: 推送代码
print_info "步骤 9: 推送代码到 GitHub..."
git branch -M main
git push -u origin main

if [ $? -eq 0 ]; then
    print_success "代码已成功推送到 GitHub!"
    echo ""
    echo "🎉 部署完成!"
    echo ""
    echo "📦 仓库地址: https://github.com/$GITHUB_USER/$REPO_NAME"
    echo "📖 文档地址: https://github.com/$GITHUB_USER/$REPO_NAME/blob/main/README.md"
    echo "🔧 配置指南: https://github.com/$GITHUB_USER/$REPO_NAME/blob/main/SETUP-GUIDE.md"
    echo ""
    print_info "下一步操作:"
    echo "1. 在 GitHub 上设置仓库描述和主题"
    echo "2. 添加 Topics: mcp-server, youtube, whisper, ai, speech-to-text"
    echo "3. 启用 Issues 功能"
    echo "4. （可选）添加 LICENSE 文件"
else
    print_error "推送失败，请检查网络连接或权限"
    exit 1
fi

echo ""
print_success "感谢您使用 YouTube Whisper MCP!"
