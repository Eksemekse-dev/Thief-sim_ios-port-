# Madeira Steam port notes

Source repository: https://github.com/willfaust/madeira  
Pinned source revision: `fbad430410b4075192166172447c859714726de9`

## Included

- Steam authentication: credential login, QR login, Steam Guard polling, Keychain token storage.
- Steam CM connection and authenticated session, including reconnect and suspend/resume support.
- Owned-game and product-info retrieval.
- Windows depot selection, manifest parsing, content decryption/decompression, resumable depot downloading, and Steam install-record writing.
- A minimal SwiftUI sign-in screen and a focused Thief Simulator Game Library screen; the app UI does not expose the full Steam library.

## Explicitly excluded

- Madeira JIT / StikJIT and its pairing helper.
- Wine, FEX-Emu, DXMT, Direct3D translation, and all Windows runtime code.
- Steam Cloud, game launch, Steam DRM stubs/tickets, and Valve desktop-client emulation.

## Integration changes

- Removed MadeiraConfig dependency from SteamSignIn; feature flags now use process environment only.
- Replaced MadeiraConfig language preferences in SteamAppInfo with UserDefaults.
- Added SteamInstallFiles path validation helpers required by DepotDownloader.
- Added an Objective-C bridging header for the native LZMA, Zstandard and ZIP-chunk decoder functions.
- Added app-side SteamLibraryManager and SwiftUI views.

## Important status

This is a source port, not a verified working integration. The repository has not been built with Xcode and has not been tested against a Steam account or content server. The first engineering task after downloading the repository is to build the iOS target, resolve compiler/linker errors, and add tests before attempting a real Steam login or game download.

The downloader writes into the app's private Application Support directory. It only requests content for apps/depot IDs authorized by the signed-in Steam account. Do not add code that bypasses Steam entitlement checks or logs passwords, Steam Guard codes, access tokens, or refresh tokens.
