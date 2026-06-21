param(
  [string[]]$Editors = @("cursor", "trae"),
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
      Write-Host "skip: $target exists and is not a symlink/junction"
      Write-Host "      rename or remove it manually, then run this script again"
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
