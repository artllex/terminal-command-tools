# Changelog

## 1.2.1 — 2026-10-29

- Windows: `-BashProfile` selects an existing profile by name or GUID and disables the automatic Enter heuristic only there. This prevents SSH/Bash command text from being selected as output while preserving other profiles.
- Existing installations can add the profile fix without uninstalling; checking and selective uninstall support the earlier ownership ledger and preserve subsequent user edits.
- Added regression coverage for inherited/explicit profile values, old-ledger upgrades, ambiguous profiles and uninstall; updated Polish/English instructions with a two-line SSH selection check.

- Rebuilt Windows, Bash and Ubuntu Desktop packages as v1.2.1 with matching bilingual download links and SHA-256 checksums.

## 1.2.0 — 2026-10-17

- One versioned GitHub release with three focused packages: Windows ZIP, Bash tar.gz and Ubuntu Desktop tar.gz.
- Each package contains its own Polish/English quick-start instructions, MIT license, version and changelog.
- Ubuntu Desktop includes Bash integration; Windows and Bash packages exclude unrelated platform installers.
- Committed package manifest, reproducible archives, a combined SHA256SUMS.txt and release-content verification.
- Updated bilingual download links and guidance for Windows-to-Linux SSH setups.

## 1.1.0 — 2026-10-16

- Ubuntu desktop configurator with an isolated WezTerm profile, application-menu entry and command-line launcher.
- Ctrl+Shift+I/O semantic selection, Ctrl+Shift+C to copy and Esc to leave selection mode.
- Optional native WezTerm installation using its upstream signed APT repository.
- Per-user file ownership checks, idempotent installation and selective uninstall preserving user edits.
- Explicit explanation of GNOME Terminal limitations and local desktop versus SSH installation in Polish and English.
- Isolated installer verification and an optional real WezTerm/Xvfb semantic-selection smoke test.

## 1.0.0 — 2026-10-16

First packaged release of **Terminal Command Tools**.

- System-wide Bash OSC 133 integration for command and output selection over SSH.
- Windows Terminal shortcut installer with Stable, Preview, unpackaged and explicit portable settings support.
- Backup, installation checking and selective removal of Windows settings.
- Existing shortcut reuse, conflict detection and custom shortcut options.
- Bash and Windows PowerShell 5.1 / PowerShell 7 verification scripts.
- Polish and English documentation and MIT license.
- Project renamed to `terminal-command-tools`. Existing integration files, backup names and installation ownership ledgers retain the `terminal-command-marks` identifier for compatibility. Existing Windows action IDs continue to be recognized through their command definitions; new actions use `User.TerminalCommandTools.*`.
