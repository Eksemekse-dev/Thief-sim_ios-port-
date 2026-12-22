# Thief Simulator iOS Port

An experimental, title-specific iOS compatibility project targeting **iPhone 14 Pro Max (A16 Bionic, ARM64)** first.

> **Status: early launcher prototype. The game does not run on iOS yet.**

## Important: game files are not included

This repository does **not** contain Thief Simulator game files, executable files, textures, audio, extracted assets, or other copyrighted game data.

You must own Thief Simulator on Steam and provide your own legally obtained copy. The app currently supports importing a local game folder selected by the user. The repository now includes an experimental Steam sign-in, session, owned-library, and Windows-depot download implementation derived from Madeira. It has not yet been built or validated on an iPhone. Steam ownership and depot authorization remain controlled by Steam; the app does not bypass them.

Do not upload game files, Steam credentials, account tokens, save files, or copyrighted assets to this repository or its issue tracker.

## Current prototype

- Native SwiftUI launcher interface.
- Local folder import through the iOS document picker.
- Copying imported files into the app's private container.
- Basic detection of the Windows game executable.
- Steam sign-in with password/QR and Steam Guard flows; tokens are stored in the iOS Keychain.
- Steam client session, owned-library retrieval, and an experimental Windows depot downloader.
- Download progress and cancellation UI; downloads are stored in the app's private Application Support directory.
- A placeholder asset-preparation screen for future extraction and texture processing.

## Asset preparation notes

The planned asset pipeline will inspect supported game archives, extract only the resources needed by the port, and optionally transcode supported textures into GPU-friendly formats such as ASTC when the target device supports them.

This is not implemented yet. No files are currently recompressed or converted. Smaller files on disk do not automatically mean lower RAM usage; runtime texture memory depends on the decoded format, dimensions, mipmaps, and GPU resource lifetime. The original imported files should remain unchanged.

## Platform limitations

iOS does not natively run Windows .exe files. This repository currently contains a launcher/import prototype and experimental Steam components, but no Windows compatibility layer, CPU instruction translator, DirectX-to-Metal renderer, or game runtime. Wine and Madeira JIT are intentionally not included. iOS also restricts dynamically downloaded executable code, so the eventual runtime architecture must be designed around Apple's platform and signing requirements.

## Build

Requirements:
- macOS
- Xcode 16 or newer
- iOS 17 SDK or newer
- XcodeGen

- Rust (rustup)

Build the Rust runtime first (the app links against it), then generate the Xcode project:

```sh
rustup target add aarch64-apple-ios aarch64-apple-ios-sim
cargo build --manifest-path runtime-rust/Cargo.toml --release --target aarch64-apple-ios
cargo build --manifest-path runtime-rust/Cargo.toml --release --target aarch64-apple-ios-sim
xcodegen generate
open ThiefSimLauncher.xcodeproj
```

Select an iPhone 14 Pro Max simulator or a connected device, then build and run the ThiefSimLauncher scheme.

## Repository contents

```text
ThiefSimLauncher/
  ThiefSimLauncherApp.swift
  ContentView.swift
  GameImportManager.swift
  Assets.xcassets/
project.yml
README.md
.gitignore
```

## Legal and project status

This is an unofficial community research project and is not affiliated with or endorsed by Steam, Valve, the game's publisher, or the game's developers. All trademarks belong to their respective owners.

The project is experimental. Steam authentication and downloads are not yet build-verified, and downloading a Windows game does not make it executable on iOS. Importing or downloading a game does not imply compatibility or launch support.

## Imported Steam components

The Steam authentication, session, library and depot-download code was ported from [Madeira](https://github.com/willfaust/madeira), pinned to source revision `fbad430410b4075192166172447c859714726de9`. The port excludes Madeira JIT, Wine, FEX, DXMT, Steam Cloud and game-launch/DRM components. Original copyright headers and the upstream GPL-3.0-or-later notices are retained; see `COPYING`, `LICENSE-EXCEPTION.md`, and `THIRD-PARTY-NOTICES.md`.

The Steam UI and app-specific adapters in this repository are new integration work. The port is not yet a verified, working build. In particular, native decoder linking, Steam sign-in, library retrieval, depot downloads, and iOS background behavior still need device testing.
