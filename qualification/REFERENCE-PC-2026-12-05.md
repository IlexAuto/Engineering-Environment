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
