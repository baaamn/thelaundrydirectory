# Filename: Initialize-GitHubProject.ps1
# Version: v1.0

<#
.SYNOPSIS
    Scaffolds the local project directory and provisions a remote GitHub repository for TheLaundryDirectory.

.DESCRIPTION
    This script automates the complete environment setup for the TheLaundryDirectory pSEO project.
    It creates the standard architectural folder structure (scripts, data, src, docs),
    generates .gitignore and README, initializes a local Git repository, and uses the
    GitHub CLI (gh) to create and push to a remote GitHub repository under your namespace.

.PARAMETER ProjectName
    The name of the project folder and GitHub repository to create. Defaults to "thelaundrydirectory".

.PARAMETER IsPrivate
    Switch parameter. If present, creates the GitHub repository as private. Defaults to public.

.EXAMPLE
    # Example 1: Interactive — Create the default public repository
    .\Initialize-GitHubProject.ps1 -ProjectName "thelaundrydirectory"

.EXAMPLE
    # Example 2: Automation Scope — Create a private repo with verbose logging
    .\Initialize-GitHubProject.ps1 -ProjectName "thelaundrydirectory" -IsPrivate -Verbose

.NOTES
    Prerequisites:
    - Git installed (scoop install git OR winget install Git.Git)
    - GitHub CLI installed (scoop install gh OR winget install GitHub.cli)
    - GitHub CLI authenticated (run: gh auth login)
    
    Global Access: 
    New-Item -ItemType SymbolicLink -Path "$HOME\BIN\Initialize-GitHubProject.ps1" -Target "$HOME\Projects\thelaundrydirectory\scripts\Initialize-GitHubProject.ps1"
#>

[CmdletBinding()]
param (
    [Parameter(Mandatory=$false)]
    [string]$ProjectName = "thelaundrydirectory",

    [switch]$IsPrivate
)

# Logic Block: Dynamic path construction prevents portability issues across Windows profiles.
# We never hard-code paths like "C:\Users\BAAAMN" — the $HOME variable resolves correctly
# regardless of username or drive configuration.
$ProjectPath = Join-Path -Path $HOME -ChildPath "Projects\$ProjectName"

# Logic Block: Early abort if directory already exists.
# Proceeding into an existing directory risks overwriting uncommitted work or breaking
# an already-initialized Git repository. We fail fast and loudly rather than silently corrupt.
if (Test-Path -Path $ProjectPath) {
    Write-Warning "Directory '$ProjectPath' already exists. Aborting to prevent data loss."
    Write-Host "To re-initialize, manually remove the directory first." -ForegroundColor Yellow
    return
}

# Logic Block: Scaffold the architectural folder structure.
# Strict separation of concerns is mandatory for scaling a pSEO pipeline:
# - /scripts: The logic layer (PowerShell ingestion, data cleaning, deployment)
# - /data:    The raw outputs (Git-ignored API payloads — NEVER committed)
# - /src:     The frontend layer (HTML templates, SEO page generators)
# - /docs:    Architecture notes and reference materials
Write-Host "Creating directory structure at: $ProjectPath" -ForegroundColor Cyan
$Folders = @("scripts", "data", "src", "docs", ".agent\workflows")
foreach ($Folder in $Folders) {
    $FolderPath = Join-Path -Path $ProjectPath -ChildPath $Folder
    New-Item -ItemType Directory -Path $FolderPath -Force | Out-Null
    Write-Verbose "Created: $FolderPath"
}

# Logic Block: Generate the .gitignore first to ensure the initial commit never includes
# API data payloads or credentials. The /data directory is explicitly excluded here
# because even adding an empty .gitkeep and then later committing enriched JSON
# files by accident would bloat the repository history permanently.
$GitIgnoreContent = @"
# Data & Raw API Outputs (NEVER commit)
/data/*.json
/data/*.csv
*.log

# Secrets & Environment Variables
.env
.env.local
secret*.ps1

# Node / npm (for future frontend tooling)
node_modules/
.npm/

# Editor & OS Artifacts
.vscode/
.obsidian/
Thumbs.db
desktop.ini

# Agent context (local only)
.agent/
"@
$GitIgnoreContent | Set-Content -Path (Join-Path -Path $ProjectPath -ChildPath ".gitignore") -Encoding UTF8
Write-Verbose "Generated .gitignore"

# Logic Block: Create placeholder README with architectural summary.
$ReadmeContent = @"
# $ProjectName

Programmatic SEO laundromat directory. Powered by OpenStreetMap, Google Places API, and PowerShell automation.

## Architecture
- `/scripts` — Data ingestion, cleaning, and deployment PowerShell tools
- `/data`    — Raw JSON API outputs (Git-ignored)
- `/src`     — Frontend pSEO templates
- `/docs`    — Architecture notes & research
"@
$ReadmeContent | Set-Content -Path (Join-Path -Path $ProjectPath -ChildPath "README.md") -Encoding UTF8
Write-Verbose "Generated README.md"

# Logic Block: Initialize local Git and push to GitHub in a single compound operation.
# We use Push-Location/Pop-Location (safer than Set-Location) to ensure the script always
# returns to the caller's working directory, even if an error occurs mid-execution.
Push-Location -Path $ProjectPath
try {
    Write-Host "Initializing local Git repository..." -ForegroundColor Cyan
    git init | Out-Null
    git add .
    git commit -m "chore: initial project scaffolding for pSEO laundromat directory" | Out-Null

    Write-Host "Provisioning remote GitHub repository: baaamn/$ProjectName..." -ForegroundColor Cyan
    $Visibility = if ($IsPrivate) { "--private" } else { "--public" }
    Invoke-Expression "gh repo create baaamn/$ProjectName $Visibility --source=. --remote=origin --push"

    Write-Host ""
    Write-Host "SUCCESS: Repository initialized and pushed." -ForegroundColor Green
    Write-Host "Local:  $ProjectPath" -ForegroundColor Cyan
    Write-Host "Remote: https://github.com/baaamn/$ProjectName" -ForegroundColor Cyan
}
catch {
    Write-Error "Git/GitHub initialization failed: $($_.Exception.Message)"
    Write-Host "Ensure 'git' and 'gh' are installed and 'gh auth login' has been completed." -ForegroundColor Yellow
}
finally {
    Pop-Location
}
