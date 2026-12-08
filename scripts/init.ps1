param(
  [string[]]$Editors = @("cursor", "trae", "codex"),
  [string]$HomeDir = $HOME
)

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$Root = Split-Path -Parent $ScriptDir
$SkillsDir = Join-Path $Root "skills"

if (-not (Test-Path -LiteralPath $SkillsDir -PathType Container)) {
  throw "skills directory not found: $SkillsDir"
}

function Test-IsReparsePoint {
  param([string]$Path)

  $item = Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
  return $null -ne $item -and (($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0)
}

function Link-SkillInto {
  param(
    [string]$TargetDir
  )

  # The target already holds skills of its own (Codex keeps a system folder and
  # whatever the user installed). Replacing that directory would delete them, so
  # each skill is linked in separately instead.
  Get-ChildItem -LiteralPath $SkillsDir -Directory | ForEach-Object {
    $target = Join-Path $TargetDir $_.Name
    if (Test-Path -LiteralPath $target) {
      Write-Host "skip: $target exists (kept)"
      return
    }
    try {
      New-Item -ItemType Junction -Path $target -Target $_.FullName | Out-Null
      Write-Host "junction: $target -> $($_.FullName)"
    } catch {
      New-Item -ItemType SymbolicLink -Path $target -Target $_.FullName | Out-Null
      Write-Host "linked: $target -> $($_.FullName)"
    }
  }
}

function Link-Skills {
  param(
    [string]$EditorName
  )

  $targetDir = Join-Path $HomeDir ".$EditorName"
  $target = Join-Path $targetDir "skills"

  if (-not (Test-Path -LiteralPath $targetDir -PathType Container)) {
    New-Item -ItemType Directory -Path $targetDir | Out-Null
  }

  if (Test-Path -LiteralPath $target) {
    if (Test-IsReparsePoint -Path $target) {
      Remove-Item -LiteralPath $target -Force
    } else {
      Link-SkillInto -TargetDir $target
      return
    }
  }

  try {
    New-Item -ItemType SymbolicLink -Path $target -Target $SkillsDir | Out-Null
    Write-Host "linked: $target -> $SkillsDir"
  } catch {
    New-Item -ItemType Junction -Path $target -Target $SkillsDir | Out-Null
    Write-Host "junction: $target -> $SkillsDir"
  }
}

foreach ($editor in $Editors) {
  Link-Skills -EditorName $editor
}

Write-Host "done"
