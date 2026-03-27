# TheLaundryDirectory — Product & Engineering Roadmap

> Last Updated: 2026-03-27  
> Domain Target: **TheLaundryDirectory.com**  
> Strategy: Greg Isenberg B2B Directory Playbook + Programmatic SEO

---

## Vision
Build the internet's most data-rich laundromat directory — not by manually entering listings, 
but by automating data acquisition at scale. Monetize the **owners** (B2B), not just the users.

---

## Phase 0: Foundation (NOW — Week 1)
*Goal: Local environment fully operational, first data pull complete.*

### Environment Setup
- [x] Create project directory structure (`/scripts`, `/data`, `/src`, `/docs`)
- [x] Write `.gitignore` (exclude `/data`, `.env`, secrets)
- [x] Write `GEMINI.md` global AI context file
- [x] Write `.agent/system.md` AI system prompt
- [x] Write `.agent/workflows/setup-pipeline.md` agent workflow
- [x] Install prerequisites: Git, GitHub CLI (`gh`)
- [x] Run `gh auth login` to authenticate GitHub CLI
- [x] Initialize GitHub repository: `.\scripts\Initialize-GitHubProject.ps1`
- [x] Register domain: **TheLaundryDirectory.com** (OWNED), **suds.directory** (OWNED)

### First Data Pull
- [ ] Dot-source `Class-Laundromat.ps1` in terminal
- [ ] Run `Invoke-OSMDataPipeline.ps1` for test city (Seattle, Washington)
- [ ] Verify output JSON has: Id, BusinessName, Slug, Latitude, Longitude, Amenities
- [ ] Create global symlinks in `$HOME\BIN` for all pipeline scripts

---

## Phase 1: Data Acquisition (Weeks 2–4)
*Goal: 10,000+ normalized laundromat records across 50+ major US cities.*

### OpenStreetMap Bulk Pull (Free)
- [ ] Write `Invoke-BulkCityPull.ps1` — loop through list of top 100 US cities
- [ ] Run OSM pipeline for all 50 US states (respect rate limits with `Start-Sleep 5`)
- [ ] Deduplicate records by Lat/Long within 100m radius

### Google Places API Enrichment (~Free Tier)
- [ ] Create Google Cloud project, enable Places API, obtain API key
- [ ] Store key in `.env` (Git-ignored): `GOOGLE_PLACES_API_KEY=your-key`
- [ ] Write `Invoke-GooglePlacesEnrich.ps1`:
  - Input: existing OSM JSON records
  - Output: records enriched with `GoogleRating`, `ReviewCount`, `GooglePlaceId`, `LiveHours`
- [ ] Enrich top 20 metro areas first (highest traffic priority)

### Secretary of State Data (B2B Owner Layer — Free)
- [ ] Research bulk CSV download availability for top 5 states (WA, OR, CA, TX, FL)
- [ ] Write `Merge-SoSOwnerData.ps1` to cross-reference addresses and append owner names
- [ ] Output: enriched records with `OwnerName`, `OwnerMailingAddress` for cold outreach

### Data Hygiene
- [ ] Write `Test-DataQuality.ps1` — flag records missing Lat/Long, Name, or Slug
- [ ] Script regex cleanups: phone formatting, website URL normalization, duplicate detection

---

## Phase 2: Frontend & pSEO (Weeks 4–8)
*Goal: 1,000+ live, indexed pages across top US markets.*

### Tech Stack Decision
- [ ] Evaluate: **Astro** (recommended — zero-JS static by default, fast) vs. Next.js
- [ ] Initialize frontend in `/src`: `npx create-astro@latest ./src`

### Page Architecture
- [ ] Design URL routing structure:
  - `/[state]/` — State index page (e.g., `/washington/`)
  - `/[state]/[city]/` — City index page (e.g., `/washington/seattle/`)
  - `/[state]/[city]/[slug]/` — Individual listing page (e.g., `/washington/seattle/suds-duds-seattle-wa/`)
- [ ] Build Astro data adapter to consume `/data/*.json` at build time
- [ ] Write reusable listing card component (Name, Address, Phone, Amenities badges, Rating stars)

### SEO Fundamentals Per Page
- [ ] Dynamic `<title>` tags: "Laundromats in [City], [State] | TheLaundryDirectory"
- [ ] Dynamic meta descriptions using AI-generated city-specific summaries
- [ ] Structured data (JSON-LD `LocalBusiness` schema) on every listing page
- [ ] Sitemap XML auto-generation from JSON data
- [ ] `robots.txt` configured to allow full crawl

### Performance (Critical for pSEO Rankings)
- [ ] Target: Lighthouse score 95+ on all generated pages
- [ ] Static HTML generation (no client-side DB queries)
- [ ] Images lazy-loaded, WebP format only
- [ ] Deploy to Cloudflare Pages (free tier, global CDN, edge rendering)

---

## Phase 3: Monetization Infrastructure (Weeks 6–10)
*Goal: First $500/month B2B sponsorship signed.*

