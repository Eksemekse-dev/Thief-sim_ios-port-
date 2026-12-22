// SPDX-License-Identifier: GPL-3.0-or-later

import SwiftUI

struct GameLibraryView: View {
    @StateObject private var manager = SteamLibraryManager()
    @StateObject private var runtime = RuntimeManager()
    @State private var installedStatus = InstalledGameScanner.scan(steamApp: nil)
    let onImportGames: () -> Void

    private var thiefSimulator: SteamAppInfo? {
        manager.games.first {
            $0.name.localizedCaseInsensitiveContains("Thief Simulator")
        }
    }

    private func scanInstalledGame() {
        let game = manager.games.first {
            $0.name.localizedCaseInsensitiveContains("Thief Simulator")
        }
        installedStatus = InstalledGameScanner.scan(steamApp: game)
    }

    private func byteString(_ bytes: UInt64) -> String {
        ByteCountFormatter.string(fromByteCount: Int64(clamping: bytes), countStyle: .file)
    }

    private func speedString(_ bytesPerSecond: Double) -> String {
        guard bytesPerSecond.isFinite, bytesPerSecond > 0 else { return "—" }
        return ByteCountFormatter.string(fromByteCount: Int64(clamping: UInt64(bytesPerSecond)), countStyle: .file)
    }

    private func progressTitle(_ progress: SteamDownloadProgress) -> String {
        switch progress.phase {
        case .preparing: return "Preparing download…"
        case .checking: return "Checking existing files…"
        case .downloading: return "Downloading Thief Simulator"
        case .finishing: return "Finalizing installation…"
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("YOUR GAME LIBRARY", systemImage: "square.grid.2x2.fill")
                            .font(.caption.weight(.bold))
                            .tracking(1.2)
                            .foregroundStyle(.secondary)
                        HStack(spacing: 14) {
                            Image(systemName: "gamecontroller.fill")
                                .font(.system(size: 30))
                                .foregroundStyle(.orange)
                                .frame(width: 66, height: 74)
                                .background(.quaternary, in: RoundedRectangle(cornerRadius: 13))
                            VStack(alignment: .leading, spacing: 5) {
                                Text("Thief Simulator")
                                    .font(.headline)
                                Text(thiefSimulator == nil
                                     ? "Not found in the connected Steam account"
                                     : "Owned on the connected Steam account")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(14)
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
                    }

                    VStack(alignment: .leading, spacing: 7) {
                        HStack {
                            Text(installedStatus.isInstalled ? "INSTALLED" : "NOT INSTALLED")
                                .font(.caption.weight(.bold))
                            Spacer()
                            Text(installedStatus.source)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Text(installedStatus.detail)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        if let executable = installedStatus.executable {
                            Text(executable.lastPathComponent)
                                .font(.caption2.monospaced())
                                .foregroundStyle(.secondary)
                        }
                        Button("Rescan game files") { scanInstalledGame() }
                            .font(.caption.weight(.semibold))
                    }
                    .padding(12)
                    .background(.quaternary.opacity(0.35), in: RoundedRectangle(cornerRadius: 12))

                    VStack(spacing: 10) {
                        Button(action: onImportGames) {
                            Label("Import Games", systemImage: "folder.badge.plus")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)

                        Button {
                            Task {
                                await manager.refresh()
                                scanInstalledGame()
                            }
                        } label: {
                            Label("Refresh Steam ownership", systemImage: "arrow.clockwise")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .disabled(manager.isLoading)

                        Button {
                            if let game = thiefSimulator {
                                manager.download(game.appID)
                            }
                        } label: {
                            Label("Download Thief Simulator from Steam", systemImage: "arrow.down.circle.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(thiefSimulator == nil || manager.isDownloading)
                    }

                    if let progress = manager.progress {
                        VStack(alignment: .leading, spacing: 9) {
                            HStack {
                                Text(progressTitle(progress))
                                    .font(.subheadline.weight(.semibold))
                                Spacer()
                                Text("\(Int(progress.fraction * 100))%")
                                    .font(.subheadline.monospacedDigit().weight(.semibold))
                            }
                            ProgressView(value: progress.fraction)
                            HStack(alignment: .firstTextBaseline) {
                                Text("\(byteString(progress.doneBytes)) / \(byteString(progress.totalBytes))")
                                    .font(.caption.monospacedDigit())
                                Spacer()
                                Text("\(speedString(progress.bytesPerSecond))/s")
                                    .font(.caption.monospacedDigit().weight(.medium))
                            }
                            .foregroundStyle(.secondary)
                            if progress.phase == .downloading {
                                Text("Steam content is being decompressed and written into game files as chunks arrive.")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            if progress.phase != .finishing {
                                Button("Cancel download", role: .destructive) {
                                    manager.cancelDownload()
                                }
                                .padding(.top, 2)
                            }
                        }
                        .padding(13)
                        .background(.quaternary.opacity(0.45), in: RoundedRectangle(cornerRadius: 13))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("RUNTIME EXECUTION")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.secondary)
                        Picker("Execution mode", selection: $runtime.mode) {
                            ForEach(RuntimeExecutionMode.allCases) { mode in
                                Text(mode.title).tag(mode)
                            }
                        }
                        .pickerStyle(.segmented)
                        Text(runtime.mode.description)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Button("Run runtime diagnostics") {
                            runtime.startDiagnostics()
                        }
                        .buttonStyle(.bordered)
                        Text(runtime.status)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        if let logURL = runtime.logURL {
                            Text("Log: Documents/ThiefSim/Logs/\(logURL.lastPathComponent)")
                                .font(.caption2.monospaced())
                                .textSelection(.enabled)
                        }
                    }
                    .padding(12)
                    .background(.quaternary.opacity(0.35), in: RoundedRectangle(cornerRadius: 12))

                    Text(manager.status)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Text("Steam downloads require a connected account that owns Thief Simulator. Import Games accepts a game folder you obtained legally.")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding()
            }
            .navigationTitle("Game Library")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear { scanInstalledGame() }
            .onChange(of: manager.isDownloading) { _, downloading in
                if !downloading { scanInstalledGame() }
            }
        }
    }
}
