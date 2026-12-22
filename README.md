# Thief Simulator iOS Port

An experimental, title-specific iOS compatibility project targeting **iPhone 14 Pro Max (A16 Bionic, ARM64)** first.

> **Status: early launcher prototype. The game does not run on iOS yet.**

## Important: game files are not included

This repository does **not** contain Thief Simulator game files, executable files, textures, audio, extracted assets, or other copyrighted game data.

You must own Thief Simulator on Steam and provide your own legally obtained copy. The app currently supports importing a local game folder selected by the user. It does not download the game from Steam, sign in to Steam, or verify Steam ownership yet.

Do not upload game files, Steam credentials, account tokens, save files, or copyrighted assets to this repository or its issue tracker.

## Current prototype

- Native SwiftUI launcher interface.
- Local folder import through the iOS document picker.
- Copying imported files into the app's private container.
- Basic detection of the Windows game executable.
- A placeholder asset-preparation screen for future extraction and texture processing.

## Asset preparation notes

The planned asset pipeline will inspect supported game archives, extract only the resources needed by the port, and optionally transcode supported textures into GPU-friendly formats such as ASTC when the target device supports them.

This is not implemented yet. No files are currently recompressed or converted. Smaller files on disk do not automatically mean lower RAM usage; runtime texture memory depends on the decoded format, dimensions, mipmaps, and GPU resource lifetime. The original imported files should remain unchanged.

## Platform limitations

iOS does not natively run Windows .exe files. This repository currently contains only a launcher/import prototype, not a Windows compatibility layer, CPU translator, DirectX-to-Metal renderer, or game runtime. iOS also restricts dynamically downloaded executable code, so the eventual runtime architecture must be designed around Apple's platform and signing requirements.

## Build

Requirements:
- macOS
- Xcode 16 or newer
- iOS 17 SDK or newer
- XcodeGen

Generate the Xcode project:

```sh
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

The project is experimental. Importing a game folder does not imply that the game is compatible with iOS or that it can be launched.