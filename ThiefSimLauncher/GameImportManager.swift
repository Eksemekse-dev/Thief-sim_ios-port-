import Foundation
import Combine

@MainActor
final class GameImportManager: ObservableObject {
    @Published private(set) var importedFolderName: String?
    @Published private(set) var statusMessage = "No game folder imported"
    @Published private(set) var fileCount = 0
    @Published private(set) var hasGameExecutable = false
    @Published private(set) var isImporting = false

    private let destinationFolderName = "ImportedGame"
    private let expectedExecutableName = "Thief Simulator.exe"

    private let folderNameKey = "importedFolderName"

    var hasImportedFolder: Bool { importedFolderName != nil }

    init() {
        restorePreviousImport()
    }

    private func restorePreviousImport() {
        guard let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else { return }
        let folder = appSupport.appendingPathComponent(destinationFolderName, isDirectory: true)
        guard FileManager.default.fileExists(atPath: folder.path) else { return }
        let summary = Self.inspectFolder(at: folder, expectedExecutableName: expectedExecutableName)
        importedFolderName = UserDefaults.standard.string(forKey: folderNameKey) ?? destinationFolderName
        fileCount = summary.fileCount
        hasGameExecutable = summary.hasExecutable
        statusMessage = summary.hasExecutable
            ? "Folder imported. Windows executable detected."
            : "Folder imported, but the game executable was not found."
    }

    func importFolder(from sourceURL: URL) {
        guard !isImporting else { return }
        isImporting = true
        statusMessage = "Importing selected folder…"

        Task {
            do {
                let summary = try await Task.detached(priority: .userInitiated) {
                    try Self.copyAndInspect(sourceURL: sourceURL)
                }.value

                importedFolderName = summary.folderName
                UserDefaults.standard.set(summary.folderName, forKey: folderNameKey)
                fileCount = summary.fileCount
                hasGameExecutable = summary.hasExecutable
                statusMessage = summary.hasExecutable
                    ? "Folder imported. Windows executable detected."
                    : "Folder imported, but the game executable was not found."
            } catch {
                // The previous import (if any) is still on disk, so keep showing it.
                statusMessage = "Import failed: \(error.localizedDescription)"
            }
            isImporting = false
        }
    }

    private struct ImportSummary: Sendable {
        let folderName: String
        let fileCount: Int
        let hasExecutable: Bool
    }

    nonisolated private static func copyAndInspect(sourceURL: URL) throws -> ImportSummary {
        let didAccess = sourceURL.startAccessingSecurityScopedResource()
        defer {
            if didAccess { sourceURL.stopAccessingSecurityScopedResource() }
        }

        let fileManager = FileManager.default
        let appSupport = try fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let destination = appSupport.appendingPathComponent("ImportedGame", isDirectory: true)
        let staging = appSupport.appendingPathComponent(
            "ImportedGame-Staging-\(UUID().uuidString)",
            isDirectory: true
        )

        defer {
            if fileManager.fileExists(atPath: staging.path) {
                try? fileManager.removeItem(at: staging)
            }
        }

        try fileManager.copyItem(at: sourceURL, to: staging)
        let summary = inspectFolder(
            at: staging,
            expectedExecutableName: "Thief Simulator.exe"
        )

        if fileManager.fileExists(atPath: destination.path) {
            try fileManager.removeItem(at: destination)
        }
        try fileManager.moveItem(at: staging, to: destination)

        return ImportSummary(
            folderName: sourceURL.lastPathComponent,
            fileCount: summary.fileCount,
            hasExecutable: summary.hasExecutable
        )
    }

    nonisolated private static func inspectFolder(
        at folderURL: URL,
        expectedExecutableName: String
    ) -> (fileCount: Int, hasExecutable: Bool) {
        let fileManager = FileManager.default
        guard let enumerator = fileManager.enumerator(
            at: folderURL,
            includingPropertiesForKeys: [.isRegularFileKey],
            options: [.skipsHiddenFiles]
        ) else {
            return (0, false)
        }

        var count = 0
        var executableFound = false
        for case let fileURL as URL in enumerator {
            let values = try? fileURL.resourceValues(forKeys: [.isRegularFileKey])
            guard values?.isRegularFile == true else { continue }
            count += 1
            if fileURL.lastPathComponent.caseInsensitiveCompare(expectedExecutableName) == .orderedSame {
                executableFound = true
            }
        }
        return (count, executableFound)
    }
}