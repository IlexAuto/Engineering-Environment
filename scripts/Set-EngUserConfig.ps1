<# STANDARD-USER configuration (ENG-ENV-1). Run inside the Engineering account. Asks before every change.
   Does NOT install vendor software, change permissions, or touch credentials. #>
param([string[]]$Repos = @('C:\Projects\Cartoner-Motion-Control','C:\Projects\Engineering-Environment'), [switch]$Yes)
$here = Split-Path -Parent $PSScriptRoot
function Ask($q) { if ($Yes) { return $true }; (Read-Host "$q [y/N]") -match '^[yY]' }
foreach ($repo in $Repos) {
  $p = $repo -replace '\\','/'
  if ((git config --global --get-all safe.directory) -notcontains $p) { if (Ask "Trust repository $p (git safe.directory)?") { git config --global --add safe.directory $p; "added safe.directory $p" } }
}
if (-not (git config --global user.name)) { "Set your Git identity:  git config --global user.name ""<name>""  and  git config --global user.email ""<e-mail>""" }
$code = Get-Command code -ErrorAction SilentlyContinue
if ($code) {
  $have = & $code.Source --list-extensions 2>$null
  Get-Content (Join-Path $here 'manifests\vscode-extensions.txt') | Where-Object { $_ -and $_ -notmatch '^\s*#' } | ForEach-Object {
    $e = $_.Trim(); if ($have -notcontains $e) { if (Ask "Install VS Code extension $e (from the Marketplace, per user)?") { & $code.Source --install-extension $e } } else { "ok $e" } }
} else { 'VS Code not found - install the USER installer from code.visualstudio.com first.' }
