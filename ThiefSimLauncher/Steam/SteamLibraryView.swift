// SPDX-License-Identifier: GPL-3.0-or-later

import SwiftUI

struct SteamLibraryView: View {
    @StateObject private var manager = SteamLibraryManager()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack {
                    Text(manager.status)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button("Refresh") {
                        Task { await manager.refresh() }
                    }
                    .disabled(manager.isLoading)
                }
                .padding()

                if let progress = manager.progress {
                    VStack(alignment: .leading, spacing: 6) {
                        ProgressView(value: progress.fraction)
                        Text("\(Int(progress.fraction * 100))% · \(ByteCountFormatter.string(fromByteCount: Int64(progress.doneBytes), countStyle: .file)) / \(ByteCountFormatter.string(fromByteCount: Int64(progress.totalBytes), countStyle: .file))")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        Button("Cancel download", role: .destructive) {
                            manager.cancelDownload()
                        }
                    }
                    .padding(.horizontal)
                }

                List(manager.games, id: \.appID) { game in
                    VStack(alignment: .leading, spacing: 7) {
                        HStack(alignment: .firstTextBaseline) {
                            Text(game.name.isEmpty ? "Steam App \(game.appID)" : game.name)
                                .font(.headline)
                            Spacer()
                            Text("ID \(game.appID)")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        HStack {
                            Text(ByteCountFormatter.string(fromByteCount: Int64(game.downloadSize(for: "windows")), countStyle: .file))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Spacer()
                            Button("Download") {
                                manager.download(game.appID)
                            }
                            .buttonStyle(.borderedProminent)
                            .disabled(manager.isDownloading)
                        }
                    }
                    .padding(.vertical, 4)
                }
                .overlay {
                    if manager.games.isEmpty && !manager.isLoading {
                        ContentUnavailableView("No games loaded", systemImage: "steam", description: Text("Connect a Steam account and refresh the library."))
                    }
                }
            }
            .navigationTitle("Steam Library")
            .navigationBarTitleDisplayMode(.inline)
        }
        .task {
            if manager.games.isEmpty && !manager.isLoading {
                await manager.refresh()
            }
        }
    }
}
