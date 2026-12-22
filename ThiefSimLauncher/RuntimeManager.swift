import Foundation
import Combine

enum RuntimeExecutionMode: Int, CaseIterable, Identifiable {
    case aot = 0
    case jit = 1
    var id: Int { rawValue }
    var title: String { self == .aot ? "AOT" : "JIT" }
    var description: String {
        self == .aot
            ? "Ahead-of-time translation. Planned default; translator backend is not implemented yet."
            : "Just-in-time translation. Unavailable in this iOS build due to executable-memory restrictions."
    }
}

@MainActor
final class RuntimeManager: ObservableObject {
    @Published var mode: RuntimeExecutionMode = .aot
    @Published private(set) var status = "Runtime scaffold ready"
    @Published private(set) var logURL: URL?

    func startDiagnostics() {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let logs = documents.appendingPathComponent("ThiefSim/Logs", isDirectory: true)
        let filename = "runtime-\(ISO8601DateFormatter().string(from: Date()).replacingOccurrences(of: ":", with: "-")).log"
        let url = logs.appendingPathComponent(filename)
        logURL = url
        let result = url.path.withCString { path in
            ts_runtime_start(path, Int32(mode.rawValue))
        }
        status = result == 0
            ? "Diagnostics started. AOT translation is not implemented yet."
            : "Runtime reported a limitation. See the log file."
    }
}
