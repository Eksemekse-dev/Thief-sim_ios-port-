import Foundation
import Combine

@MainActor
final class GameImportManager: ObservableObject {
    @Published private(set) var importedFolderName: String?
    @Published private(set) var statusMessage = "No game folder imported"
    @Published private(set) var fileCount = 0
    @Published private(set) var hasGameExecutable = false
    @Published private(set) var isImporting = false

    private let fileManager = FileManager.default
    private let destinationFolderName = "ImportedGame"
    private let expectedExecutableName = "Thief Simulator.exe"

    var hasImportedFolder: Bool { importedFolderName != nil }

    func importFolder(from sourceURL: URL) {
        guard !isImporting else { return }
        isImporting = true
        statusMessage = "Importing selected folder…"

        let didAccess = sourceURL.startAccessingSecurityScopedResource()
        defer {
            if didAccess { sourceURL.stopAccessingSecurityScopedResource() }
            isImporting = false
        }

        do {
            let appSupport = try fileManager.url(
                for: .applicationSupportDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true
            )
            let destination = appSupport.appendingPathComponent(destinationFolderName, isDirectory: true)

            if fileManager.fileExists(atPath: destination.path) {
                try fileManager.removeItem(at: destination)
            }

            try fileManager.copyItem(at: sourceURL, to: destination)
            let result = inspectFolder(at: destination)
            importedFolderName = sourceURL.lastPathComponent
            fileCount = result.fileCount
            hasGameExecutable = result.hasExecutable

            if result.hasExecutable {
                statusMessage = "Folder imported. Windows executable detected."
            } else {
                statusMessage = "Folder imported, but the game executable was not found."
            }
        } catch {
            importedFolderName = nil
            fileCount = 0
            hasGameExecutable = false
            statusMessage = "Import failed: \(error.localizedDescription)"
        }
    }

    private func inspectFolder(at folderURL: URL) -> (fileCount: Int, hasExecutable: Bool) {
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