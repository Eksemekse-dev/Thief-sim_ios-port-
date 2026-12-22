import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @StateObject private var importer = GameImportManager()
    @State private var showingFolderPicker = false
    @State private var showingPreparationInfo = false
    @State private var showingImportError = false
    @State private var showingSteamAccount = false
    @State private var showingSteamLibrary = false
    @State private var showingD3D11Catalog = false
    @State private var importAfterLibraryCloses = false

    var body: some View {
        ZStack {
            Color(red: 0.035, green: 0.045, blue: 0.06).ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    header
                    gameCard
                    steamSection
                    importSection
                    preparationSection
                    graphicsSection
                    footer
                }
                .padding(.horizontal, 22)
                .padding(.top, 22)
                .padding(.bottom, 36)
                .frame(maxWidth: 620)
                .frame(maxWidth: .infinity)
            }
        }
        .fileImporter(
            isPresented: $showingFolderPicker,
            allowedContentTypes: [.folder],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                guard let selectedURL = urls.first else { return }
                importer.importFolder(from: selectedURL)
            case .failure(let error):
                importerErrorMessage = error.localizedDescription
                showingImportError = true
            }
        }
        .alert("Import error", isPresented: $showingImportError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(importerErrorMessage)
        }
        .alert("Asset preparation is not ready", isPresented: $showingPreparationInfo) {
            Button("Got it", role: .cancel) { }
        } message: {
            Text("Archive extraction and texture transcoding are planned, but are not implemented in this prototype. Your imported files remain unchanged.")
        }
        .sheet(isPresented: $showingSteamAccount) {
            SteamAccountView()
                .preferredColorScheme(.dark)
        }
        .sheet(isPresented: $showingSteamLibrary, onDismiss: {
            if importAfterLibraryCloses {
                importAfterLibraryCloses = false
                showingFolderPicker = true
            }
        }) {
            GameLibraryView(onImportGames: {
                importAfterLibraryCloses = true
                showingSteamLibrary = false
            })
                .preferredColorScheme(.dark)
        }
        .sheet(isPresented: $showingD3D11Catalog) {
            D3D11FunctionCatalogView()
                .preferredColorScheme(.dark)
        }
    }

    @State private var importerErrorMessage = "The selected folder could not be imported."

    private var header: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color(red: 0.82, green: 0.29, blue: 0.16))
                    .frame(width: 58, height: 58)
                Image(systemName: "door.left.hand.open")
                    .font(.system(size: 27, weight: .semibold))
                    .foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text("THIEF SIM")
                    .font(.system(size: 23, weight: .black, design: .rounded))
                    .tracking(1.8)
                    .foregroundStyle(.white)
                Text("iOS PORT PROJECT")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .tracking(2.2)
                    .foregroundStyle(.white.opacity(0.48))
            }
            Spacer()
            Text("PRE-ALPHA")
                .font(.system(size: 9, weight: .heavy, design: .rounded))
                .tracking(1.1)
                .foregroundStyle(Color.orange)
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(Color.orange.opacity(0.12), in: Capsule())
        }
    }

    private var gameCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Label("GAME LIBRARY", systemImage: "square.grid.2x2.fill")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .tracking(1.5)
                    .foregroundStyle(.white.opacity(0.55))
                Spacer()
                Circle()
                    .fill(importer.hasImportedFolder ? Color.green : Color.gray)
                    .frame(width: 7, height: 7)
                Text(importer.hasImportedFolder ? "IMPORTED" : "EMPTY")
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .tracking(1)
                    .foregroundStyle(.white.opacity(0.65))
            }

            HStack(spacing: 15) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color.white.opacity(0.06))
                        .frame(width: 76, height: 92)
                    Image(systemName: "gamecontroller.fill")
                        .font(.system(size: 31))
                        .foregroundStyle(Color.orange.opacity(0.9))
                }
                VStack(alignment: .leading, spacing: 7) {
                    Text("Thief Simulator")
                        .font(.system(size: 19, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text(importer.importedFolderName ?? "Your local game copy")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.white.opacity(0.5))
                        .lineLimit(1)
                    Text(importer.statusMessage)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(importer.hasGameExecutable ? Color.green : Color.white.opacity(0.55))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }

            HStack(spacing: 8) {
                metric(title: "FILES", value: importer.hasImportedFolder ? "\(importer.fileCount)" : "—")
                metric(title: "EXECUTABLE", value: importer.hasImportedFolder ? (importer.hasGameExecutable ? "FOUND" : "MISSING") : "—")
                metric(title: "RUNTIME", value: "NOT READY")
            }
        }
        .padding(18)
        .background(Color(red: 0.075, green: 0.09, blue: 0.115), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Color.white.opacity(0.07), lineWidth: 1))
    }

    private func metric(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.system(size: 8, weight: .bold, design: .rounded))
                .tracking(1)
                .foregroundStyle(.white.opacity(0.4))
            Text(value)
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.85))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(Color.white.opacity(0.035), in: RoundedRectangle(cornerRadius: 10))
    }

    private var steamSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("STEAM", subtitle: "Account authentication and library integration.")
            Button { showingSteamAccount = true } label: {
                HStack(spacing: 10) {
                    Image(systemName: "person.crop.circle.badge.checkmark")
                    Text(SteamSignIn.isSignedIn ? "STEAM ACCOUNT" : "CONNECT STEAM")
                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                        .tracking(1)
                    Spacer()
                    Text(SteamSignIn.isSignedIn ? (SteamSignIn.accountName ?? "CONNECTED") : "NOT CONNECTED")
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .foregroundStyle(SteamSignIn.isSignedIn ? Color.green : Color.white.opacity(0.5))
                    Image(systemName: "chevron.right")
                        .font(.system(size: 10, weight: .bold))
                }
                .foregroundStyle(.white)
                .padding(16)
                .background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 14))
            }
            Button { showingSteamLibrary = true } label: {
                HStack {
                    Image(systemName: "square.grid.2x2")
                    Text("OPEN GAME LIBRARY")
                        .font(.system(size: 11, weight: .heavy, design: .rounded))
                        .tracking(1)
                    Spacer()
                    Image(systemName: "arrow.up.right")
                }
                .foregroundStyle(.white.opacity(0.85))
                .padding(15)
                .background(Color.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 14))
            }
        }
    }

    private var importSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("GAME FILES", subtitle: "Import a folder from your own PC game copy.")
            Button { showingFolderPicker = true } label: {
                HStack(spacing: 11) {
                    Image(systemName: "folder.badge.plus")
                        .font(.system(size: 17, weight: .semibold))
                    Text(importer.isImporting ? "IMPORTING…" : "IMPORT GAME FOLDER")
                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                        .tracking(1.1)
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 12, weight: .bold))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 16)
                .frame(height: 54)
                .background(Color(red: 0.78, green: 0.25, blue: 0.14), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .disabled(importer.isImporting)

            Label("Requires a legally obtained copy of Thief Simulator. No game files are included.", systemImage: "info.circle")
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.white.opacity(0.45))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var preparationSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("ASSET PREPARATION", subtitle: "Planned pipeline — not available yet.")
            HStack(spacing: 12) {
                Image(systemName: "cube.transparent")
                    .font(.system(size: 20))
                    .foregroundStyle(Color.orange)
                    .frame(width: 42, height: 42)
                    .background(Color.orange.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
                VStack(alignment: .leading, spacing: 4) {
                    Text("Extract & optimize assets")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white)
                    Text("Archive support and texture conversion are not implemented.")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.white.opacity(0.45))
                }
                Spacer(minLength: 0)
                Text("SOON")
                    .font(.system(size: 9, weight: .heavy, design: .rounded))
                    .tracking(1)
                    .foregroundStyle(Color.orange)
            }
            .padding(14)
            .background(Color.white.opacity(0.035), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
            Button { showingPreparationInfo = true } label: {
                Text("VIEW PIPELINE STATUS")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .tracking(1.2)
                    .foregroundStyle(.white.opacity(0.65))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 12))
            }
        }
    }


    private var graphicsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("GRAPHICS TRANSLATION", subtitle: "Direct3D 11 → Metal function map.")
            Button { showingD3D11Catalog = true } label: {
                HStack(spacing: 10) {
                    Image(systemName: "display")
                    VStack(alignment: .leading, spacing: 3) {
                        Text("D3D11 FUNCTION CATALOGUE")
                            .font(.system(size: 11, weight: .heavy, design: .rounded))
                            .tracking(0.8)
                        Text("Browse planned function mappings and missing work")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(.white.opacity(0.48))
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                }
                .foregroundStyle(.white.opacity(0.9))
                .padding(15)
                .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 14))
            }
            Text("Catalogue only — no D3D11 calls are translated or rendered yet.")
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.orange.opacity(0.8))
        }
    }

    private func sectionTitle(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 11, weight: .heavy, design: .rounded))
                .tracking(1.6)
                .foregroundStyle(.white.opacity(0.82))
            Text(subtitle)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.white.opacity(0.42))
        }
    }

    private var footer: some View {
        VStack(spacing: 6) {
            Text("UNOFFICIAL COMMUNITY PROJECT")
                .font(.system(size: 8, weight: .bold, design: .rounded))
                .tracking(1.6)
                .foregroundStyle(.white.opacity(0.3))
            Text("Steam integration adapted from Madeira · Runtime not ready")
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(.white.opacity(0.28))
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 6)
    }
}