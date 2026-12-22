// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright 2026 125hz
// Madeira Converter Exception: see LICENSE-EXCEPTION.md

import Foundation
import os

/// Logging for Steam sign-in.
///
/// `event` lines are the always-on, low-volume record ([steam-signin]). They
/// never contain tokens, passwords, Steam Guard codes, account names, Steam
/// IDs or message payloads.
///
/// `trace` lines are protocol-level detail, off by default. Enable with
/// `MADEIRA_STEAM_TRACE=1` in the process environment. They are still written
/// without credentials or payload bytes.
enum SteamLog {
    private static let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "dev.eksemekse.thiefsimlauncher",
        category: "Steam"
    )

    static let tracing = SteamSignIn.flag("MADEIRA_STEAM_TRACE", default: false)

    static func trace(_ message: @autoclosure () -> String) {
        guard tracing else { return }
        let messageText = message()
        logger.debug("\(messageText, privacy: .public)")
    }

    static func event(_ message: String) {
        logger.info("\(message, privacy: .public)")
    }
}
