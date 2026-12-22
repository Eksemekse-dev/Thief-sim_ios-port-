# Third-party notices

## Madeira Steam components

The files under `ThiefSimLauncher/Steam/` that retain their upstream SPDX headers are derived from the Steam authentication, session, library and depot-download components of [Madeira](https://github.com/willfaust/madeira), pinned to revision `fbad430410b4075192166172447c859714726de9`.

Those source files identify themselves as GPL-3.0-or-later and retain the upstream copyright and provenance notices, including Copyright 2026 Jfishin and 125hz where stated. The source repository's GPL text is included as `COPYING`; its additional-permission text is retained as `LICENSE-EXCEPTION.md`. See `docs/MADEIRA_STEAM_PORT.md` for the ported and excluded components.

The Steam sign-in source documents that its upstream author permitted its use in Madeira. Preserve the per-file attribution and provenance comments in any redistribution.

## Zstandard educational decoder

`ThiefSimLauncher/Steam/Native/zstd_edu.c` is the Zstandard educational decoder from the Madeira Steam content implementation. Its header identifies Meta Platforms, Inc. and affiliates as copyright holder and offers a BSD-style / GPL-2.0 dual license. The BSD-3-Clause option is selected here; its license text is in `LICENSES/ZSTD-BSD.txt`.

## System libraries

The content decoder links Apple's iOS SDK system libraries/frameworks, including liblzma, zlib, CommonCrypto and Compression. No liblzma source code is bundled in this repository.
