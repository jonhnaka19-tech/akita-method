#Requires -Version 5.1
<#
.SYNOPSIS
  Akita Method v2.0 — Installer (PowerShell)

.DESCRIPTION
  Installs Akita Method into ~/.claude/ on Windows.
  Compatible with Windows PowerShell 5.1+ and PowerShell 7+.

.PARAMETER Mode
  install (default), update, uninstall, check

.PARAMETER Force
  Skip confirmations

.EXAMPLE
  .\install.ps1
  .\install.ps1 -Mode update
  .\install.ps1 -Mode uninstall
  .\install.ps1 -Mode check
#>

[CmdletBinding()]
param(
  [ValidateSet('install', 'update', 'uninstall', 'check')]
  [string]$Mode = 'install',
  [switch]$Force
)

$ErrorActionPreference = 'Stop'
$VERSION = '2.0.0'

# Paths
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$PackageDir = Split-Path -Parent $ScriptDir
$ContentDir = Join-Path $PackageDir 'content'
$ClaudeHome = Join-Path $env:USERPROFILE '.claude'
$AkitaHome = Join-Path $ClaudeHome 'akita-method'
$BackupDir = Join-Path $ClaudeHome ".akita-backups\$(Get-Date -Format 'yyyyMMdd-HHmmss')"

# ═══════════════════════════════════════════════════════
# Helpers
# ═══════════════════════════════════════════════════════

function Write-Section($Msg) { Write-Host "`n═══ $Msg ═══" -ForegroundColor Blue }
function Write-Log($Msg) { Write-Host "▶ $Msg" -ForegroundColor Cyan }
function Write-OK($Msg) { Write-Host "✓ $Msg" -ForegroundColor Green }
function Write-Warn($Msg) { Write-Host "⚠ $Msg" -ForegroundColor Yellow }
function Write-Err($Msg) { Write-Host "✗ $Msg" -ForegroundColor Red }

function Confirm-Action($Msg) {
  if ($Force) { return $true }
  $resp = Read-Host "$Msg [y/N]"
  return $resp -match '^[Yy]'
}

# ═══════════════════════════════════════════════════════
# Detect framework
# ═══════════════════════════════════════════════════════

function Get-Framework {
  $detected = @()
  foreach ($fw in @('aiox-core', 'bmad', 'gsd')) {
    if ((Test-Path ".$fw") -or (Test-Path "$env:USERPROFILE\.$fw")) {
      $detected += $fw.ToUpper()
    }
  }
  if ($detected.Count -eq 0) { return 'standalone' }
  return ($detected -join ', ')
}

# ═══════════════════════════════════════════════════════
# Check existing
# ═══════════════════════════════════════════════════════

function Get-ExistingVersion {
  $vfile = Join-Path $AkitaHome 'VERSION'
  if (Test-Path $vfile) {
    return (Get-Content $vfile -Raw).Trim()
  }
  return 'none'
}

# ═══════════════════════════════════════════════════════
# Backup
# ═══════════════════════════════════════════════════════

function Invoke-Backup {
  Write-Log "Creating backup at $BackupDir"
  New-Item -ItemType Directory -Path $BackupDir -Force | Out-Null

  $items = @('CLAUDE.md', 'settings.json', 'rules', 'commands', 'skills', 'akita-method')
  foreach ($item in $items) {
    $src = Join-Path $ClaudeHome $item
    if (Test-Path $src) {
      Copy-Item -Path $src -Destination $BackupDir -Recurse -Force -ErrorAction SilentlyContinue
    }
  }
  Write-OK "Backup complete"
}

# ═══════════════════════════════════════════════════════
# Install global layer
# ═══════════════════════════════════════════════════════

