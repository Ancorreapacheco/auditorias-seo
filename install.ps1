param(
    [string]$RepoUrl = "https://github.com/AgriciDaniel/claude-seo.git",
    [string]$TempDir = "$env:TEMP\claude-seo-install"
)

$ErrorActionPreference = "Stop"
$ProjectRoot = $PSScriptRoot
if (-not $ProjectRoot) { $ProjectRoot = Get-Location }

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  SEO Auditor - Opencode Skill Install" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Step 1: Clone claude-seo repo
Write-Host "[1/6] Cloning claude-seo..." -ForegroundColor Yellow
if (Test-Path $TempDir) { Remove-Item -Recurse -Force $TempDir }
git clone --depth 1 $RepoUrl $TempDir
if (-not $?) { throw "Failed to clone claude-seo" }

# Step 2: Copy skills to .opencode/skills/
Write-Host "[2/6] Installing SEO skills..." -ForegroundColor Yellow
$opencodeDir = Join-Path $ProjectRoot ".opencode"
if (-not (Test-Path $opencodeDir)) {
    New-Item -ItemType Directory -Force -Path $opencodeDir | Out-Null
}
$skillsTarget = Join-Path $ProjectRoot ".opencode\skills"
if (Test-Path $skillsTarget) {
    Remove-Item -Recurse -Force $skillsTarget -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 200
}
New-Item -ItemType Directory -Force -Path $skillsTarget | Out-Null
Copy-Item -Recurse -Force (Join-Path $TempDir "skills\*") $skillsTarget
Write-Host "  -> $(@(Get-ChildItem $skillsTarget -Depth 0).Count) skills installed"

# Step 3: Convert & copy agents
Write-Host "[3/6] Converting SEO agents..." -ForegroundColor Yellow
$agentsTarget = Join-Path $ProjectRoot ".opencode\agents"
if (Test-Path $agentsTarget) {
    Remove-Item -Recurse -Force $agentsTarget -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 200
}
New-Item -ItemType Directory -Force -Path $agentsTarget | Out-Null

Get-ChildItem (Join-Path $TempDir "agents\*.md") | ForEach-Object {
    $content = Get-Content -Raw $_.FullName
    if ($content -match '(?s)^---\n(.*?)\n---\n(.*)$') {
        $frontmatter = $matches[1]
        $body = $matches[2]
        $lines = $frontmatter -split '\n'

        $description = ""
        $modelLine = ""
        $maxTurns = 15
        $tools = @()

        foreach ($line in $lines) {
            $t = $line.Trim()
            if ($t -match '^description:\s*(.+)$') {
                $description = $matches[1].Trim() -replace '^["'']|["'']$', ''
            } elseif ($t -match '^model:\s*(.+)$') {
                $modelLine = $matches[1].Trim()
            } elseif ($t -match '^maxTurns:\s*(\d+)') {
                $maxTurns = [int]$matches[1]
            } elseif ($t -match '^tools:\s*(.+)$') {
                $s = $matches[1].Trim() -replace '\s*#.*$', ''
                $tools = $s -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ }
            }
        }

        switch ($modelLine.ToLower()) {
            'sonnet' { $model = 'anthropic/claude-sonnet-4-20250514' }
            'haiku'  { $model = 'anthropic/claude-haiku-4-20250514' }
            'opus'   { $model = 'anthropic/claude-opus-4-20250514' }
            default  { $model = 'anthropic/claude-sonnet-4-20250514' }
        }

        $permissions = @{}
        foreach ($tool in $tools) {
            switch ($tool.ToLower()) {
                'read'      { $permissions['read'] = 'allow' }
                'bash'      { $permissions['bash'] = 'allow' }
                'write'     { $permissions['edit'] = 'allow' }
                'glob'      { $permissions['glob'] = 'allow' }
                'grep'      { $permissions['grep'] = 'allow' }
                'webfetch'  { $permissions['webfetch'] = 'allow' }
                'websearch' { $permissions['websearch'] = 'allow' }
            }
        }
        if (-not $permissions.ContainsKey('read')) { $permissions['read'] = 'allow' }

        $newFm = @()
        $newFm += "description: $description"
        $newFm += "mode: subagent"
        $newFm += "model: $model"
        $newFm += "temperature: 0.1"
        $newFm += "steps: $maxTurns"
        $newFm += "permission:"
        $permissions.Keys | Sort-Object | ForEach-Object { $newFm += "  ${_}: $($permissions[$_])" }

        $newContent = "---`n" + ($newFm -join "`n") + "`n---`n$body"
        $newContent | Out-File -FilePath (Join-Path $agentsTarget $_.Name) -Encoding utf8
    }
}
Write-Host "  -> $(@(Get-ChildItem $agentsTarget -Filter *.md).Count) agents installed"

# Step 4: Copy Python scripts
Write-Host "[4/6] Copying Python scripts..." -ForegroundColor Yellow
$scriptsTarget = Join-Path $ProjectRoot "scripts"
if (Test-Path $scriptsTarget) {
    Remove-Item -Recurse -Force $scriptsTarget -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 200
}
Copy-Item -Recurse -Force (Join-Path $TempDir "scripts") $scriptsTarget
Write-Host "  -> $(@(Get-ChildItem $scriptsTarget -Filter *.py).Count) scripts copied"

# Step 5: Install Python dependencies
Write-Host "[5/6] Installing Python dependencies..." -ForegroundColor Yellow
$venvPath = Join-Path $ProjectRoot ".venv"
if (-not (Test-Path $venvPath)) {
    python -m venv $venvPath
    if (-not $?) { Write-Host "  ! Python venv creation failed. Install dependencies manually." -ForegroundColor Red }
}
$pip = Join-Path $venvPath "Scripts\pip"
if (Test-Path $pip) {
    & $pip install -r (Join-Path $ProjectRoot "requirements.txt")
    if ($?) { Write-Host "  -> Python deps installed" } else { Write-Host "  ! pip install had warnings" -ForegroundColor Yellow }
} else {
    pip install -r (Join-Path $ProjectRoot "requirements.txt")
}

# Step 6: Install Playwright (optional)
Write-Host "[6/6] Installing Playwright (optional)" -ForegroundColor Yellow
$python = Join-Path $venvPath "Scripts\python"
if (Test-Path $python) {
    & $python -m playwright install chromium 2>$null
    if ($?) { Write-Host "  -> Playwright Chromium installed" }
    else { Write-Host "  ! Playwright install skipped (not critical)" -ForegroundColor Yellow }
} else {
    python -m playwright install chromium 2>$null
}

# Cleanup
Remove-Item -Recurse -Force $TempDir -ErrorAction SilentlyContinue

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  Installation Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor White
Write-Host "  opencode" -ForegroundColor Cyan
Write-Host "  Then ask something like:" -ForegroundColor White
Write-Host "  'Audit https://example.com for SEO issues'" -ForegroundColor Gray
Write-Host ""
