<# STANDARD-USER: restore per-user vendor settings that per-machine installers only write for the INSTALLING user.
   ENG-ENV-1 finding: the XG5000 MSI (component "ENG", Registry table) writes
     HKCU\Software\LGIS\PADT\LANGUAGE  Directory = l.eng
   only into the installing account. Without it XG5000 fails at start with
     "'C:\XG5000\' is not a valid path" (it opens C:\XG5000\<language folder>\*.mdb).
   This script copies the machine-wide value (HKLM\SOFTWARE\WOW6432Node\LGIS\PADT\LANGUAGE) into the CURRENT user's
   HKCU if missing. Writes only the current user's own registry; no admin, no security change. #>
param([switch]$Yes)
$hkcu = 'HKCU:\Software\LGIS\PADT\LANGUAGE'
$cur = (Get-ItemProperty $hkcu -ErrorAction SilentlyContinue).Directory
$machine = (Get-ItemProperty 'HKLM:\SOFTWARE\WOW6432Node\LGIS\PADT\LANGUAGE' -ErrorAction SilentlyContinue).Directory
if ($cur) { "XG5000 language folder already set for $env:USERNAME : $cur"; return }
if (-not $machine) { "Machine-wide XG5000 language value not found - is XG5000 installed?"; return }
if (-not (Test-Path "C:\XG5000\$machine")) { "Folder C:\XG5000\$machine missing - not setting"; return }
if (-not $Yes) { if ((Read-Host "Set $hkcu Directory = $machine for user $env:USERNAME ? [y/N]") -notmatch '^[yY]') { 'skipped'; return } }
if (-not (Test-Path $hkcu)) { New-Item -Path $hkcu | Out-Null }       # key absent: create (no -Force: never overwrite)
New-ItemProperty -Path $hkcu -Name Directory -Value $machine -PropertyType String | Out-Null
"set: $hkcu Directory = $((Get-ItemProperty $hkcu).Directory)"
