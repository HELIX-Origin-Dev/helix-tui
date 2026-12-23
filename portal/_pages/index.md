---
title: "HELIX TUI Documentation"
description: "Documentation for HELIX TUI — the reusable three-pane terminal UI engine for PowerShell 5.1 and 7+ scripts: configuration, item-driven runner, controls, and examples."
permalink: /
layout: docs
book: docs
modal: false
hero:
  eyebrow: HELIX Origin • Documentation
  title: "HELIX TUI"
  lead: "HELIX TUI is the reusable three-pane terminal UI engine for PowerShell 5.1 and 7+ scripts: import it once, supply your entries, and it owns rendering, navigation, and the console pane."
  actions:
    - label: "Getting Started"
      url: /user/getting-started/
      style: primary
    - label: GitHub Repository
      url: https://github.com/HELIX-Origin-Dev/helix-tui
---

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="/assets/img/readme-banner-1280x320-dark.png?v=2" />
    <source media="(prefers-color-scheme: light)" srcset="/assets/img/readme-banner-1280x320-light.png?v=2" />
    <img alt="HELIX TUI Banner" src="/assets/img/readme-banner-1280x320-dark.png?v=2" width="100%" />
  </picture>
</p>

**HELIX TUI** is the proven three-pane terminal UI from the HELIX PowerShell tools, preserved as an embeddable module so any PowerShell script can use it: your script supplies the entries (label, detail, optional action), and HELIX TUI renders the frame — actions list, details & status, retained console pane, and bottom key bar — handles navigation with content-diff redraws, and runs your actions in the caller's session. Titles, colors, glyphs, pane ratios, and minimum sizes are all configuration, set in code or loaded from JSON.

```mermaid
flowchart LR
    Items["Your items<br/>Label / Detail / Action"] --> Runner["Invoke-HelixTui<br/>navigation + keys"]
    Runner --> Draw["Draw-ThreePane<br/>diff-only row updates"]
    Runner --> Action["Item Action scriptblock<br/>(on Enter)"]
    Action --> Console["Console pane<br/>returned lines"]
    Console --> Draw
```

- **User docs:** [Getting Started](/user/getting-started/) · [TUI Layout & Usage](/user/tui/) · [Command Reference](/user/cli-reference/)
- **Developer docs:** [Architecture](/developer/architecture/) · [Testing & CI](/developer/testing-and-ci/)
