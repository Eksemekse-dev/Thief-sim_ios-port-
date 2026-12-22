import SwiftUI

private struct D3D11Function: Decodable, Identifiable {
    let name: String
    let group: String
    let metal: String
    let status: String
    let note: String
    var id: String { name }
}

struct D3D11FunctionCatalogView: View {
    @State private var functions: [D3D11Function] = []
    @State private var loadError: String?
    @State private var probeResult: String?
    @State private var isRunningProbe = false

    private var groups: [String] {
        Array(Set(functions.map(\.group))).sorted()
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("Prototype mapping catalogue. Rust maps common D3D11 descriptors; Swift uses those mappings to allocate Metal resources. This is not yet a complete Direct3D device/context implementation.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Button { runProbe() } label: {
                        HStack {
                            if isRunningProbe { ProgressView() }
                            Text(isRunningProbe ? "Running Metal test…" : "Run Metal allocation test")
                        }
                    }
                    .disabled(isRunningProbe)
                    if let probeResult {
                        Text(probeResult)
                            .font(.system(.caption, design: .monospaced))
                            .textSelection(.enabled)
                    }
                }
                ForEach(groups, id: \.self) { group in
                    Section(group) {
                        ForEach(functions.filter { $0.group == group }) { item in
                            VStack(alignment: .leading, spacing: 5) {
                                Text(item.name)
                                    .font(.system(.subheadline, design: .monospaced).weight(.semibold))
                                HStack(alignment: .firstTextBaseline) {
                                    Text("Metal:")
                                        .foregroundStyle(.secondary)
                                    Text(item.metal)
                                        .font(.system(.caption, design: .monospaced))
                                }
                                Text(item.note)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Text(item.status.uppercased())
                                    .font(.caption2.weight(.bold))
                                    .foregroundStyle(item.status == "manual" ? .orange : .blue)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
                if let loadError {
                    Section("Catalogue error") {
                        Text(loadError).foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("D3D11 → Metal")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear(perform: loadCatalogue)
        }
    }

    private func runProbe() {
        isRunningProbe = true
        defer { isRunningProbe = false }
        do {
            probeResult = try D3D11MetalProbe.run()
        } catch {
            probeResult = "FAILED: \\(error.localizedDescription)"
        }
    }

    private func loadCatalogue() {
        let json = String(cString: ts_d3d11_catalog_json())
        do {
            functions = try JSONDecoder().decode([D3D11Function].self, from: Data(json.utf8))
        } catch {
            loadError = "Could not decode the Rust function catalogue: \\(error.localizedDescription)"
        }
    }
}
