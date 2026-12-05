# Replication on another workstation (e.g. shop PC)

Windows accounts are not transferable: the target PC gets its **own** `Engineering` standard account and its own
sign-ins (Claude, GitHub).

| Item | How it reaches the new PC |
|---|---|
| This package | copy the folder (or clone if published) — contains no credentials |
| Project repositories | `git clone` from GitHub (private; owner signs in) |
| Native projects (`C:\Projects\CTN-native\…`, *.mgp, XG5000 projects) | **separate transfer** (USB/encrypted share) + SHA-256 check against evidence files |
| Private evidence not in Git (manuals, photos, backups) | separate transfer; licensed manuals are not redistributed — re-download from the vendor |
| Git bundles (`C:\Projects\CTN-backup\`) | optional offline copy; `git bundle verify` |
| Vendor tools | installed by an administrator from official sources (manifests/engineering-software.csv) |

Steps: (1) administrator installs vendor tools + Git; (2) docs/ACCOUNT-CREATION.md; (3) docs/SETUP-PROCEDURE.md;
(4) clone repositories into `C:\Projects\`; (5) copy native projects, verify hashes; (6) `Test-EngEnvironment.ps1` = 0 FAIL;
(7) `Get-EngInventory.ps1 > inventory-<PC>.txt` and compare versions with the reference PC.
