# Workstation qualification checklist (destination PC; Claude executes after arrival)

Context: development moves from the **Shop PC** (DESKTOP-8L2USAO, reference record
`qualification/REFERENCE-PC-2026-12-05.md`) to the **Workstation** (the home engineering/CAD PC). Do **not** assume
the Workstation has the same versions, paths, permissions or licences as the Shop PC.
- Preserve existing software and every other engineering project on the Workstation.
- Do not reinstall a component that already qualifies.
- Installations are done by the owner or an administrator. Claude does not install software and does not elevate.

Record the results in `qualification/WORKSTATION-<date>.md`, using the same table format as the reference record.

## A. Identity and account (read-only)

| # | Check | Command / method | Pass |
|---|---|---|---|
| A1 | Computer name recorded | `hostname` | recorded |
| A2 | Signed in as **Engineering** | `whoami` | `<pc>\Engineering` |
| A3 | Engineering is not an administrator | `whoami /groups` → no `S-1-5-32-544` enabled; Medium integrity | yes |
| A4 | Claude/VS Code not elevated | `whoami /groups` shows `Mandatory Label\Medium` | yes |

## B. Tools (versions; Shop PC reference in brackets)

| # | Component | Check | Reference (Shop PC 2026-12-06) | Pass rule |
|---|---|---|---|---|
| B1 | Git for Windows | `git --version` | 2.55.0 | any 2.4x+; `git fsck` works |
| B2 | Python | `python -c "import sys;print(sys.version)"`; `where python` | 3.12.10 per user, before WindowsApps in PATH | 3.12+; not the Store alias |
| B3 | VS Code | `code --version` | 1.149.0 (user install) | starts; restart after PATH changes |
| B4 | Claude Code extension | VS Code Extensions | 2.1.x | signed in |
| B5 | GitHub authentication | `git ls-remote https://github.com/IlexAuto/Cartoner-Motion-Control.git` | Git Credential Manager | lists refs (owner signs in; never store tokens in files) |
| B6 | XG5000 | Help › About; `C:\XG5000` | 4.82.1 (incl. XG-PM) | 4.82.1 preferred. A different version must be recorded and the native rules (NC-xxx) and code costs re-checked before measurements are compared. |
| B7 | XG5000 language folder | first start in Engineering | fix: `scripts\Set-EngVendorUserSettings.ps1` (HKCU `LGIS\PADT\LANGUAGE\Directory = l.eng`) | starts with no "not a valid path" message |
| B8 | XG5000 standard-user start | Start menu | no UAC prompt (`highestAvailable` → unelevated for standard users) | no UAC; if a prompt appears: cancel, stop, report |
| B9 | XG5000 install-folder ACL | `icacls C:\XG5000` | Authenticated Users: Modify | write access without elevation |
| B10 | XG-SIM | XG5000 Tools › Start Simulator, with a disposable project | XGSIM_XG5000 1.00.0000 | connects (`L, SIMULATOR`). If the first start fails, stop the idle SimCore process and retry. |
| B11 | C-more Micro Programming Software | start; open `CTN_DEV5D_HMI.mgp` | 4.51.0.0 | opens; no UAC |
| B12 | StepperOnline A6 debugging software | presence and version only | not installed on the Shop PC (owner to provide the official source) | record presence. **Do not connect to a drive.** |
| B13 | Drivers (USB-serial / PLC USB) | Device Manager, read-only | not required for offline work | record only; no installation for offline work |
| B14 | Licences | vendor software licence or activation status | XG5000, XG-SIM and C-more are free downloads from the vendors (to be confirmed per vendor terms) | record; never copy licence keys |

## C. Repositories and package

| # | Check | Pass |
|---|---|---|
| C1 | The USB package's SHA256SUMS.txt verifies | 0 mismatches |
| C2 | Both repositories present. If one already existed: its state was recorded first, it was not dirty (or was preserved), and it fast-forwarded only | yes |
| C3 | Cartoner on `development/CTN-DEV-6`, HEAD = origin = the manifest's identity (or later); `git fsck` clean | yes |
| C4 | Engineering-Environment on `master`, HEAD = origin | yes |
| C5 | `git config --global user.name/user.email` set (same identity as earlier commits, with owner confirmation) | yes |
| C6 | `safe.directory` entries, only where Git requires them | yes |

## D. Functional qualification

| # | Check | Pass |
|---|---|---|
| D1 | `scripts\Test-EngEnvironment.ps1` | FAIL count 0 |
| D2 | Cartoner offline regression: `python -I -m unittest discover -s tests/offline -t .` | 331 OK (or the count recorded at the latest commit) |
| D3 | `python tools\xg5000_native_rules.py` | exit code 0 |
| D4 | XG5000 opens `CTN_DEV6_MEASURE.xgwx` offline. Check Program with *Check program size* gives the recorded value: 351 008 B for the saved X6 state, 0 errors. | matches. A different value means a different tool version; record it. |
| D5 | XG5000 opens `CTN_DEV6_APP.xgwx` and `CTN_DEV6_SELFTEST.xgwx` offline | opens |
| D6 | GUI automation geometry: the XG5000 window at 25,30,1440×734 (`Set-WindowRect`); display scaling recorded | recorded. If scaling differs from the Shop PC, re-learn coordinates before running entry scripts. |
| D7 | `Test-NoPlcLink` (tools/gui/GuiAuto.psm1) | OK, no PLC link |

## E. Not part of qualification

- No connection to the PLC, HMI or drives.
- No downloads.
- No change to drive parameters.
- No administrator elevation of Claude or VS Code.
