# TheLaundryDirectory

> **TheLaundryDirectory.com** — A programmatic SEO (pSEO) laundromat directory built for B2B monetization and hyper-local search dominance.

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Stack: PowerShell](https://img.shields.io/badge/Stack-PowerShell-5391FE.svg)](https://docs.microsoft.com/en-us/powershell/)
[![Data: OpenStreetMap](https://img.shields.io/badge/Data-OpenStreetMap-7EBA00.svg)](https://www.openstreetmap.org/)

---

## Project Overview

This repository powers the data pipeline and architectural infrastructure for **TheLaundryDirectory.com** — a hyper-local business directory targeting the laundromat niche. Built following the **Greg Isenberg B2B Directory Playbook**, the project monetizes by selling high-ticket sponsorships to commercial equipment distributors, technicians, and financing brokers — NOT via AdSense.

The architecture is designed to scale to **thousands of city/state pages** via programmatic SEO, using automation to pull, normalize, and serve structured laundromat data without manual entry.

---

## Directory Structure

```
thelaundrydirectory/
│
├── scripts/                        # PowerShell data pipelines & tools
│   ├── Class-Laundromat.ps1        # Core data class / schema definition
│   ├── Invoke-OSMDataPipeline.ps1  # OSM Overpass API ingestion (free tier)
│   ├── Initialize-GitHubProject.ps1# One-shot repo scaffolding & GitHub push
│   └── Invoke-DomainRater.ps1      # AI domain evaluation prompt generator
│
├── data/                           # Raw API outputs (Git-ignored)
│   └── *.json                      # Timestamped laundromat records per city
│
├── src/                            # Frontend pSEO templates (future phase)
│   └── ...
│
├── docs/                           # Architecture notes & research
│   └── ...
│
├── .agent/                         # Antigravity IDE / Gemini CLI context
│   ├── system.md                   # AI system prompt & enforced standards
│   └── workflows/
│       └── setup-pipeline.md       # Step-by-step autonomous build workflow
│
├── GEMINI.md                       # Global AI context (Gemini CLI / Copilot)
├── .gitignore
└── README.md
```

---

## Quick Start

### Prerequisites
- PowerShell 5.0+ (`$PSVersionTable.PSVersion`)
- Git (`scoop install git` or `winget install Git.Git`)
- GitHub CLI (`scoop install gh` or `winget install GitHub.cli`) + `gh auth login`

### 1. Clone the Repository
```powershell
git clone https://github.com/baaamn/thelaundrydirectory.git
Set-Location "$HOME\Projects\thelaundrydirectory"
```

### 2. Dot-Source the Laundromat Class
```powershell
. .\scripts\Class-Laundromat.ps1
```

### 3. Run Your First Data Pull
```powershell
.\scripts\Invoke-OSMDataPipeline.ps1 -City "Seattle" -State "Washington" -Verbose
```

### 4. Inspect the Output
```powershell
$Latest = Get-ChildItem .\data\ -Filter "*.json" | Sort-Object LastWriteTime -Descending | Select-Object -First 1
Get-Content $Latest.FullName | ConvertFrom-Json | Format-Table BusinessName, City, Phone, Amenities
```

### 5. Create Global Symlinks (Elevated PowerShell)
```powershell
New-Item -ItemType SymbolicLink -Path "$HOME\BIN\Invoke-OSMDataPipeline.ps1" `
         -Target "$HOME\Projects\thelaundrydirectory\scripts\Invoke-OSMDataPipeline.ps1"
```

---

## Monetization Architecture

| Revenue Stream | Mechanism | Target Customer |
|---|---|---|
| **B2B Sponsored Listings** | $500/mo banner pinned to city/state pages | Speed Queen/Dexter distributors, repair technicians |
| **Claimed Listings** | Monthly subscription to manage listing page | Laundromat owners |
| **Pay-Per-Call** | Tracking phone number on unclaimed listings | Laundromat operators |
| **Affiliate Marketing** | Owner-side links to courses, templates, cameras | Aspiring/current owners |

---

## Data Pipeline (Tiered by Cost)

| Tier | Source | Cost | Data Points |
|---|---|---|---|
| 1 | OpenStreetMap Overpass API | **Free** | Name, Address, Lat/Long, basic amenities |
| 1 | Google Places API | **$200 free/mo** | Ratings, review counts, live hours |
| 2 | Crawl4AI (local Python) | **Free** | Bypass Cloudflare-protected directories (Yelp, YP) |
| 3 | Outscraper / Apify | **~$0.002/record** | State-scale Google Maps bulk extraction |
| 4 | Secretary of State registries | **Free** | Owner names & mailing addresses for B2B outreach |

---

## AI Agent Integration

### Using Antigravity IDE
1. Open this project folder in Antigravity IDE
2. The agent auto-reads `.agent/system.md` for your scripting standards
3. Run the setup workflow: *"Execute the `setup-pipeline` workflow from the `.agent` folder"*

### Using Gemini CLI
```bash
cd ~/Projects/thelaundrydirectory
gemini
# Then paste: "Read the workflow in .agent/workflows/setup-pipeline.md and execute all steps. Follow GEMINI.md standards strictly."
```

### Using GitHub Copilot (Codespaces)
1. Launch a Codespace from this repository on GitHub
2. Open Copilot Chat and use `@workspace`
3. Prompt: `@workspace Read GEMINI.md for my PowerShell standards. Execute the setup-pipeline workflow.`

---

## Scripting Standards

All PowerShell scripts in this project follow strict engineering standards:

- **Header:** `# Filename: <name>.ps1` + `# Version: v1.x`  
- **Documentation:** Full Comment-Based Help (`.SYNOPSIS`, `.DESCRIPTION`, `.PARAMETER`, `.EXAMPLE`, `.NOTES`)
- **Examples:** Minimum 2 — one interactive, one automation-scope
- **Logic Blocks:** Every non-trivial block is commented with architectural WHY
- **Paths:** Always `$HOME`, `$env:USERPROFILE`, `Join-Path` — no hard-coded paths
- **Error Handling:** All API calls use `try/catch` with exponential backoff

---

## Domain Strategy

| Domain | Rating | Rationale |
|---|---|---|
| **TheLaundryDirectory.com** | S-Tier (10/10) | **OWNED.** Ultimate B2B authority. Cold emails from this domain get opened. |
| **suds.directory** | A-Tier (9/10) | **OWNED.** Strong niche alternative for hyper-local directory routing. |
| spincycle.city | A-Tier (9.5/10) | "city" in TLD is a natural keyword signal for local pSEO |
| baamn.com | A-Tier (8/10) | **OWNED.** Strong brand asset for parent company/umbrella operations. |


---

## License

MIT — See [LICENSE](LICENSE) for details.

---

*Built with PowerShell, OpenStreetMap, and the Greg Isenberg B2B Directory Playbook.*
