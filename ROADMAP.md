# Roadmap — HELIX TUI

## Current state

- **0.1.0 (initial release):** PowerShell 5.1/7+ module with the preserved three-pane engine, full configuration (`Engine/Config.psm1`), item-driven runner (`Invoke-HelixTui`), examples, and smoke tests green on both hosts. HELIX TUI stays at 0.1.0 until this release actually ships; the release is gated on the maintainer's acceptance test in a real consumer script (the robocopy example).

## Next

- Maintainer acceptance pass on the robocopy example, then tag and publish the 0.1.0 release (GitHub Release notes rendered from `CHANGELOG.md`; module zip attached by the release workflow).

## Future (reserved for later releases)

- Node package via GitHub Packages (npm), deliberately more advanced than the PowerShell version.
- Ruby (RubyGems), Java (Maven/Gradle), .NET (NuGet), and Docker/OCI (ghcr.io) packages for every other ecosystem GitHub Packages supports.
- A GUI tool covering the dropped PowerShell tools' functionality may still happen someday (unplanned).