function Install-Global {
  Write-Section "Installing global layer ($ClaudeHome)"

  # Create directories
  $dirs = @(
    "$ClaudeHome\rules",
    "$ClaudeHome\commands\akita",
    "$ClaudeHome\skills\akita-method\reference",
    "$ClaudeHome\skills\akita-method\templates",
    "$AkitaHome\hooks",
    "$AkitaHome\logs",
    "$AkitaHome\adapters"
  )
  foreach ($d in $dirs) {
    New-Item -ItemType Directory -Path $d -Force | Out-Null
  }

  # Rules
  Write-Log "Installing 6 rules..."
  Copy-Item -Path "$ContentDir\global\rules\akita-*.md" -Destination "$ClaudeHome\rules\" -Force
  Write-OK "Rules installed"

  # Commands
  Write-Log "Installing 9 slash commands..."
  Copy-Item -Path "$ContentDir\global\commands\akita\*.md" -Destination "$ClaudeHome\commands\akita\" -Force
  Write-OK "Commands installed"

  # Skill
  Write-Log "Installing skill..."
  Copy-Item -Path "$ContentDir\global\skills\akita-method\SKILL.md" -Destination "$ClaudeHome\skills\akita-method\" -Force
  Copy-Item -Path "$ContentDir\global\skills\akita-method\reference\*.md" -Destination "$ClaudeHome\skills\akita-method\reference\" -Force
  Copy-Item -Path "$ContentDir\global\skills\akita-method\templates\*.md" -Destination "$ClaudeHome\skills\akita-method\templates\" -Force
  Write-OK "Skill installed"

  # Hooks
  Write-Log "Installing 7 hooks..."
  Copy-Item -Path "$ContentDir\global\akita-method\hooks\*.sh" -Destination "$AkitaHome\hooks\" -Force
  Write-OK "Hooks installed"
  Write-Warn "On Windows, hooks run via Git Bash or WSL (bash interpreter required)"

  # Master guide
  Write-Log "Installing master guide..."
  Copy-Item -Path "$PackageDir\AKITA-INTEGRATION-GUIDE-v2.md" -Destination "$AkitaHome\" -Force
  Write-OK "Master guide installed"

  # Adapters
  Write-Log "Installing adapters..."
  if (Test-Path "$PackageDir\adapters") {
    Get-ChildItem "$PackageDir\adapters\*.md" | ForEach-Object {
      Copy-Item -Path $_.FullName -Destination "$AkitaHome\adapters\" -Force
    }
  }

  # Metadata
  Set-Content -Path "$AkitaHome\VERSION" -Value $VERSION -Encoding utf8
  $framework = Get-Framework
  $metadata = @"
date=$(Get-Date -Format 'yyyy-MM-ddTHH:mm:ssZ')
mode=$framework
script=$ScriptDir
user=$env:USERNAME
hostname=$env:COMPUTERNAME
"@
  Set-Content -Path "$AkitaHome\INSTALLED_AT" -Value $metadata -Encoding utf8
  Write-OK "Metadata written"
}

# ═══════════════════════════════════════════════════════
# Merge settings.json
# ═══════════════════════════════════════════════════════

function Merge-Settings {
  Write-Section "Merging hook configuration"

  $source = "$ContentDir\global\akita-method\settings.akita.json"
  $target = "$ClaudeHome\settings.json"

  $akitaJson = Get-Content $source -Raw | ConvertFrom-Json

  # Expand ${HOME} placeholders
  $homePath = $env:USERPROFILE -replace '\\', '/'
  function Expand-Home($Obj) {
    if ($Obj -is [string]) {
      return $Obj -replace '\$\{HOME\}', $homePath
    }
    if ($Obj -is [array]) {
      return $Obj | ForEach-Object { Expand-Home $_ }
    }
    if ($Obj -is [PSCustomObject]) {
      $newObj = [ordered]@{}
      foreach ($prop in $Obj.PSObject.Properties) {
        $newObj[$prop.Name] = Expand-Home $prop.Value
      }
      return [PSCustomObject]$newObj
    }
    return $Obj
  }
  $akitaExpanded = Expand-Home $akitaJson

  if (-not (Test-Path $target)) {
    Write-Log "No existing settings.json — copying Akita template directly"
    $akitaExpanded | ConvertTo-Json -Depth 20 | Set-Content -Path $target -Encoding utf8
    Write-OK "settings.json created"
    return
  }

  Write-Log "Existing settings.json — merging Akita hooks"

  $existing = Get-Content $target -Raw | ConvertFrom-Json

  if (-not $existing.PSObject.Properties['hooks']) {
    $existing | Add-Member -MemberType NoteProperty -Name 'hooks' -Value ([PSCustomObject]@{})
  }

  foreach ($eventProp in $akitaExpanded.hooks.PSObject.Properties) {
    $eventName = $eventProp.Name
    $akitaHooks = $eventProp.Value

    if (-not $existing.hooks.PSObject.Properties[$eventName]) {
      $existing.hooks | Add-Member -MemberType NoteProperty -Name $eventName -Value @()
    }

    $current = $existing.hooks.$eventName
    if ($current -isnot [array]) { $current = @($current) }

    foreach ($ah in $akitaHooks) {
      $exists = $false
      foreach ($eh in $current) {
        if ($eh.PSObject.Properties['_akita'] -and $eh._akita -eq $ah._akita) {
          $exists = $true; break
        }
      }
      if (-not $exists) {
        $current += $ah
      }
    }
    $existing.hooks.$eventName = $current
  }

  $existing | ConvertTo-Json -Depth 20 | Set-Content -Path $target -Encoding utf8
  Write-OK "Hooks merged into existing settings.json"
}

