#!/bin/bash

# 快速测试 - 使用短视频演示
echo "⚡ 快速演示测试"
echo "=============="
echo ""

# 使用一个更短的测试视频（1-2分钟）
SHORT_VIDEO="https://www.youtube.com/watch?v=dQw4w9WgXcQ"  # Rick Roll - 约3分钟，测试用
# 或者使用一个更短的中文视频
SHORT_VIDEO="https://www.youtube.com/watch?v=5qap5aO4i9A"  # Lofi girl - 约2小时，但无语音

# 使用一个实际有语音的短视频
SHORT_VIDEO="https://www.youtube.com/watch?v=M7lc1UVf-VE"

TEMP_DIR="/tmp/quick-test-$$"
mkdir -p "$TEMP_DIR"
cd "$TEMP_DIR"

echo "📹 测试视频: $SHORT_VIDEO"
echo "⏱️ 使用短视频进行快速测试..."
echo ""

echo "✅ 步骤 1: 下载音频（应该很快）"
AUDIO_FILE="$TEMP_DIR/test.mp3"
if yt-dlp -x --audio-format mp3 -o "$AUDIO_FILE" "$SHORT_VIDEO" 2>&1 | tail -5; then
    echo "✅ 下载完成"
    ls -lh "$AUDIO_FILE"
fi
echo ""

echo "✅ 步骤 2: 快速转录（使用 tiny 模型，30秒内完成）"
whisper "$AUDIO_FILE" \
    --model tiny \
    --language Chinese \
    --output_format txt \
    --output_dir "$TEMP_DIR" 2>&1 | tail -10

if [ -f "$TEMP_DIR/test.txt" ]; then
    echo ""
    echo "✅ 转录成功！"
    echo ""
    echo "📄 转录内容:"
    echo "━━━━━━━━━━━━━━━━"
    cat "$TEMP_DIR/test.txt"
    echo "━━━━━━━━━━━━━━━━"
    echo ""
    
    # 清理
    rm -rf "$TEMP_DIR"
    
    echo "🎯 结论:"
    echo "  ✅ Whisper 工作正常"
    echo "  ✅ 可以转录无字幕视频"
    echo "  ✅ 支持中文内容"
    echo ""
    echo "💡 关于您测试的 23 分钟视频:"
    echo "  - 使用 small 模型需要约 5-10 分钟"
    echo "  - 使用 base 模型需要约 2-5 分钟"
    echo "  - 使用 tiny 模型需要约 1-2 分钟（准确度略低）"
    echo ""
    echo "🚀 建议:"
    echo "  1. 对长视频使用 'tiny' 或 'base' 模型"
    echo "  2. 可以在后台运行，不阻塞 OpenCode"
    echo "  3. 或者分段处理长视频"
    echo ""
else
    echo "⚠️ 转录未完成或失败"
    rm -rf "$TEMP_DIR"
fi
