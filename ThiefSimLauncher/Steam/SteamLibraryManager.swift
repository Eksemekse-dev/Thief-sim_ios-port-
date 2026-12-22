// SPDX-License-Identifier: GPL-3.0-or-later

import Foundation
import Combine

@MainActor
final class SteamLibraryManager: ObservableObject {
    @Published private(set) var games: [SteamAppInfo] = []
    @Published private(set) var isLoading = false
    @Published private(set) var isDownloading = false
    @Published private(set) var status = "Not connected"
    @Published private(set) var progress: SteamDownloadProgress?
    @Published private(set) var installedFolder: URL?

    private let session = SteamSession()
    private lazy var fetcher = SteamLibraryFetcher(session: session)
    private lazy var downloader = DepotDownloader(session: session)
    private var downloadTask: Task<Void, Never>?

    func refresh() async {
        guard !isLoading else { return }
        isLoading = true
        status = "Connecting to Steam…"
        defer { isLoading = false }
        do {
            try await session.ensureConnected()
            status = "Loading owned games…"
            games = try await fetcher.fetchOwnedApps()
                .filter { $0.installableOnWindows }
                .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
            status = "Loaded \(games.count) Windows-compatible library entries"
        } catch {
            status = SteamSignIn.message(error)
        }
    }

    func download(_ appID: UInt32) {
        guard !isDownloading, let app = games.first(where: { $0.appID == appID }) else { return }
        isDownloading = true
        downloadTask = Task { @MainActor in
            defer { downloadTask = nil; isDownloading = false }
            do {
                try await session.ensureConnected()
                let support = try FileManager.default.url(
                    for: .applicationSupportDirectory,
                    in: .userDomainMask,
                    appropriateFor: nil,
                    create: true
                )
                let steamApps = support.appendingPathComponent("SteamLibrary/steamapps", isDirectory: true)
                try FileManager.default.createDirectory(at: steamApps, withIntermediateDirectories: true)
                status = "Preparing \(app.name)…"
                installedFolder = try await downloader.install(
                    app,
                    steamApps: steamApps,
                    ownedDepots: { [fetcher] in try? await fetcher.ownedDepotIDs() },
                    progress: { [weak self] value in self?.progress = value }
                )
                status = "Download complete: \(app.name)"
            } catch is CancellationError {
                status = "Download paused or cancelled"
                progress = nil
            } catch {
                status = SteamSignIn.message(error)
            }
        }
    }

    func cancelDownload() {
        downloadTask?.cancel()
        downloadTask = nil
    }
}
