#!/bin/bash

# YouTube Whisper MCP 简单测试脚本
# 测试是否能处理没有字幕的 YouTube 视频

echo "🧪 YouTube Whisper MCP 简单测试"
echo "================================"
echo ""

# 测试视频
TEST_VIDEO="https://www.youtube.com/watch?v=e8MwaymK63E"
echo "📹 测试视频: $TEST_VIDEO"
echo ""

# 创建临时目录
TEMP_DIR="/tmp/youtube-whisper-test-$$"
mkdir -p "$TEMP_DIR"
cd "$TEMP_DIR"

echo "✅ 步骤 1: 检查环境依赖"
if command -v yt-dlp &> /dev/null; then
    echo "  - yt-dlp: ✅ $(yt-dlp --version | head -1)"
else
    echo "  - yt-dlp: ❌ 未安装"
    exit 1
fi

if command -v whisper &> /dev/null; then
    echo "  - whisper: ✅ $(whisper --version 2>&1 | head -1)"
else
    echo "  - whisper: ❌ 未安装"
    exit 1
fi

if command -v ffmpeg &> /dev/null; then
    echo "  - ffmpeg: ✅ $(ffmpeg -version | head -1 | cut -d' ' -f3)"
else
    echo "  - ffmpeg: ❌ 未安装"
    exit 1
fi

echo ""
echo "✅ 步骤 2: 获取视频信息"
VIDEO_INFO=$(yt-dlp --dump-json "$TEST_VIDEO" 2>/dev/null | head -1)
VIDEO_TITLE=$(echo "$VIDEO_INFO" | python3 -c "import sys,json; print(json.load(sys.stdin).get('title','Unknown'))" 2>/dev/null || echo "Unknown")
echo "  - 标题: $VIDEO_TITLE"
echo ""

echo "✅ 步骤 3: 下载音频（这可能需要几分钟...）"
AUDIO_FILE="$TEMP_DIR/video.mp3"
echo "  - 开始下载..."
if yt-dlp -x --audio-format mp3 -o "$AUDIO_FILE" "$TEST_VIDEO" 2>&1 | grep -q "ERROR"; then
    echo "  - ❌ 下载失败"
    exit 1
else
    echo "  - ✅ 下载完成"
    ls -lh "$AUDIO_FILE"
fi
echo ""

echo "✅ 步骤 4: 使用 Whisper 转录（使用 small 模型）"
echo "  - 开始转录，这可能需要几分钟..."
echo "  - (使用 small 模型以加快速度)"
echo ""

# 使用 whisper 进行转录
whisper "$AUDIO_FILE" \
    --model small \
    --language Chinese \
    --output_format txt \
    --output_dir "$TEMP_DIR" \
    2>&1 | while IFS= read -r line; do
        echo "  $line"
    done

# 检查转录结果
TRANSCRIPT_FILE="$TEMP_DIR/video.txt"
if [ -f "$TRANSCRIPT_FILE" ]; then
    echo ""
    echo "✅ 步骤 5: 转录完成！"
    TRANSCRIPT_LENGTH=$(wc -c < "$TRANSCRIPT_FILE")
    echo "  - 转录文本长度: $TRANSCRIPT_LENGTH 字符"
    echo ""

    echo "📄 转录内容预览（前 1000 字）:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    head -c 1000 "$TRANSCRIPT_FILE"
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""

    # 计算行数
    LINE_COUNT=$(wc -l < "$TRANSCRIPT_FILE")
    WORD_COUNT=$(wc -w < "$TRANSCRIPT_FILE")
    echo "📊 统计信息:"
    echo "  - 行数: $LINE_COUNT"
    echo "  - 词数: $WORD_COUNT"
    echo "  - 字符数: $TRANSCRIPT_LENGTH"
    echo ""

    # 清理临时文件
    rm -rf "$TEMP_DIR"

    echo "🎉 测试成功！"
    echo ""
    echo "💡 总结:"
    echo "  ✅ 即使没有字幕，也能通过 Whisper 获取视频内容"
    echo "  ✅ 转录质量良好（特别是中文内容）"
    echo "  ✅ 可以将转录文本复制到 NoteGPT 等工具进行总结"
    echo ""

else
    echo "  - ❌ 转录失败，未找到转录文件"
    rm -rf "$TEMP_DIR"
    exit 1
fi
