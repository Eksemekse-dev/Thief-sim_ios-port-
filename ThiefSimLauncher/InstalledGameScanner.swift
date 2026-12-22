import Foundation

struct InstalledGameStatus {
    let isInstalled: Bool
    let gameFolder: URL?
    let executable: URL?
    let source: String
    let detail: String
}

enum InstalledGameScanner {
    static func scan(steamApp: SteamAppInfo?) -> InstalledGameStatus {
        let fm = FileManager.default
        let support = (try? fm.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                   appropriateFor: nil, create: false))
        if let app = steamApp, let support {
            let folder = support
                .appendingPathComponent("SteamLibrary/steamapps/common", isDirectory: true)
                .appendingPathComponent(SteamInstallFiles.safeFolderName(app.installDir), isDirectory: true)
            if let executable = findExecutable(in: folder) {
                return InstalledGameStatus(isInstalled: true, gameFolder: folder,
                                           executable: executable, source: "Steam",
                                           detail: "Installed from Steam")
            }
            if fm.fileExists(atPath: folder.path) {
                return InstalledGameStatus(isInstalled: false, gameFolder: folder,
                                           executable: nil, source: "Steam",
                                           detail: "Steam folder exists, executable not found")
            }
        }

        if let support {
            let imported = support.appendingPathComponent("ImportedGame", isDirectory: true)
            if let executable = findExecutable(in: imported) {
                return InstalledGameStatus(isInstalled: true, gameFolder: imported,
                                           executable: executable, source: "Imported",
                                           detail: "Imported game files detected")
            }
            if fm.fileExists(atPath: imported.path) {
                return InstalledGameStatus(isInstalled: false, gameFolder: imported,
                                           executable: nil, source: "Imported",
                                           detail: "Imported folder is incomplete")
            }
        }

        return InstalledGameStatus(isInstalled: false, gameFolder: nil, executable: nil,
                                   source: "None", detail: "Game not installed")
    }

    private static func findExecutable(in folder: URL) -> URL? {
        guard FileManager.default.fileExists(atPath: folder.path),
              let enumerator = FileManager.default.enumerator(
                at: folder, includingPropertiesForKeys: [.isRegularFileKey],
                options: [.skipsHiddenFiles]
              ) else { return nil }
        for case let url as URL in enumerator {
            if url.lastPathComponent.caseInsensitiveCompare("Thief Simulator.exe") == .orderedSame {
                return url
            }
        }
        return nil
    }
}
