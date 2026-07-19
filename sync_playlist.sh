#!/bin/bash

# Usage: ./sync_playlist.sh <PLAYLIST_URL> <TARGET_FOLDER>

PLAYLIST_URL=$1
TARGET_FOLDER=$2

if [ -z "$PLAYLIST_URL" ] || [ -z "$TARGET_FOLDER" ]; then
    echo "Usage: $0 <PLAYLIST_URL> <TARGET_FOLDER>"
    echo "Example: $0 'https://music.youtube.com/playlist?list=...' ./my_music"
    exit 1
fi

# Create target folder if it doesn't exist
mkdir -p "$TARGET_FOLDER"

# Archive file keeps track of downloaded videos so we don't re-download them
ARCHIVE_FILE="$TARGET_FOLDER/.downloaded.txt"

echo "Syncing playlist to $TARGET_FOLDER..."

# yt-dlp options explained:
# --extract-audio: Convert video files to audio-only files
# --audio-format mp3: Specify audio format as mp3
# --audio-quality 0: Best quality
# --download-archive: Record all downloaded files in this file so they aren't downloaded again
# --output: Output filename template
# --no-post-overwrites: Do not overwrite post-processed files
# --ignore-errors: Continue on download errors
yt-dlp \
    --extract-audio \
    --audio-format mp3 \
    --audio-quality 0 \
    --download-archive "$ARCHIVE_FILE" \
    --output "$TARGET_FOLDER/%(title)s.%(ext)s" \
    --no-post-overwrites \
    --ignore-errors \
    "$PLAYLIST_URL"

echo "Sync complete!"