# ═══════════════════════════════════════════════════════
# Append CLAUDE.md
# ═══════════════════════════════════════════════════════

function Update-ClaudeMd {
  Write-Section "Updating ~/.claude/CLAUDE.md"

  $target = "$ClaudeHome\CLAUDE.md"
  $marker = "# AKITA METHOD v$VERSION"

  if ((Test-Path $target) -and (Select-String -Path $target -Pattern ([regex]::Escape($marker)) -Quiet)) {
    Write-Log "Akita marker already present — skipping append"
    return
  }

  $appendix = @"

$marker

The Akita Method is installed and active. Rules in ``~/.claude/rules/akita-*.md``
are auto-loaded for all code work. Hooks in ``~/.claude/settings.json`` enforce
discipline at git/edit/prompt events.

For full reference: ``$AkitaHome\AKITA-INTEGRATION-GUIDE-v2.md``
For diagnostics: ``/akita:doctor``
For decision tree: ``~/.claude/skills/akita-method/reference/decision-tree.md``

"@

  Add-Content -Path $target -Value $appendix -Encoding utf8
  Write-OK "CLAUDE.md updated"
}

# ═══════════════════════════════════════════════════════
# Final report
# ═══════════════════════════════════════════════════════

function Show-Report($Framework) {
  Write-Section "Installation complete"

  Write-Host @"

  ✓ Akita Method v$VERSION installed

  Detected framework: $Framework

  Installed in:
    - $ClaudeHome\rules\akita-*.md     (6 rules)
    - $ClaudeHome\commands\akita\      (9 slash commands)
    - $ClaudeHome\skills\akita-method\ (skill + 4 references + 5 templates)
    - $AkitaHome\hooks\                (7 hooks)
    - $AkitaHome\AKITA-INTEGRATION-GUIDE-v2.md
    - $AkitaHome\adapters\             (framework integration docs)

  Backup at: $BackupDir

  Next steps:

    1. Restart Claude Code session for changes to take effect

    2. Verify installation:
       /akita:doctor

    3. For new project (greenfield):
       /akita:setup-suite

    4. For existing project (brownfield without tests):
       /akita:audit

    5. For framework-specific integration tips:
       Get-Content $AkitaHome\adapters\$($Framework.ToLower()).adapter.md

  Documentation:
    - Master guide: $AkitaHome\AKITA-INTEGRATION-GUIDE-v2.md
    - Decision trees: ~/.claude/skills/akita-method/reference/decision-tree.md
    - Source quotes: ~/.claude/skills/akita-method/reference/source-quotes.md

  Note for Windows: Hook scripts (.sh) require bash interpreter.
  Install Git for Windows (provides Git Bash) or use WSL.

  A IA reflete quem você é. Use com disciplina.

"@ -ForegroundColor Green
}

# ═══════════════════════════════════════════════════════
# Uninstall
# ═══════════════════════════════════════════════════════

function Invoke-Uninstall {
  Write-Section "Uninstalling Akita Method"

  if (-not (Confirm-Action "This will remove ALL Akita-namespaced files. Continue?")) {
    Write-Log "Aborted by user"
    return
  }

  Invoke-Backup

  Get-ChildItem "$ClaudeHome\rules\akita-*.md" -ErrorAction SilentlyContinue | Remove-Item -Force
  Write-OK "Rules removed"

  Remove-Item -Path "$ClaudeHome\commands\akita" -Recurse -Force -ErrorAction SilentlyContinue
  Write-OK "Commands removed"

  Remove-Item -Path "$ClaudeHome\skills\akita-method" -Recurse -Force -ErrorAction SilentlyContinue
  Write-OK "Skill removed"

  Remove-Item -Path $AkitaHome -Recurse -Force -ErrorAction SilentlyContinue
  Write-OK "akita-method directory removed"

  # Clean settings.json
  $settingsPath = "$ClaudeHome\settings.json"
  if (Test-Path $settingsPath) {
    try {
      $s = Get-Content $settingsPath -Raw | ConvertFrom-Json
      if ($s.PSObject.Properties['hooks']) {
        foreach ($eventName in @($s.hooks.PSObject.Properties.Name)) {
          $filtered = $s.hooks.$eventName | Where-Object { -not $_.PSObject.Properties['_akita'] }
          if ($filtered.Count -eq 0) {
            $s.hooks.PSObject.Properties.Remove($eventName)
          } else {
            $s.hooks.$eventName = $filtered
          }
        }
      }
      $s | ConvertTo-Json -Depth 20 | Set-Content $settingsPath -Encoding utf8
      Write-OK "settings.json cleaned"
    } catch {
      Write-Warn "Could not clean settings.json: $_"
    }
  }

  Write-Host @"

  ✓ Akita Method uninstalled.

  Backup preserved at: $BackupDir
  To restore: Copy-Item -Path $BackupDir\* -Destination $ClaudeHome -Recurse -Force

"@ -ForegroundColor Green
}

