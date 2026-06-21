param(
  [string]$Root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
)

$ErrorActionPreference = "Stop"
$failures = New-Object System.Collections.Generic.List[string]

function Add-Failure([string]$Message) {
  $failures.Add($Message) | Out-Null
}

$skillsDir = Join-Path $Root "skills"
if (-not (Test-Path -LiteralPath $skillsDir)) {
  throw "skills directory not found: $skillsDir"
}

$skillFiles = Get-ChildItem -LiteralPath $skillsDir -Recurse -Filter "SKILL.md"
foreach ($file in $skillFiles) {
  $content = Get-Content -LiteralPath $file.FullName -Encoding utf8 -Raw
  $relative = Resolve-Path -LiteralPath $file.FullName -Relative

  if (-not $content.StartsWith("---`r`n") -and -not $content.StartsWith("---`n")) {
    Add-Failure "$relative missing YAML frontmatter"
  }
  if ($content -notmatch "(?m)^name:\s*\S+") {
    Add-Failure "$relative missing name"
  }
  if ($content -notmatch "(?m)^description:\s*\S+") {
    Add-Failure "$relative missing description"
  }

  $skillDir = Split-Path -Parent $file.FullName
  $templateRefs = [regex]::Matches($content, 'ref://skill/templates/([^`\s]+)')
  foreach ($match in $templateRefs) {
    $templateName = $match.Groups[1].Value.TrimEnd('.', ',', ';', ':', ')', ']')
    if ($templateName.Contains("*")) {
      continue
    }
    $templatePath = Join-Path (Join-Path $skillDir "templates") $templateName
    if (-not (Test-Path -LiteralPath $templatePath)) {
      Add-Failure "$relative references missing template: $templateName"
    }
  }

  $isDocSkill = $relative -match "work_(brd|prd|doc|dev_plan|test_plan|cr|overview|acceptance)\\SKILL\.md$"
  if ($isDocSkill -and $templateRefs.Count -eq 0) {
    Add-Failure "$relative produces documents but has no ref://skill/templates reference"
  }
}

if (Test-Path -LiteralPath (Join-Path $skillsDir "work_init")) {
  Add-Failure "work_init directory should not exist"
}

$agentsDir = Join-Path $Root "agents"
if (Test-Path -LiteralPath $agentsDir) {
  foreach ($agentFile in Get-ChildItem -LiteralPath $agentsDir -Recurse -File -Include "AGENT.yaml", "AGENT.yml") {
    $relative = Resolve-Path -LiteralPath $agentFile.FullName -Relative
    Add-Failure "$relative is deprecated; use AGENTS.md or platform-specific thin adapters"
  }
}

$templateFiles = Get-ChildItem -LiteralPath $skillsDir -Recurse -Filter "*.md" |
  Where-Object { (Split-Path -Leaf (Split-Path -Parent $_.FullName)) -eq "templates" }
foreach ($template in $templateFiles) {
  $content = Get-Content -LiteralPath $template.FullName -Encoding utf8 -Raw
  $relative = Resolve-Path -LiteralPath $template.FullName -Relative
  if (-not $content.StartsWith("---`r`n") -and -not $content.StartsWith("---`n")) {
    Add-Failure "$relative missing template frontmatter"
    continue
  }

  foreach ($field in @("doc_type", "template_version", "id", "status", "owner", "source_docs", "depends_on", "updated_at")) {
    if ($content -notmatch "(?m)^$($field):") {
      Add-Failure "$relative missing template frontmatter field: $field"
    }
  }
}

$dangerPatterns = @(
  "default override",
  "force overwrite",
  "direct overwrite",
  "delete conflict file",
  "delete original file",
  "without confirmation",
  "no confirmation",
  "override strategy",
  "Remove-Item -Recurse"
)

foreach ($file in Get-ChildItem -LiteralPath $skillsDir -Recurse -File -Include "*.md") {
  $content = Get-Content -LiteralPath $file.FullName -Encoding utf8 -Raw
  $relative = Resolve-Path -LiteralPath $file.FullName -Relative
  foreach ($pattern in $dangerPatterns) {
    if ($content.Contains($pattern)) {
      Add-Failure "$relative contains unsafe phrase: $pattern"
    }
  }
}

$staleNames = @("workd_prd", "work-dev_code")
$scanFiles = @()
$scanFiles += Get-ChildItem -LiteralPath $Root -File -Filter "*.md"
$scanFiles += Get-ChildItem -LiteralPath $skillsDir -Recurse -File -Filter "*.md"
foreach ($file in $scanFiles) {
  $content = Get-Content -LiteralPath $file.FullName -Encoding utf8 -Raw
  $relative = Resolve-Path -LiteralPath $file.FullName -Relative
  foreach ($stale in $staleNames) {
    if ($content.Contains($stale)) {
      Add-Failure "$relative contains stale skill reference: $stale"
    }
  }
}

if ($failures.Count -gt 0) {
  Write-Host "Skill checks failed:" -ForegroundColor Red
  foreach ($failure in $failures) {
    Write-Host " - $failure" -ForegroundColor Red
  }
  exit 1
}

Write-Host "Skill checks passed. Checked $($skillFiles.Count) skills and $($templateFiles.Count) templates." -ForegroundColor Green
