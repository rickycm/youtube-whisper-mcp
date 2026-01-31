# YouTube Whisper MCP - 多环境配置指南

本文档详细说明如何在不同电脑或环境中配置和使用 YouTube Whisper MCP 服务。

## 目录

1. [Windows 系统配置](#windows-系统配置)
2. [macOS 系统配置](#macos-系统配置)
3. [Linux 系统配置](#linux-系统配置)
4. [Docker 容器化部署](#docker-容器化部署)
5. [OpenCode 集成配置](#opencode-集成配置)
6. [常见问题排查](#常见问题排查)
7. [自动化脚本](#自动化脚本)

---

## 前置要求

### 所有系统必备

在安装 MCP 服务器之前，必须先安装以下工具：

#### 必需工具

1. **Node.js** (版本 >= 18.0.0)
   - 检查方式: `node --version`
   - 官网: https://nodejs.org/

2. **yt-dlp** (YouTube 下载工具)
   - macOS: `brew install yt-dlp`
   - Windows: `choco install yt-dlp`
   - Linux: `sudo apt install yt-dlp`

3. **FFmpeg** (音频处理)
   - macOS: `brew install ffmpeg`
   - Windows: `choco install ffmpeg`
   - Linux: `sudo apt install ffmpeg`

4. **Whisper** (语音识别)
   - macOS: `brew install whisper`
   - Windows/Linux: `pip install openai-whisper`

#### 可选工具

5. **Git** (版本控制)
   - 用于克隆代码仓库

---

## Windows 系统配置

### 步骤 1: 安装 Node.js

1. 访问 https://nodejs.org/
2. 下载 LTS 版本（推荐 20.x 或 22.x）
3. 运行安装程序
4. 验证安装：
   ```cmd
   node --version
   npm --version
   ```

### 步骤 2: 安装前置依赖

**方法 A: 使用 Chocolatey（推荐）**

```cmd
:: 安装 Chocolatey（如果未安装）
@"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -Command "iex ((New-Object System.Net.WebClient).DownloadString('https://chocolatey.org/install.ps1'))" && SET "PATH=%PATH%;%ALLUSERSPROFILE%\chocolatey\bin"

:: 安装依赖
choco install -y yt-dlp ffmpeg python3

:: 安装 Whisper
pip install --user openai-whisper
```

**方法 B: 手动安装**

```cmd
:: 1. 安装 yt-dlp
pip install --user yt-dlp

:: 2. 安装 ffmpeg
choco install ffmpeg

:: 3. 安装 Whisper
pip install --user openai-whisper
```

### 步骤 3: 验证依赖

```cmd
:: 检查所有依赖
where yt-dlp
where ffmpeg
where whisper
python -c "import whisper; print('Whisper version:', whisper.__version__)"
```

### 步骤 4: 安装 MCP 服务器

**方法 A: 从 GitHub 克隆**

```cmd
:: 克隆项目
git clone https://github.com/your-username/youtube-whisper-mcp.git
cd youtube-whisper-mcp

:: 安装依赖
npm install

:: 测试运行
npm test
```

**方法 B: 直接下载使用**

```cmd
:: 下载项目压缩包
curl -L https://github.com/your-username/youtube-whisper-mcp/archive/main.zip -o youtube-whisper-mcp.zip
unzip youtube-whisper-mcp.zip
cd youtube-whisper-mcp-main

:: 安装依赖
npm install
```

### 步骤 5: 配置环境变量（可选）

如果遇到路径问题，添加以下环境变量：

```cmd
:: 设置用户环境变量
setx PATH "%PATH%;%APPDATA%\Python\Python3xx\Scripts"
setx PATH "%PATH%;%USERPROFILE%\AppData\Local\Microsoft\WindowsApps"
```

---

## macOS 系统配置

### 步骤 1: 安装 Homebrew

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

### 步骤 2: 安装前置依赖

```bash
# 安装基础工具
brew install node
brew install yt-dlp
brew install ffmpeg
brew install whisper
```

### 步骤 3: 验证安装

```bash
# 检查版本
node --version
yt-dlp --version
ffmpeg -version
whisper --help | head -5
```

### 步骤 4: 安装 MCP 服务器

```bash
# 克隆项目
git clone https://github.com/your-username/youtube-whisper-mcp.git
cd youtube-whisper-mcp

# 安装依赖
npm install

# 测试
npm test
```

### 步骤 5: 设置权限（如需要）

```bash
# 如果遇到权限问题
sudo npm install -g ./
```

---

## Linux 系统配置

### Ubuntu/Debian

```bash
# 更新系统
sudo apt update && sudo apt upgrade -y

# 安装 Node.js
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt-get install -y nodejs

# 安装依赖
sudo apt install -y yt-dlp ffmpeg python3-pip

# 安装 Whisper
pip3 install --user openai-whisper

# 添加到 PATH（如果需要）
echo 'export PATH="$PATH:$(python3 -m site --user-base)/bin"' >> ~/.bashrc
source ~/.bashrc
```

### CentOS/RHEL

```bash
# 安装 Node.js
curl -fsSL https://rpm.nodesource.com/setup_20.x | sudo bash -
sudo yum install -y nodejs

# 安装依赖
sudo yum install -y yt-dlp ffmpeg

# 安装 Whisper
pip3 install --user openai-whisper
```

### 验证安装

```bash
# 检查所有依赖
node --version
yt-dlp --version
ffmpeg -version
whisper --help | head -5
```

---

## Docker 容器化部署

### 方案 1: 使用官方镜像

```dockerfile
# Dockerfile
FROM node:20-alpine

# 安装系统依赖
RUN apk add --no-cache python3 ffmpeg yt-dlp

# 安装 Python 依赖
RUN pip3 install --no-cache-dir openai-whisper

# 设置工作目录
WORKDIR /app

# 复制项目文件
COPY . .

# 安装 Node 依赖
RUN npm install

# 运行 MCP 服务器
CMD ["node", "server.js"]
```

**构建和运行：**

```bash
# 构建镜像
docker build -t youtube-whisper-mcp .

# 运行容器
docker run -v $(pwd)/data:/app/data youtube-whisper-mcp
```

### 方案 2: 使用 Docker Compose

```yaml
# docker-compose.yml
version: '3.8'

services:
  youtube-whisper:
    build: .
    container_name: youtube-whisper-mcp
    volumes:
      - ./config:/app/config
      - ./data:/app/data
    environment:
      - NODE_ENV=production
    restart: unless-stopped

  opencode:
    image: opencode/opencode:latest
    volumes:
      - ./opencode-config.json:/home/user/.config/opencode/opencode.json
    depends_on:
      - youtube-whisper
    environment:
      - MCP_SERVER_URL=http://youtube-whisper:3000
```

**启动：**

```bash
docker-compose up -d
```

### 方案 3: 使用预构建镜像

```bash
# 拉取镜像
docker pull your-username/youtube-whisper-mcp:latest

# 运行
docker run -p 3000:3000 \
  -v $(pwd)/data:/app/data \
  your-username/youtube-whisper-mcp:latest
```

---

## OpenCode 集成配置

### 方法 1: 本地文件路径

在 OpenCode 配置文件中添加：

```json
{
  "mcpServers": {
    "youtube-whisper": {
      "command": "node",
      "args": ["/full/path/to/youtube-whisper-mcp/server.js"]
    }
  }
}
```

### 方法 2: 使用 npx

```json
{
  "mcpServers": {
    "youtube-whisper": {
      "command": "npx",
      "args": ["-y", "youtube-whisper-mcp"]
    }
  }
}
```

### 方法 3: Docker 容器方式

```json
{
  "mcpServers": {
    "youtube-whisper": {
      "command": "docker",
      "args": [
        "run", "-i", "--rm",
        "-v", "/path/to/data:/app/data",
        "your-username/youtube-whisper-mcp"
      ]
    }
  }
}
```

### OpenCode 配置文件位置

| 系统 | 配置文件路径 |
|------|-------------|
| macOS | `~/.config/opencode/opencode.json` |
| Linux | `~/.config/opencode/opencode.json` |
| Windows | `%APPDATA%\opencode\opencode.json` |

---

## 常见问题排查

### 问题 1: "command not found" 错误

**症状：** 运行 `whisper`、`yt-dlp` 等命令时提示找不到

**解决方案：**

```bash
# 检查安装位置
which whisper
which yt-dlp

# 如果未找到，添加到 PATH
export PATH="$PATH:$(which whisper | xargs dirname)"
export PATH="$PATH:$(which yt-dlp | xargs dirname)"
```

### 问题 2: Whisper 模型下载失败

**症状：** 首次运行 Whisper 时卡住或报错

**解决方案：**

```bash
# 手动下载模型
whisper --model base --download-weights

# 或指定模型目录
whisper --model_dir /path/to/models audio.mp3
```

### 问题 3: 内存不足错误

**症状：** 处理长视频时内存溢出

**解决方案：**

```bash
# 使用较小的模型
whisper audio.mp3 --model tiny

# 或分段处理
ffmpeg -i audio.mp3 -f segment -segment_time 300 part_%03d.mp3
whisper part_000.mp3 --model tiny
whisper part_001.mp3 --model tiny
```

### 问题 4: 权限被拒绝

**症状：** `EACCES: permission denied` 错误

**解决方案：**

```bash
# Linux/macOS
sudo chmod +x server.js
sudo npm install -g ./

# Windows（以管理员身份运行 PowerShell）
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### 问题 5: Python 版本冲突

**症状：** `ModuleNotFoundError: No module named 'whisper'`

**解决方案：**

```bash
# 创建虚拟环境
python3 -m venv whisper-env
source whisper-env/bin/activate  # Linux/macOS
# 或
whisper-env\Scripts\activate      # Windows

# 安装依赖
pip install openai-whisper
```

---

## 自动化脚本

### 快速安装脚本（macOS/Linux）

```bash
#!/bin/bash
# save as install-youtube-mcp.sh

set -e

echo "🚀 开始安装 YouTube Whisper MCP..."

# 1. 安装 Homebrew（如果需要）
if ! command -v brew &> /dev/null; then
    echo "📦 安装 Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# 2. 安装系统依赖
echo "📦 安装系统依赖..."
brew install node yt-dlp ffmpeg whisper

# 3. 克隆项目
echo "📦 克隆 MCP 服务器项目..."
if [ -d "youtube-whisper-mcp" ]; then
    cd youtube-whisper-mcp
    git pull
else
    git clone https://github.com/your-username/youtube-whisper-mcp.git
    cd youtube-whisper-mcp
fi

# 4. 安装 Node 依赖
echo "📦 安装 Node.js 依赖..."
npm install

# 5. 验证安装
echo "✅ 验证安装..."
npm test

echo ""
echo "🎉 安装完成！"
echo ""
echo "📝 下一步："
echo "1. 编辑 OpenCode 配置文件"
echo "2. 添加 MCP 服务器配置"
echo "3. 重启 OpenCode"
echo ""
echo "📖 详细文档：https://github.com/your-username/youtube-whisper-mcp/blob/main/README.md"
```

### 快速安装脚本（Windows）

```powershell
# save as install-youtube-mcp.ps1

Write-Host "🚀 开始安装 YouTube Whisper MCP..." -ForegroundColor Green

# 1. 安装 Chocolatey（如果需要）
if (!(Get-Command choco -ErrorAction SilentlyContinue)) {
    Write-Host "📦 安装 Chocolatey..." -ForegroundColor Yellow
    Set-ExecutionPolicy Bypass -Scope Process -Force
    iex ((New-Object System.Net.WebClient).DownloadString('https://chocolatey.org/install.ps1'))
}

# 2. 安装依赖
Write-Host "📦 安装系统依赖..." -ForegroundColor Yellow
choco install -y nodejs-lts yt-dlp ffmpeg python3

# 3. 安装 Whisper
Write-Host "📦 安装 Whisper..." -ForegroundColor Yellow
pip install --user openai-whisper

# 4. 克隆项目
Write-Host "📦 克隆 MCP 服务器项目..." -ForegroundColor Yellow
if (Test-Path "youtube-whisper-mcp") {
    Set-Location youtube-whisper-mcp
    git pull
} else {
    git clone https://github.com/your-username/youtube-whisper-mcp.git
    Set-Location youtube-whisper-mcp
}

# 5. 安装 Node 依赖
Write-Host "📦 安装 Node.js 依赖..." -ForegroundColor Yellow
npm install

# 6. 验证
Write-Host "✅ 验证安装..." -ForegroundColor Yellow
npm test

Write-Host ""
Write-Host "🎉 安装完成！" -ForegroundColor Green
Write-Host ""
Write-Host "📝 下一步：" -ForegroundColor Cyan
Write-Host "1. 编辑 OpenCode 配置文件" -ForegroundColor White
Write-Host "2. 添加 MCP 服务器配置" -ForegroundColor White
Write-Host "3. 重启 OpenCode" -ForegroundColor White
```

### 一键测试脚本

```bash
#!/bin/bash
# save as test-youtube-mcp.sh

# 测试视频
TEST_VIDEO="https://www.youtube.com/watch?v=dQw4w9WgXcQ"

echo "🧪 测试 YouTube Whisper MCP..."
echo "📹 测试视频: $TEST_VIDEO"
echo ""

# 创建临时目录
TEMP_DIR="/tmp/youtube-mcp-test-$(date +%s)"
mkdir -p "$TEMP_DIR"
cd "$TEMP_DIR"

# 下载音频
echo "📥 下载音频..."
yt-dlp -x --audio-format mp3 -o "test.mp3" "$TEST_VIDEO"

# 转录
echo "🎤 转录音频..."
whisper test.mp3 --model tiny --language Chinese --output_format txt

# 检查结果
if [ -f "test.txt" ]; then
    echo "✅ 转录成功！"
    echo "📊 字符数: $(wc -c < test.txt)"
    echo ""
    echo "📄 预览（前 200 字）:"
    head -c 200 test.txt
    echo "..."
    echo ""
    echo "🎉 测试通过！"
else
    echo "❌ 转录失败"
    exit 1
fi

# 清理
rm -rf "$TEMP_DIR"
```

---

## 环境对比表

| 特性 | Windows | macOS | Linux | Docker |
|------|---------|-------|-------|--------|
| **安装难度** | ⭐⭐⭐ | ⭐⭐ | ⭐⭐ | ⭐⭐⭐ |
| **性能** | ⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐ |
| **便携性** | ⭐⭐ | ⭐⭐ | ⭐⭐ | ⭐⭐⭐⭐⭐ |
| **资源占用** | 高 | 中 | 低 | 中 |
| **推荐场景** | 个人使用 | 日常开发 | 服务器部署 | 团队协作 |

---

## 生产环境部署建议

### 1. 使用 PM2 管理进程

```bash
# 安装 PM2
npm install -g pm2

# 启动 MCP 服务器
pm2 start server.js --name "youtube-whisper-mcp"

# 设置开机自启
pm2 startup
pm2 save
```

### 2. 配置日志和监控

```json
// pm2.config.json
{
  "apps": [{
    "name": "youtube-whisper-mcp",
    "script": "server.js",
    "instances": "max",
    "exec_mode": "cluster",
    "watch": false,
    "max_memory_restart": "500M",
    "env": {
      "NODE_ENV": "production",
      "LOG_LEVEL": "info"
    },
    "log_file": "/var/log/youtube-whisper-mcp/app.log",
    "out_file": "/var/log/youtube-whisper-mcp/out.log",
    "error_file": "/var/log/youtube-whisper-mcp/error.log"
  }]
}
```

### 3. Nginx 反向代理

```nginx
# /etc/nginx/sites-available/youtube-whisper
server {
    listen 3000;
    server_name your-server.com;

    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
    }
}
```

---

## 联系方式

- **GitHub**: https://github.com/your-username/youtube-whisper-mcp
- **文档**: https://github.com/your-username/youtube-whisper-mcp/blob/main/README.md
- **问题反馈**: https://github.com/your-username/youtube-whisper-mcp/issues

---

**最后更新**: 2026年1月31日
**作者**: AI Assistant
**许可证**: MIT
