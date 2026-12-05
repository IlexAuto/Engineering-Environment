# Engineering account setup (standard user)

## A. XG5000 qualification (before installing anything)
0. **Known first-start fix (ENG-ENV-1):** XG5000 shows "'C:\XG5000' is not a valid path" in any account other than the
   installing one (its MSI writes the per-user value `HKCU\Software\LGIS\PADT\LANGUAGE\Directory = l.eng` only for the
   installer). Run once in the new account:
   `powershell -NoProfile -ExecutionPolicy Bypass -File C:\Projects\Engineering-Workstation\scripts\Set-EngVendorUserSettings.ps1`
1. Start → XG5000. **Expected: no UAC prompt.** (If a UAC/credential prompt appears: press *No/Cancel*, stop, report.)
2. Project → New Project: name `QUAL-XG5000`, location `C:\Projects\CTN-native\xg5000\`, series XGB (IEC), CPU XEM-DP32HP → OK.
3. File → Save; close XG5000; start again; open `QUAL-XG5000` → it must open.
4. Start C-more micro and XG-SIM (Tools → Start Simulator is used later) — confirm both start without UAC.

## B. User tools (official sources, per user, no admin)
1. VS Code **User Installer** from code.visualstudio.com.
2. Python 3 from python.org ("Install for me only") or Microsoft Store — or use the machine-wide Python 3.12 if present.
3. `powershell -ExecutionPolicy Bypass -File C:\Projects\Engineering-Workstation\scripts\Set-EngUserConfig.ps1`
   (asks before each change: Git safe.directory for the listed repositories, VS Code extensions from the manifest).
4. `git config --global user.name "<name>"` and `git config --global user.email "<e-mail>"`.
5. In VS Code: open `C:\Projects\Cartoner-Motion-Control`, open Claude Code, sign in (owner's normal sign-in).
6. Terminal: `git -C C:\Projects\Cartoner-Motion-Control fetch` → Git Credential Manager opens the GitHub sign-in.
7. Validate: `scripts\Test-EngEnvironment.ps1` → FAIL count 0.
