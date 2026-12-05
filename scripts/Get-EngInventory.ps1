<# READ-ONLY inventory of an engineering workstation (ENG-ENV-1). Changes nothing. #>
$ErrorActionPreference = 'SilentlyContinue'
$o = [ordered]@{}
$o.Computer = $env:COMPUTERNAME; $o.User = "$env:USERDOMAIN\$env:USERNAME"
$o.IsAdministratorMember = [bool]((& "$env:SystemRoot\System32\whoami.exe" /groups) -match 'S-1-5-32-544')   # full path: PATH-independent; includes deny-only (UAC-filtered) membership
$o.ElevatedNow = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
$roots = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*','HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*','HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
$o.Software = Get-ItemProperty $roots | Where-Object { $_.DisplayName -match 'XG5000|XGSIM|C-more|^Git |Visual Studio Code|^Python' } | Sort-Object DisplayName | ForEach-Object { "$($_.DisplayName) | $($_.DisplayVersion) | $(if ($_.PSPath -match 'HKEY_CURRENT_USER') {'per-user'} else {'machine'})" }
$code = Get-Command code -ErrorAction SilentlyContinue
$o.VSCode = if ($code) { $code.Source } else { 'not found' }
$o.VSCodeExtensions = if ($code) { & $code.Source --list-extensions 2>$null } else { @() }
$o.Git = (git --version 2>$null); $o.Python = (python --version 2>&1)
$o.XG5000Manifest = ([regex]::Match([Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes('C:\XG5000\XG5000.exe')), 'requestedExecutionLevel level="(\w+)"')).Groups[1].Value
$o.Repositories = Get-ChildItem C:\Projects -Directory | Where-Object { Test-Path (Join-Path $_.FullName '.git') } | Select-Object -ExpandProperty FullName
$o.GetEnumerator() | ForEach-Object { if ($_.Value -is [array]) { "$($_.Key):"; $_.Value | ForEach-Object { "  $_" } } else { "$($_.Key): $($_.Value)" } }
