# Qualification record — reference PC (DESKTOP-8L2USAO), 2026-12-05

| Check (Engineering standard account) | Result |
|---|---|
| Account `Engineering` exists, member of Users, NOT of Administrators | PASS (verified from the admin session: Administrators = Administrator, Shop) |
| XG5000 4.82.1 first start | FAIL → "'C:\XG5000\' is not a valid path"; cause: per-user value HKCU\Software\LGIS\PADT\LANGUAGE\Directory written by the MSI only for the installing user |
| Fix `scripts/Set-EngVendorUserSettings.ps1` | applied by the owner |
| XG5000 start after fix, no elevation | PASS (owner report) |
| Disposable project `C:\Projects\CTN-native\xg5000\QUAL-XG5000.xgwx` (XGB IEC, XEM-DP32HP) save + reopen | PASS (file owner DESKTOP-8L2USAO\Engineering, 15:48) |
| C-more Micro start | PASS (owner report) |
| XG-SIM | to verify in CP5 (Tools → Start Simulator) |

## Setup §B verification — Claude in the Engineering account, 2026-12-05 (read-only except Git safe.directory)

| Check | Result |
|---|---|
| Test-EngEnvironment.ps1 (process PATH as inherited) | 3 FAIL: VS Code, Python, safe.directory |
| VS Code 1.149.0 user install + Claude Code extension | PASS — the FAIL was a stale PATH in the running VS Code process (user PATH contains `...\Microsoft VS Code\bin`); re-run with registry PATH = PASS. Restart VS Code to clear. |
| Git safe.directory | set by Claude (`git config --global --add safe.directory`) for Cartoner-Motion-Control and Engineering-Workstation (now Engineering-Environment; both owned by `Shop`) → PASS |
| Python | **FAIL** — `python` resolves only to the Microsoft Store alias. The "machine" Python 3.12.10 entries in the inventory have no interpreter reachable from this account (not in Program Files, not on the machine PATH). Owner installs Python 3 per user (§B.2). |
| ms-python.python extension | WARN (optional; owner installs) |
| Git identity | not set (validator check added: FAIL until §B.4 is done) |
| GitHub sign-in | not done (§B.6) |
| Repository / bundle / native integrity | fsck clean; HEAD = origin = 5dd60cf; CTN-DEV-5D bundle SHA-256 and `git bundle verify` OK; native *.mgp SHA-256 = recorded values |
| Machine PATH | contains `C:\Users\Administrator\AppData\Local\Microsoft\WindowsApps` (a per-user path in the machine PATH; harmless, an administrator may remove it) |
| Shop session | still signed in (disconnected) with **XG5000 and C-more (EA1-PGM) running**, contrary to the transition rule; the owner must close them before CP5 |
| Shop-created C-more export files (`C:\Projects\CTN-native\cmore\*.CSV`, upper-case extension) | not readable from Engineering (explicit file ACL); the evidence copies in the repository are unaffected |
| Validator gap | Test-EngEnvironment.ps1 did not check the Git identity or flag a stale process PATH → both added |

## Setup §B completion — 2026-12-05 (later)

| Check | Result |
|---|---|
| Python (owner, python.org, per user) | PASS — 3.12.10 at `%LOCALAPPDATA%\Programs\Python\Python312`; user PATH lists it (and Scripts, Launcher) **before** `WindowsApps`, so the Store alias is shadowed; `py -0p` = 3.12 only. Note: manifest lists 3.14.x; 3.12.10 accepted (stdlib-only project). |
| Git identity | PASS — set by Claude after owner confirmation (global, Engineering account), same identity as all earlier Cartoner commits |
| Offline regression (Cartoner, `python -I -m unittest discover -s tests/offline -t .`) | **300 tests OK** (245 s) — equal to the CTN-DEV-5D recorded result |
| Test-EngEnvironment.ps1 with registry PATH | **FAIL count 0** (1 WARN: optional ms-python.python). The running VS Code process still has the old PATH → restart VS Code. |
| Vendor apps in the Shop session | closed (no XG5000 / EA1-PGM / SimCore processes in any session) |
| QUAL-XG5000 project | unlocked; SHA-256 `.xgwx` a3426f4b9dad77c06e691b86b5c523ace050dd2848df9b116685c2baf4044cb3, `.state` b1f45224c697188e0f2bcc909c3ecb41c13859d52c4587407f3934835acbf81a (owner Engineering) |
| GitHub sign-in (§B.6) | PASS — owner authorized Git Credential Manager; `git ls-remote` and push of Cartoner OK |
| Publication of this package | secrets scan clean; private GitHub repo not yet created (no `gh` CLI on this PC) — local bundle `C:\Projects\CTN-backup\Engineering-Workstation-ENG-ENV-1.bundle` (historical file name, kept) |
| Sessions | Shop still **signed in** (active on console) while Engineering is disconnected — sign Shop out before CP5 |

## Package rename — 2026-12-06 (owner decision)

| Check | Result |
|---|---|
| Folder `C:\Projects\Engineering-Workstation` → `C:\Projects\Engineering-Environment` | renamed in place (Rename-Item, Engineering account) |
| Git history | preserved — 6 commits, HEAD before rename 89cc0c6, `git fsck` clean |
| Git safe.directory | old path removed, new path added (global, Engineering) |
| Scripts / docs / manifests | paths and package name updated; generic "workstation" → "PC"; validator and Set-EngUserConfig default repo list include this package |
| Historical bundle `Engineering-Workstation-ENG-ENV-1.bundle` | file name kept (hash recorded); new bundles use the new name |