### Claimed Listings (Owner Dashboard)
- [ ] Design and build "Claim Your Listing" landing page
- [ ] Implement email verification flow for ownership validation
- [ ] Build owner dashboard (update hours, photos, description, respond to reviews)
- [ ] Integrate Stripe for subscription billing: Free → Premium ($19/mo) → Featured ($49/mo)

### B2B Sponsorship System
- [ ] Create `/advertise` landing page targeting equipment distributors
- [ ] Build admin panel for managing banner placements per state/city
- [ ] Define ad inventory: State-level banner, City-level banner, Category-level sponsor
- [ ] Cold outreach CRM setup (Airtable or Notion): track Speed Queen/Dexter distributors by region

### Lead Generation (Pay-Per-Call)
- [ ] Evaluate: CallRail vs. Twilio for tracking numbers
- [ ] Implement call tracking on top 10 high-traffic city pages
- [ ] Build call event logging to `/data/call-logs/`

---

## Phase 4: Content & Authority (Ongoing — Months 3+)
*Goal: Domain authority > 20, first page rankings for 50+ city-level searches.*

### Programmatic Content Layer
- [ ] Write AI-generated city descriptions for top 100 markets (unique paragraphs, not duplicate)
- [ ] Generate "Best Laundromats in [City]" curated list pages using rating data
- [ ] Build ZIP code sub-pages for major metro areas (e.g., `/washington/seattle/98101/`)

### Backlink Strategy
- [ ] Submit directory to DMOZ alternatives, Best of the Web, data.gov portals
- [ ] Write guest posts for laundromat industry publications and owner Facebook groups
- [ ] Reach out to local city guides and neighborhood blogs for directory mentions

### Review System
- [ ] Design and implement user review schema in database
- [ ] Build review submission form with spam verification
- [ ] Add review aggregation to listing pages and JSON-LD structured data

---

## Phase 5: Scale & Automation (Months 4–6)
*Goal: 50,000+ listings, all 50 states covered, fully automated monthly refresh.*

### Automated Data Refresh
- [ ] Set up Windows Task Scheduler job to run `Invoke-BulkCityPull.ps1` monthly
- [ ] Deploy refresh pipeline as GitHub Actions workflow (runs in cloud, no local machine needed)
- [ ] Implement data diff logic: only enrich NEW or CHANGED records with Google Places API calls

### International Expansion
- [ ] Research OSM coverage quality for Canada, UK, Australia
- [ ] Add country parameter to `Invoke-OSMDataPipeline.ps1`
- [ ] International URL structure: `/ca/ontario/toronto/`

### Revenue Milestones
- [ ] $500/mo — First B2B sponsorship signed
- [ ] $2,000/mo — 3–4 regional sponsors + claimed listing subscriptions
- [ ] $5,000/mo — Multiple state-level sponsors + pay-per-call revenue
- [ ] $10,000/mo — Multi-state sponsorship packages, affiliate revenue stream active

---

## Tech Stack Summary

| Layer               | Technology                                    | Rationale                                              |
| ------------------- | --------------------------------------------- | ------------------------------------------------------ |
| Data Pipeline       | PowerShell 5+                                 | Native Windows, robust scripting, great for automation |
| Primary Data Source | OpenStreetMap Overpass API                    | Free, structured JSON, no key required                 |
| Enrichment          | Google Places API                             | $200 free/mo, ratings + hours + reviews                |
| Local Scraping      | Crawl4AI (Python)                             | Bypass Cloudflare on Yelp/YP locally                   |
| Bulk Acquisition    | Outscraper / Apify                            | Penny-tier state-scale Google Maps data                |
| Frontend            | Astro (or Next.js)                            | Static generation, fast, excellent SEO                 |
| Hosting             | Cloudflare Pages                              | Free tier, global CDN, zero cold-start                 |
| Domain              | TheLaundryDirectory.com                       | S-Tier B2B authority                                   |
| Payments            | Stripe                                        | Industry standard for SaaS billing                     |
| Tracking            | CallRail or Twilio                            | Pay-per-call lead generation                           |
| Version Control     | GitHub                                        | With GitHub Codespaces for mobile development          |
| AI Tooling          | Antigravity IDE + Gemini CLI + GitHub Copilot | Full agentic development stack                         |

---

## Risk Register

| Risk                                   | Likelihood | Mitigation                                                                 |
| -------------------------------------- | ---------- | -------------------------------------------------------------------------- |
| OSM data is sparse in rural areas      | Medium     | Layer with Outscraper bulk pull; display "Add a listing" CTA               |
| Google Places API rate limits exceeded | Low        | Batch requests; cache results; use OSM as baseline                         |
| Domain registration unavailable        | Medium     | Have spincycle.city ready as backup                                        |
| pSEO pages fail to rank                | Medium     | Ensure unique content per page, structured data, strong Lighthouse scores  |
| B2B cold outreach gets no responses    | Low        | Start with Speed Queen authorized dealer locator page to identify contacts |

---

*This roadmap is a living document. Update as phases complete.*
