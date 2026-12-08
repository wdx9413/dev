param(
  [string]$Root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
)

$ErrorActionPreference = "Stop"
$failures = New-Object System.Collections.Generic.List[string]

function Add-Failure([string]$Message) {
  $failures.Add($Message) | Out-Null
}

$skillsDir = Join-Path $Root "skills"
$referencesDir = Join-Path $Root "references"
if (-not (Test-Path -LiteralPath $skillsDir)) {
  throw "skills directory not found: $skillsDir"
}

# Paths the package ships itself. A skill that names one of these must find it.
$packagedPrefixes = @("references/", "scripts/", "hooks/", "docs/design/")

function Test-PackagedReference([string]$Reference) {
  foreach ($prefix in $packagedPrefixes) {
    if ($Reference.StartsWith($prefix)) { return $true }
  }
  return $false
}

function Test-References([string]$Relative, [string]$Content) {
  $matches = [regex]::Matches($Content, '(?<![\w./-])((?:references|scripts|hooks|docs)/[A-Za-z0-9_./-]+\.(?:md|mjs|json|yaml|yml))')
  foreach ($match in $matches) {
    $reference = $match.Groups[1].Value
    if (-not (Test-PackagedReference $reference)) { continue }
    $target = Join-Path $Root $reference
    if (-not (Test-Path -LiteralPath $target)) {
      Add-Failure "$Relative references a packaged file that does not exist: $reference"
    }
  }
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

  $skillName = Split-Path -Leaf (Split-Path -Parent $file.FullName)
  if ($content -notmatch "(?m)^name:\s*$([regex]::Escape($skillName))\s*$") {
    Add-Failure "$relative frontmatter name must match its directory: $skillName"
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

  Test-References $relative $content
}

$referenceFiles = Get-ChildItem -LiteralPath $referencesDir -Filter "*.md" -ErrorAction SilentlyContinue
foreach ($file in $referenceFiles) {
  $content = Get-Content -LiteralPath $file.FullName -Encoding utf8 -Raw
  $relative = Resolve-Path -LiteralPath $file.FullName -Relative
  Test-References $relative $content
  foreach ($match in [regex]::Matches($content, '\.\./(docs/[A-Za-z0-9_./-]+\.md)')) {
    $path = $match.Groups[1].Value
    if (-not (Test-Path -LiteralPath (Join-Path $Root $path))) {
      Add-Failure "$relative references a packaged file that does not exist: $path"
    }
  }
}

if (Test-Path -LiteralPath (Join-Path $skillsDir "work_init")) {
  Add-Failure "work_init directory should not exist"
}

$agentsDir = Join-Path $Root "agents"
if (Test-Path -LiteralPath $agentsDir) {
  # -Include with -LiteralPath matches every file under a directory, so the
  # deprecated names are compared one by one instead.
  foreach ($agentFile in Get-ChildItem -LiteralPath $agentsDir -Recurse -File) {
    if ($agentFile.Name -notin @("AGENT.yaml", "AGENT.yml")) { continue }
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

$staleNames = @(
  "workd_prd", "work-dev_code",
  "work_brd", "work_prd", "work_doc", "work_dev_plan", "work_dev_code",
  "work_test_plan", "work_test_code", "work_cr", "work_acceptance", "work_overview"
)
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

Write-Host "Skill checks passed. Checked $($skillFiles.Count) skills, $($templateFiles.Count) templates and $($referenceFiles.Count) references." -ForegroundColor Green
