# Global Context: TheLaundryDirectory — Programmatic SEO Directory

## Project Overview
**TheLaundryDirectory.com** is a programmatic SEO (pSEO) laundromat directory designed to:
1. Capture hyper-local consumer search traffic ("24-hour laundromat near [City]")
2. Monetize via B2B sponsorships from commercial distributors (Speed Queen, Dexter), repair technicians, and financing brokers
3. Scale to thousands of city/state pages via data automation — NOT manual entry

## Project Architecture
The architecture strictly separates three operational domains:

| Folder    | Purpose                                                                 |
|-----------|-------------------------------------------------------------------------|
| `/scripts`| All PowerShell ingestion, data cleaning, and deployment tools           |
| `/data`   | Raw, normalized JSON outputs from external APIs (Git-ignored)           |
| `/src`    | Frontend web assets (HTML templates, CSS, pSEO page generators)         |
| `/docs`   | Architecture notes, research, and reference materials                   |

## Data Sources (Tiered by Cost)
- **Tier 1 (Free):** OpenStreetMap Overpass API — baseline Lat/Long, Name, Address
- **Tier 1 (Free Tier):** Google Places API — ratings, hours, reviews ($200/mo free credit)
- **Tier 2 (Free/Local):** Crawl4AI (Python) — bypass JS-heavy directories like Yelp
- **Tier 3 (Penny-tier):** Outscraper (~$0.002/record), Apify ($5/mo free tier)
- **Tier 4 (Free):** Secretary of State business registries — owner names for B2B outreach

## Reference Strategy
**The Greg Isenberg 54-minute Build:**
- [I built a Cash Flowing Online Directory in 54 minutes](https://www.youtube.com/watch?v=6rAHkSyzfNA)
- **Key Takeaway:** Data is the moat. Focus on fragmented local niches with high search volume and low difficulty (KD < 20).

## Monetization Strategy (Greg Isenberg B2B Playbook)
1. **B2B Sponsorships:** Sell $500/mo banner placements to equipment distributors & service technicians — do NOT rely on AdSense
2. **Claimed Listings (Yelp model):** Free basic listings, owners pay to claim and upgrade
3. **Lead Generation:** Tracking phone numbers for pay-per-call billing
4. **Affiliate Marketing:** Owner-side affiliate links (courses, legal templates, security cameras)

## Scripting Standards (Strict Enforcement)
Whenever generating, editing, or refactoring ANY PowerShell script in this project, you MUST adhere to these standards:

1. **Header:** Line 1 = `# Filename: <name>.ps1` | Line 2 = `# Version: v1.x`
2. **Documentation:** Full Comment-Based Help (CBH) block: `.SYNOPSIS`, `.DESCRIPTION`, `.PARAMETER`, `.EXAMPLE`, `.NOTES`
3. **Examples:** Minimum 2 examples in CBH — one interactive, one automation/script-scope
4. **Logic Blocks:** Heavily comment all logic blocks explaining the architectural WHY
5. **Paths:** ALWAYS use `$HOME`, `$env:USERPROFILE`, `Join-Path`. NEVER hard-code `C:\Users\User`
6. **Environment:** Assume Scoop/Winget for packages, Directory Opus, `$HOME\BIN` for global symlinks
7. **Error Handling:** Use try/catch with retry logic (exponential backoff) on all external API calls

## Domain Decision
The chosen domain is **TheLaundryDirectory.com** — rated S-Tier (10/10) for B2B authority.
Cold-email from `yourname@thelaundrydirectory.com` will be opened by commercial distributors.
