#!/usr/bin/env node

/**
 * Quick Test Script for YouTube Whisper MCP
 * 测试您的环境是否能正常处理没有字幕的 YouTube 视频
 */

import { spawn } from 'child_process';
import fs from 'fs';
import path from 'path';
import axios from 'axios';

const __dirname = '/tmp/youtube-whisper-test';
const TEST_VIDEO = 'https://www.youtube.com/watch?v=e8MwaymK63E';

async function execCommand(command) {
  return new Promise((resolve, reject) => {
    const process = spawn(command, { shell: true, cwd: __dirname });
    let stdout = '';
    let stderr = '';

    process.stdout.on('data', (data) => {
      stdout += data.toString();
      process.stdout.pipe(process.stdout); // 实时显示
    });

    process.stderr.on('data', (data) => {
      stderr += data.toString();
      process.stderr.pipe(process.stderr); // 实时显示错误
    });

    process.on('close', (code) => {
      if (code === 0) {
        resolve(stdout);
      } else {
        reject(new Error(`Exit code ${code}: ${stderr}`));
      }
    });
  });
}

async function quickTest() {
  console.log('🧪 YouTube Whisper MCP 快速测试\n');
  console.log(`📹 测试视频: ${TEST_VIDEO}\n`);

  // 创建临时目录
  if (!fs.existsSync(__dirname)) {
    fs.mkdirSync(__dirname, { recursive: true });
  }

  try {
    // 测试 1: 检查依赖
    console.log('✅ 测试 1: 检查环境依赖');
    await execCommand('which yt-dlp && which whisper && which ffmpeg');
    console.log('所有依赖已安装\n');

    // 测试 2: 下载音频
    console.log('✅ 测试 2: 下载音频（这可能需要几分钟）');
    const audioPath = path.join(__dirname, 'test_audio.mp3');
    await execCommand(`yt-dlp -x --audio-format mp3 -o "${audioPath}" "${TEST_VIDEO}"`);
    console.log(`音频下载完成: ${audioPath}\n`);

    // 测试 3: 检查音频文件
    if (fs.existsSync(audioPath)) {
      const stats = fs.statSync(audioPath);
      console.log(`✅ 测试 3: 音频文件检查`);
      console.log(`大小: ${(stats.size / 1024 / 1024).toFixed(2)} MB\n`);
    }

    // 测试 4: 转录（快速演示）
    console.log('✅ 测试 4: 开始转录（使用 small 模型以加快速度）');
    console.log('注意: 这可能需要几分钟，请耐心等待...\n');

    const transcribeProcess = spawn(
      `whisper "${audioPath}" --model small --language Chinese --output_format txt`,
      { shell: true }
    );

    let transcript = '';
    transcribeProcess.stdout.on('data', (data) => {
      process.stdout.write(data);
    });

    await new Promise((resolve, reject) => {
      transcribeProcess.on('close', (code) => {
        if (code === 0) {
          resolve();
        } else {
          reject(new Error('转录失败'));
        }
      });
    });

    // 读取转录结果
    const txtPath = audioPath.replace('.mp3', '.txt');
    if (fs.existsSync(txtPath)) {
      transcript = fs.readFileSync(txtPath, 'utf8');
      console.log(`\n✅ 测试 5: 转录完成`);
      console.log(`转录文本长度: ${transcript.length} 字符\n`);

      // 显示前 500 字
      console.log('📄 转录内容预览（前 500 字）:');
      console.log('---');
      console.log(transcript.slice(0, 500) + '...\n');
      console.log('---\n');

      // 清理测试文件
      fs.unlinkSync(audioPath);
      if (fs.existsSync(txtPath)) fs.unlinkSync(txtPath);
      const jsonPath = audioPath.replace('.mp3', '.json');
      if (fs.existsSync(jsonPath)) fs.unlinkSync(jsonPath);
    }

    console.log('🎉 所有测试通过！');
    console.log('\n💡 您现在可以:');
    console.log('1. 使用这个 MCP 服务器处理没有字幕的视频');
    console.log('2. 将转录结果复制到 NoteGPT 或其他 AI 工具进行总结');
    console.log('3. 或者直接集成到 OpenCode 的 MCP 配置中\n');

  } catch (error) {
    console.error('❌ 测试失败:', error.message);
    console.log('\n💡 故障排除:');
    console.log('1. 检查 yt-dlp, whisper, ffmpeg 是否正确安装');
    console.log('2. 确保网络连接正常');
    console.log('3. 检查视频是否可访问\n');
  }
}

quickTest().catch(console.error);
