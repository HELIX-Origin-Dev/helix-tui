# Security Policy

## Security Posture

**HELIX TUI** is a reusable console UI module for PowerShell 5.1 and 7+ (Node and other ecosystems are reserved for future releases). By design:

- The module is **source-only and local**: it renders to the caller's console, performs no network activity, collects no telemetry, and writes nothing to disk beyond what the consuming script's own item Actions do.
- Item `Action` scriptblocks are supplied by the consuming script and run in the caller's session; HELIX TUI never evaluates config-file strings as code — JSON config can set data keys and item labels/details only, never actions.
- Configuration is validated on set (numeric ranges and console-color/glyph enums) and fails closed on bad values instead of rendering a corrupt frame.

## Reporting a Vulnerability

If you discover a security flaw in HELIX TUI, please report it responsibly:

- Open a **Private Security Advisory** on [GitHub Security Advisories](https://github.com/HELIX-Origin-Dev/helix-tui/security/advisories/new).
- Do not publicly disclose vulnerabilities before a fix is published.
- Include the module file and function involved, reproduction steps, and expected vs. actual behavior.
