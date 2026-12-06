<# READ-ONLY validation of an engineering account (ENG-ENV-1). Prints PASS/FAIL/WARN; changes nothing. #>
param([string[]]$Repos = @('C:\Projects\Cartoner-Motion-Control','C:\Projects\Engineering-Environment'))
$r = @()
function Check($name, $ok, $detail, [switch]$Warn) { $script:r += [pscustomobject]@{ Result = $(if ($ok) {'PASS'} elseif ($Warn) {'WARN'} else {'FAIL'}); Check = $name; Detail = $detail } }
$admin = [bool]((& "$env:SystemRoot\System32\whoami.exe" /groups) -match 'S-1-5-32-544')   # full path: PATH-independent; includes deny-only (UAC-filtered) membership
Check 'Account is NOT a member of Administrators' (-not $admin) "$env:USERNAME"
Check 'XG5000 installed' (Test-Path 'C:\XG5000\XG5000.exe') 'C:\XG5000\XG5000.exe'
Check 'XG-SIM installed' (Test-Path 'C:\Program Files (x86)\LS\XGSIM_XG5000\SimCore.exe') 'XGSIM_XG5000'
Check 'C-more Micro installed' (Test-Path 'C:\Program Files (x86)\AutomationDirect\C-more micro\EA1-PGM.exe') 'EA1-PGM.exe'
$g = Get-Command git -ErrorAction SilentlyContinue; Check 'Git available' ([bool]$g) "$(if ($g) { git --version })"
$c = Get-Command code -ErrorAction SilentlyContinue; Check 'VS Code available' ([bool]$c) "$(if ($c) { $c.Source })"
if ($c) { $ext = & $c.Source --list-extensions 2>$null; Check 'Claude Code extension' ($ext -contains 'anthropic.claude-code') ''; Check 'Python extension' ($ext -contains 'ms-python.python') '' -Warn }
$py = Get-Command python -ErrorAction SilentlyContinue; Check 'Python available' ([bool]$py -and ((python --version 2>&1) -match 'Python 3')) "$(python --version 2>&1)"
foreach ($repo in $Repos) {
  Check "Repo readable: $repo" (Test-Path (Join-Path $repo '.git')) ''
  $st = git -C $repo status --porcelain 2>&1; Check "Git trusts repo (safe.directory): $repo" (-not ($st -match 'dubious ownership')) "$(if ($st -match 'dubious') {'run Set-EngUserConfig.ps1'})"
  $tmp = Join-Path $repo ".eng-write-test-$PID"; try { Set-Content $tmp 'x' -ErrorAction Stop; Remove-Item $tmp; $w=$true } catch { $w=$false }; Check "Repo writable: $repo" $w ''
}
$gn = git config --global user.name 2>$null; $ge = git config --global user.email 2>$null; Check 'Git identity (global user.name + user.email)' ([bool]$gn -and [bool]$ge) "$(if (-not ($gn -and $ge)) {'SETUP-PROCEDURE B.4'})"
$cred = git config credential.helper 2>$null; Check 'Git credential helper configured' ([bool]$cred) "$cred" -Warn
if ($env:Path -notmatch 'Microsoft VS Code\\bin' -and [Environment]::GetEnvironmentVariable('Path','User') -match 'Microsoft VS Code\\bin') { 'NOTE: VS Code bin is in the user PATH but not in this process - restart VS Code / the terminal.' }
$r | Format-Table -AutoSize | Out-String -Width 200
"FAIL count: $(@($r | Where-Object Result -eq 'FAIL').Count)"
