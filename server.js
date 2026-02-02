import { McpServer, StdioServer } from '@modelcontextprotocol/sdk';
import { spawn } from 'child_process';
import fs from 'fs';
import path from 'path';
import axios from 'axios';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));

const server = new McpServer({
  name: 'youtube-whisper-summarizer',
  version: '1.0.0',
  description: 'Summarize YouTube videos using Whisper speech-to-text, even without captions'
});

// Helper function to execute commands
function execCommand(command, args) {
  return new Promise((resolve, reject) => {
    const process = spawn(command, args, { shell: true });
    let stdout = '';
    let stderr = '';

    process.stdout.on('data', (data) => {
      stdout += data.toString();
    });

    process.stderr.on('data', (data) => {
      stderr += data.toString();
    });

    process.on('close', (code) => {
      if (code === 0) {
        resolve(stdout);
      } else {
        reject(new Error(`Command failed: ${stderr}`));
      }
    });
  });
}

// Clean up all audio-related files, keep only text files
function cleanupAudioFiles(audioPath) {
  const basePath = audioPath.replace(/\.[^.]+$/, ''); // Remove extension
  
  // Delete all files with the same base name (all audio formats + whisper outputs)
  const files = fs.readdirSync(path.dirname(audioPath));
  const baseName = path.basename(basePath);
  
  files.forEach(file => {
    if (file.startsWith(baseName)) {
      const filePath = path.join(path.dirname(audioPath), file);
      try {
        fs.unlinkSync(filePath);
        console.log(`🗑️ Deleted: ${file}`);
      } catch (err) {
        console.log(`⚠️ Could not delete ${file}: ${err.message}`);
      }
    }
  });
}

// Download YouTube audio using yt-dlp
async function downloadAudio(youtubeUrl, outputPath) {
  console.log('📥 Downloading audio from YouTube...');

  const command = `yt-dlp -x --audio-format mp3 -o "${outputPath}" "${youtubeUrl}"`;
  await execCommand(command);

  console.log('✅ Audio downloaded successfully');
  return outputPath;
}

// Transcribe audio using Whisper
async function transcribeAudio(audioPath) {
  console.log('🎤 Transcribing audio with Whisper...');

  const command = `whisper "${audioPath}" --model medium --language Chinese --output_format json`;
  const output = await execCommand(command);

  console.log('✅ Transcription completed');

  // Read the transcribed text
  const jsonPath = audioPath.replace('.mp3', '.json');
  if (fs.existsSync(jsonPath)) {
    const transcription = JSON.parse(fs.readFileSync(jsonPath, 'utf8'));
    return transcription.text;
  }

  return output;
}

// Summarize text using AI (placeholder - you can integrate any LLM API)
async function summarizeText(text, maxLength = 1000) {
  console.log('📝 Summarizing text...');

  // Simple extraction-based summary (first N characters)
  // In production, you could integrate with OpenAI, Claude, etc.
  const summary = text.slice(0, maxLength);

  return summary;
}

// Extract video metadata
async function getVideoMetadata(youtubeUrl) {
  const command = `yt-dlp --dump-json "${youtubeUrl}"`;
  const output = await execCommand(command);
  const metadata = JSON.parse(output.split('\n')[0]);

  return {
    title: metadata.title,
    description: metadata.description,
    duration: metadata.duration,
    uploader: metadata.uploader,
    view_count: metadata.view_count,
    upload_date: metadata.upload_date
  };
}

server.tool(
  'summarize_youtube_video',
  'Summarize a YouTube video using Whisper speech-to-text (works even without captions)',
  {
    url: { type: 'string', description: 'YouTube video URL' },
    summary_length: { type: 'string', description: 'Summary length: short, medium, long', default: 'medium' }
  },
  async ({ url, summary_length }) => {
    const tempDir = '/tmp/youtube-whisper-mcp';
    const timestamp = Date.now();
    const audioPath = path.join(tempDir, `video_${timestamp}.mp3`);

    // Create temp directory if not exists
    if (!fs.existsSync(tempDir)) {
      fs.mkdirSync(tempDir, { recursive: true });
    }

    try {
      // Step 1: Get video metadata
      const metadata = await getVideoMetadata(url);

      // Step 2: Download audio
      await downloadAudio(url, audioPath);

      // Step 3: Transcribe audio
      const transcript = await transcribeAudio(audioPath);

      // Step 4: Summarize
      const maxLength = summary_length === 'short' ? 500 : summary_length === 'long' ? 2000 : 1000;
      const summary = await summarizeText(transcript, maxLength);

      // Step 5: Generate structured response
      const result = {
        video_info: {
          title: metadata.title,
          url: url,
          duration: `${Math.floor(metadata.duration / 60)}:${metadata.duration % 60}`,
          uploader: metadata.uploader,
          views: metadata.view_count
        },
        summary: summary,
        transcript_length: transcript.length,
        full_transcript: transcript.slice(0, 5000) // Limit to 5000 chars
      };

      // Cleanup - delete all audio files, keep only text results
      cleanupAudioFiles(audioPath);

      return {
        content: [{
          type: 'text',
          text: JSON.stringify(result, null, 2)
        }]
      };
    } catch (error) {
      // Cleanup on error
      cleanupAudioFiles(audioPath);

      return {
        content: [{
          type: 'text',
          text: JSON.stringify({
            error: error.message,
            hint: 'Make sure yt-dlp, whisper, and ffmpeg are installed'
          }, null, 2)
        }]
      };
    }
  }
);

server.tool(
  'get_video_transcript',
  'Get full transcript of a YouTube video using Whisper (even without captions)',
  {
    url: { type: 'string', description: 'YouTube video URL' }
  },
  async ({ url }) => {
    const tempDir = '/tmp/youtube-whisper-mcp';
    const timestamp = Date.now();
    const audioPath = path.join(tempDir, `video_${timestamp}.mp3`);

    if (!fs.existsSync(tempDir)) {
      fs.mkdirSync(tempDir, { recursive: true });
    }

    try {
      const metadata = await getVideoMetadata(url);
      await downloadAudio(url, audioPath);
      const transcript = await transcribeAudio(audioPath);

      const result = {
        video: {
          title: metadata.title,
          url: url
        },
        transcript: transcript,
        character_count: transcript.length
      };

      // Cleanup - delete all audio files, keep only text results
      cleanupAudioFiles(audioPath);

      return {
        content: [{
          type: 'text',
          text: JSON.stringify(result, null, 2)
        }]
      };
    } catch (error) {
      // Cleanup on error
      cleanupAudioFiles(audioPath);

      return {
        content: [{
          type: 'text',
          text: JSON.stringify({ error: error.message }, null, 2)
        }]
      };
    }
  }
);

StdioServer.start(server);
