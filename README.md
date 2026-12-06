# Engineering-Environment — reusable AI-assisted engineering environment (ENG-ENV-1)

Portable setup package for Windows engineering PCs (LS XG5000 / XG-PM / XG-SIM, AutomationDirect C-more,
VS Code + Claude Code, Python, Git). Project-independent; first used for Cartoner Motion Control.

**Name:** this package was renamed from *Engineering-Workstation* to *Engineering-Environment* on 2026-12-06 (owner decision: "Workstation" identifies the owner's home engineering/CAD computer). Git history is unchanged. Local path `C:\Projects\Engineering-Environment`; private remote `IlexAuto/Engineering-Environment`. Windows account name stays `Engineering`.

**Principles:** dedicated local **standard** account (`Engineering`, never Administrator); machine-wide vendor
tools reused; per-user tools installed by the user from official sources; no passwords, tokens, keys or licences
in this package; every script prints what it does; administrator actions are listed separately and done by the owner.

| Path | Purpose |
|---|---|
| docs/ACCOUNT-CREATION.md | owner steps: create the Engineering standard account |
| docs/SETUP-PROCEDURE.md | per-account setup (standard-user actions) and validation |
| docs/TRANSFER-PROCEDURE.md | replication on another PC (e.g. shop PC) |
| docs/XG5000-AUTOMATION.md | reusable, offline-only XG5000 desktop-automation techniques (grids, tree, exports, XG-SIM) |
| scripts/Get-EngInventory.ps1 | **read-only** inventory: account, groups, tools, versions, repos |
| scripts/Test-EngEnvironment.ps1 | **read-only** validation (PASS/FAIL per check) |
| scripts/Set-EngUserConfig.ps1 | standard-user configuration: VS Code extensions from the manifest, Git safe.directory for listed repos (asks before each change) |
| scripts/Set-EngVendorUserSettings.ps1 | standard-user fix of per-user vendor settings (XG5000 language folder) |
| manifests/vscode-extensions.txt | required / optional VS Code extensions |
| manifests/python-requirements.txt | Python packages (stdlib-only projects need none) |
| manifests/engineering-software.csv | vendor software, scope, official source |
| manifests/repositories.csv | project repositories (path, remote) — no credentials |
