#!/bin/bash
# X Video Transcriber - Download and transcribe X/Twitter videos
# Usage: transcribe-x-video.sh <x-post-url>

set -e

URL="$1"

if [ -z "$URL" ]; then
    echo "Usage: $0 <x-post-url>"
    echo "Example: $0 'https://x.com/user/status/1234567890'"
    exit 1
fi

# Check dependencies
command -v bird >/dev/null 2>&1 || { echo "Error: bird not installed. Run: brew install steipete/tap/bird"; exit 1; }
command -v yt-dlp >/dev/null 2>&1 || { echo "Error: yt-dlp not installed. Run: brew install yt-dlp"; exit 1; }
command -v ffmpeg >/dev/null 2>&1 || { echo "Error: ffmpeg not installed. Run: brew install ffmpeg"; exit 1; }
command -v whisper-cli >/dev/null 2>&1 || { echo "Error: whisper-cpp not installed. Run: brew install whisper-cpp"; exit 1; }

echo "🔍 Fetching X post..."
VIDEO_URL=$(bird read "$URL" --json 2>/dev/null | jq -r '.media[]? | select(.type=="video") | .url' | head -1)

if [ -z "$VIDEO_URL" ]; then
    # Try extracting status ID and constructing direct URL
    STATUS_ID=$(echo "$URL" | grep -oE '[0-9]{18,}' | head -1)
    if [ -n "$STATUS_ID" ]; then
        echo "🔍 Trying direct video download..."
        VIDEO_URL="$URL"
    else
        echo "Error: No video found in X post"
        exit 1
    fi
fi

echo "📹 Downloading video..."
yt-dlp -f "best[ext=mp4]/best" "$URL" -o /tmp/x_video_$$.mp4 --quiet

echo "🎵 Extracting audio..."
ffmpeg -i /tmp/x_video_$$.mp4 -vn -acodec pcm_s16le -ar 16000 -ac 1 /tmp/audio_$$.wav -y -loglevel error

echo "📝 Transcribing..."
MODEL_PATH=$(brew --prefix)/share/whisper-cpp/ggml-tiny.bin

if [ ! -f "$MODEL_PATH" ]; then
    echo "📥 Downloading whisper model..."
    mkdir -p $(brew --prefix)/share/whisper-cpp
    curl -L -o "$MODEL_PATH" "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-tiny.bin"
fi

whisper-cli -m "$MODEL_PATH" -f /tmp/audio_$$.wav --language en --no-timestamps 2>/dev/null

# Cleanup
rm -f /tmp/x_video_$$.mp4 /tmp/audio_$$.wav

echo "✅ Done!"
