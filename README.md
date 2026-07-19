# TuneSync

TuneSync is a macOS application built with SwiftUI that automatically syncs YouTube Music playlists to a local folder as `.mp3` files. It utilizes `yt-dlp` and `ffmpeg` behind the scenes to handle the downloading and format conversion seamlessly.

## Features
- **Modern macOS Interface:** A clean, glassmorphic UI built natively with SwiftUI.
- **Unified Dependencies:** Downloads and manages its own sandboxed versions of `yt-dlp`, `ffmpeg`, and `ffprobe` binaries automatically so you don't have to fiddle with `pip` or Homebrew.
- **Real-Time Progress:** Parses the download output stream to provide an accurate progress bar inside the UI.

## Getting Started

1. Download the latest release from the Releases page, or build it yourself using SwiftPM.
2. Launch `TuneSync.app`.
3. In the menu bar, select **TuneSync > Update Dependencies** to fetch the necessary binaries for your machine. This only needs to be done once, or whenever you want to update `yt-dlp`.
4. Enter a YouTube playlist URL and select an output folder.
5. Click **Start Sync**!

## Building from Source

To compile the standalone app bundle yourself:

```bash
swift build -c release
cp .build/release/TuneSyncApp TuneSync.app/Contents/MacOS/TuneSyncApp
```

## License
MIT License
