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
| Git safe.directory | set by Claude (`git config --global --add safe.directory`) for Cartoner-Motion-Control and Engineering-Workstation (both owned by `Shop`) → PASS |
| Python | **FAIL** — `python` resolves only to the Microsoft Store alias. The "machine" Python 3.12.10 entries in the inventory have no interpreter reachable from this account (not in Program Files, not on the machine PATH). Owner installs Python 3 per user (§B.2). |
| ms-python.python extension | WARN (optional; owner installs) |
| Git identity | not set (validator check added: FAIL until §B.4 is done) |
| GitHub sign-in | not done (§B.6) |
| Repository / bundle / native integrity | fsck clean; HEAD = origin = 5dd60cf; CTN-DEV-5D bundle SHA-256 and `git bundle verify` OK; native *.mgp SHA-256 = recorded values |
| Machine PATH | contains `C:\Users\Administrator\AppData\Local\Microsoft\WindowsApps` (a per-user path in the machine PATH; harmless, an administrator may remove it) |
| Shop session | still signed in (disconnected) with **XG5000 and C-more (EA1-PGM) running**, contrary to the transition rule; the owner must close them before CP5 |
| Shop-created C-more export files (`C:\Projects\CTN-native\cmore\*.CSV`, upper-case extension) | not readable from Engineering (explicit file ACL); the evidence copies in the repository are unaffected |
| Validator gap | Test-EngEnvironment.ps1 did not check the Git identity or flag a stale process PATH → both added |
