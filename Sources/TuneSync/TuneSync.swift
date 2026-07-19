import SwiftUI
import AppKit

public struct ContentView: View {
    public init() {}
    @State private var playlistURL: String = ""
    @State private var targetFolder: String = ""
    @State private var logOutput: String = "Ready to sync.\n"
    @State private var isSyncing: Bool = false
    
    // Store the process so we can terminate it if needed (not implemented here, but good practice)
    @State private var syncProcess: Process?
    @State private var showLog = false
    @State private var syncProgress: Double = 0.0
    
    public var body: some View {
        ZStack {
            // Subtle Premium Gradient
            LinearGradient(colors: [Color(red: 0.12, green: 0.1, blue: 0.2), Color(red: 0.05, green: 0.05, blue: 0.08)], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
            
            HStack(spacing: 20) {
                // Left Column: Controls
                VStack(alignment: .leading, spacing: 20) {
                    Text("Tune Sync")
                        .font(.system(.largeTitle, design: .rounded))
                        .bold()
                        .foregroundColor(.white)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Label("YouTube Playlist URL:", systemImage: "music.note.list")
                            .font(.system(.headline, design: .rounded))
                            .foregroundColor(.white)
                        TextField("https://music.youtube.com/playlist?list=...", text: $playlistURL)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .disabled(isSyncing)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Target Folder:", systemImage: "folder.fill")
                            .font(.system(.headline, design: .rounded))
                            .foregroundColor(.white)
                        HStack {
                            TextField("Select a folder...", text: $targetFolder)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .disabled(true) // Read-only, force user to use the button
                            
                            Button(action: selectFolder) {
                                Image(systemName: "folder")
                            }
                            .disabled(isSyncing)
                        }
                    }
                    
                    HStack(spacing: 15) {
                        Button(action: startSync) {
                            HStack {
                                if isSyncing {
                                    ProgressView()
                                        .scaleEffect(0.8)
                                        .frame(width: 16, height: 16)
                                    Text("Working...")
                                } else {
                                    Image(systemName: "play.fill")
                                        .frame(width: 16, height: 16)
                                    Text("Start Sync")
                                }
                            }
                            .frame(width: 130)
                            .padding(.vertical, 8)
                            .padding(.horizontal, 16)
                            .background(isSyncing ? Color.accentColor : Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                            .shadow(color: isSyncing ? Color.accentColor.opacity(0.8) : Color.clear, radius: isSyncing ? 10 : 0)
                            .animation(isSyncing ? .easeInOut(duration: 1).repeatForever(autoreverses: true) : .default, value: isSyncing)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .disabled(playlistURL.isEmpty || targetFolder.isEmpty || isSyncing)
                    }
                    Spacer()
                }
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(16)
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.15), lineWidth: 1))
                .shadow(color: Color.black.opacity(0.3), radius: 15, x: 0, y: 10)
                .frame(width: 320)
                
                // Right Column: Progress & Log
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Label(showLog ? "Log Output" : "Sync Progress", systemImage: showLog ? "terminal.fill" : "arrow.triangle.2.circlepath")
                            .font(.system(.headline, design: .rounded))
                            .foregroundColor(.white)
                        Spacer()
                        Button(action: {
                            withAnimation {
                                showLog.toggle()
                            }
                        }) {
                            Text(showLog ? "Hide Log" : "Show Log")
                                .font(.system(.caption, design: .rounded))
                                .padding(.vertical, 4)
                                .padding(.horizontal, 8)
                                .background(Color.white.opacity(0.2))
                                .foregroundColor(.white)
                                .cornerRadius(6)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    
                    if showLog {
                        ScrollView {
                            Text(logOutput)
                                .font(.system(.caption, design: .monospaced))
                                .foregroundColor(.green)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(12)
                        }
                        .frame(maxHeight: .infinity)
                        .background(Color.black.opacity(0.8))
                        .cornerRadius(12)
                    } else {
                        VStack(spacing: 20) {
                            Spacer()
                            if isSyncing {
                                ProgressView(value: syncProgress, total: 100)
                                    .scaleEffect(1.5)
                                    .padding(.horizontal, 80)
                                    .padding(.vertical, 5)
                                Text("Syncing Playlist...")
                                    .font(.system(.title3, design: .rounded))
                                    .foregroundColor(.white)
                            } else {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 40))
                                    .foregroundColor(.green)
                                Text("Ready to Sync")
                                    .font(.system(.title3, design: .rounded))
                                    .foregroundColor(.white)
                            }
                            Spacer()
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.black.opacity(0.4))
                        .cornerRadius(12)
                    }
                }
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(16)
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.15), lineWidth: 1))
                .shadow(color: Color.black.opacity(0.3), radius: 15, x: 0, y: 10)
            }
            .padding()
        }
        .frame(minWidth: 750, minHeight: 450)
        .onReceive(NotificationCenter.default.publisher(for: Notification.Name("UpdateDependencies"))) { _ in
            if !isSyncing {
                updateDependencies()
            }
        }
    }
    
    private var binDir: String {
        return NSHomeDirectory() + "/Library/Application Support/TuneSync/bin"
    }
    
    private var ytDlpPath: String {
        let local = binDir + "/yt-dlp"
        if FileManager.default.fileExists(atPath: local) { return local }
        if let executablePath = Bundle.main.executableURL {
            let bundledPath = executablePath.deletingLastPathComponent().appendingPathComponent("yt-dlp").path
            if FileManager.default.fileExists(atPath: bundledPath) { return bundledPath }
        }
        return "/opt/homebrew/bin/yt-dlp" // fallback
    }
    
    private var ffmpegPath: String {
        let local = binDir + "/ffmpeg"
        if FileManager.default.fileExists(atPath: local) { return local }
        return "/opt/homebrew/bin/ffmpeg"
    }
    
    private func selectFolder() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.prompt = "Select Target Folder"
        
        if panel.runModal() == .OK {
            if let url = panel.url {
                targetFolder = url.path
            }
        }
    }
    
    private func startSync() {
        guard !playlistURL.isEmpty, !targetFolder.isEmpty else { return }
        
        isSyncing = true
        syncProgress = 0.0
        logOutput += "Starting sync...\nTarget: \(targetFolder)\nPlaylist: \(playlistURL)\n\n"
        
        let executablePath = ytDlpPath
        let archiveFile = "\(targetFolder)/.downloaded.txt"
        let outputTemplate = "\(targetFolder)/%(title)s.%(ext)s"
        
        let task = Process()
        task.executableURL = URL(fileURLWithPath: executablePath)
        task.arguments = [
            "--ffmpeg-location", ffmpegPath,
            "--extract-audio",
            "--audio-format", "mp3",
            "--audio-quality", "0",
            "--download-archive", archiveFile,
            "--output", outputTemplate,
            "--no-post-overwrites",
            "--ignore-errors",
            "--newline",
            playlistURL
        ]
        
        let pipe = Pipe()
        task.standardOutput = pipe
        task.standardError = pipe
        
        let regex = try? NSRegularExpression(pattern: "\\[download\\] Downloading (?:video|item) (\\d+) of (\\d+)")
        
        let fileHandle = pipe.fileHandleForReading
        fileHandle.readabilityHandler = { handle in
            let data = handle.availableData
            if data.isEmpty {
                return
            }
            if let str = String(data: data, encoding: .utf8) {
                if let regex = regex, let match = regex.firstMatch(in: str, range: NSRange(str.startIndex..., in: str)) {
                    if let range1 = Range(match.range(at: 1), in: str),
                       let range2 = Range(match.range(at: 2), in: str),
                       let current = Double(str[range1]),
                       let total = Double(str[range2]), total > 0 {
                        DispatchQueue.main.async {
                            self.syncProgress = (current / total) * 100.0
                        }
                    }
                }
                DispatchQueue.main.async {
                    self.logOutput += str
                }
            }
        }
        
        task.terminationHandler = { _ in
            DispatchQueue.main.async {
                self.isSyncing = false
                self.syncProgress = 100.0
                self.logOutput += "\nSync complete!\n"
                fileHandle.readabilityHandler = nil
            }
        }
        
        do {
            try task.run()
            self.syncProcess = task
        } catch {
            isSyncing = false
            logOutput += "Error: Could not start yt-dlp. Make sure it is installed at \(executablePath).\n\(error.localizedDescription)"
        }
    }
    
    private func updateDependencies() {
        isSyncing = true
        syncProgress = 0.0
        logOutput += "Downloading dependencies (yt-dlp, ffmpeg, ffprobe). This may take a moment...\n"
        
        let script = """
        set -e
        BIN_DIR="$HOME/Library/Application Support/TuneSync/bin"
        mkdir -p "$BIN_DIR"
        cd "$BIN_DIR"
        
        echo "Downloading yt-dlp..."
        curl -L -s -o yt-dlp_new https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp_macos
        mv yt-dlp_new yt-dlp
        chmod +x yt-dlp
        
        echo "Downloading ffmpeg..."
        curl -L -s -o ffmpeg.zip https://evermeet.cx/ffmpeg/getrelease/zip
        unzip -q -o ffmpeg.zip
        
        echo "Downloading ffprobe..."
        curl -L -s -o ffprobe.zip https://evermeet.cx/ffmpeg/getrelease/ffprobe/zip
        unzip -q -o ffprobe.zip
        
        rm -f ffmpeg.zip ffprobe.zip
        echo "All dependencies updated successfully!"
        """
        
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/bin/bash")
        task.arguments = ["-c", script]
        
        let pipe = Pipe()
        task.standardOutput = pipe
        task.standardError = pipe
        
        let fileHandle = pipe.fileHandleForReading
        fileHandle.readabilityHandler = { handle in
            let data = handle.availableData
            if data.isEmpty { return }
            if let str = String(data: data, encoding: .utf8) {
                DispatchQueue.main.async {
                    self.logOutput += str
                }
            }
        }
        
        task.terminationHandler = { task in
            DispatchQueue.main.async {
                self.isSyncing = false
                if task.terminationStatus == 0 {
                    self.syncProgress = 100.0
                }
                self.logOutput += "\nDependency update complete.\n\n"
                fileHandle.readabilityHandler = nil
            }
        }
        
        do {
            try task.run()
            self.syncProcess = task
        } catch {
            isSyncing = false
            logOutput += "Error: Could not run update. (\(error.localizedDescription))\n"
        }
    }
}

#Preview {
    ContentView()
}