# ═══════════════════════════════════════════════════════
# Check
# ═══════════════════════════════════════════════════════

function Invoke-Check {
  Write-Section "Checking Akita Method installation"

  $issues = 0

  if (-not (Test-Path "$AkitaHome\VERSION")) {
    Write-Err "Akita Method not installed"
    exit 1
  }
  Write-OK "Version: $(Get-Content "$AkitaHome\VERSION" -Raw)"

  $rules = @('akita-core-tdd', 'akita-core-security', 'akita-core-scalability', 'akita-core-debt', 'akita-support-operations', 'akita-philosophy')
  foreach ($r in $rules) {
    if (Test-Path "$ClaudeHome\rules\$r.md") {
      Write-OK "Rule: $r"
    } else {
      Write-Err "Rule MISSING: $r"; $issues++
    }
  }

  $cmds = @('plan', 'audit', 'setup-suite', 'check', 'pay-debt', 'cross-review', 'extract-skill', 'status', 'doctor')
  foreach ($c in $cmds) {
    if (Test-Path "$ClaudeHome\commands\akita\$c.md") {
      Write-OK "Command: /akita:$c"
    } else {
      Write-Err "Command MISSING: /akita:$c"; $issues++
    }
  }

  $hooks = @('akita-precommit-gate', 'akita-prepush-gate', 'akita-predeploy-gate', 'akita-coverage-watch', 'akita-bug-protocol', 'akita-predeploy-checklist', 'akita-doctor-quick')
  foreach ($h in $hooks) {
    if (Test-Path "$AkitaHome\hooks\$h.sh") {
      Write-OK "Hook: $h"
    } else {
      Write-Err "Hook MISSING: $h"; $issues++
    }
  }

  if (Test-Path "$ClaudeHome\skills\akita-method\SKILL.md") {
    Write-OK "Skill: akita-method"
  } else {
    Write-Err "Skill MISSING"; $issues++
  }

  Write-Host ""
  if ($issues -eq 0) {
    Write-Host "✓ All checks passed" -ForegroundColor Green
  } else {
    Write-Host "✗ $issues issue(s) found" -ForegroundColor Red
    Write-Host "Run: .\install.ps1 -Mode update"
    exit 1
  }
}

# ═══════════════════════════════════════════════════════
# Main
# ═══════════════════════════════════════════════════════

function Invoke-Main {
  Write-Section "Akita Method v$VERSION — Installer"

  switch ($Mode) {
    'check' { Invoke-Check; return }
    'uninstall' { Invoke-Uninstall; return }
  }

  $framework = Get-Framework
  $existing = Get-ExistingVersion

  Write-Log "Mode: $Mode"
  Write-Log "Framework detected: $framework"
  Write-Log "Existing installation: $existing"
  Write-Log "Source: $PackageDir"
  Write-Log "Target: $ClaudeHome"

  if ($existing -ne 'none' -and $Mode -eq 'install') {
    Write-Warn "Akita Method already installed (v$existing)."
    if (Confirm-Action "Continue with reinstall (will backup current)?") {
      $Mode = 'update'
    } else {
      Write-Log "Aborted"
      return
    }
  }

  if ($Mode -ne 'update' -or -not $Force) {
    if (-not (Confirm-Action "Proceed with installation?")) {
      Write-Log "Aborted by user"
      return
    }
  }

  if (Test-Path $ClaudeHome) {
    Invoke-Backup
  }

  Install-Global
  Merge-Settings
  Update-ClaudeMd
  Show-Report $framework
}

Invoke-Main
