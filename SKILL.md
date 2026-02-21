---
name: x-video-transcriber
description: Download and transcribe X/Twitter videos locally for free. Use when user wants to extract text content from X video posts without API costs. Combines yt-dlp + ffmpeg + whisper.cpp for complete pipeline.
---

# X Video Transcriber

Download and transcribe X/Twitter videos completely free using local AI.

## Prerequisites

These tools must be installed:

```bash
# Download videos from X
brew install yt-dlp

# Extract audio from video
brew install ffmpeg

# Local AI transcription (free)
brew install whisper-cpp

# Fetch X posts (for getting video URLs)
brew install steipete/tap/bird
```

## Quick Start

### Transcribe an X Video

```bash
# Step 1: Get video URL from X post
bird read "https://x.com/username/status/1234567890" --json | jq -r '.media[] | select(.type=="video") | .url'

# Step 2: Download video
yt-dlp -f "best[ext=mp4]/best" "URL" -o /tmp/x_video.mp4

# Step 3: Extract audio
ffmpeg -i /tmp/x_video.mp4 -vn -acodec pcm_s16le -ar 16000 -ac 1 /tmp/audio.wav -y

# Step 4: Transcribe (download model first time only)
whisper-cli -m $(brew --prefix)/share/whisper-cpp/ggml-tiny.bin -f /tmp/audio.wav --language en
```

## Usage with Scripts

For automated transcription, use the provided script:

```bash
scripts/transcribe-x-video.sh "https://x.com/username/status/1234567890"
```

## How It Works

| Tool | Purpose | Cost |
|------|---------|------|
| **bird** | Get X post data (including video URLs) | Free |
| **yt-dlp** | Download video from X/Twitter | Free |
| **ffmpeg** | Convert video to audio (WAV) | Free |
| **whisper.cpp** | AI transcription using local model | Free |

## Limitations

- **Only works on public X posts** (not private accounts)
- **Video must exist** (deleted posts won't work)
- **First run downloads** ~75MB model file
- **Transcription quality** depends on audio clarity

## Models

Available whisper.cpp models (trade-off: size vs accuracy):

| Model | Size | Speed | Accuracy |
|-------|------|-------|----------|
| `ggml-tiny.bin` | 39 MB | Fastest | Good |
| `ggml-base.bin` | 74 MB | Fast | Better |
| `ggml-small.bin` | 244 MB | Medium | Best |

Default: `tiny` for speed. For better accuracy:

```bash
# Download better model (one time)
curl -L -o $(brew --prefix)/share/whisper-cpp/ggml-base.bin \
  "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-base.bin"

# Use it
whisper-cli -m $(brew --prefix)/share/whisper-cpp/ggml-base.bin -f /tmp/audio.wav
```
