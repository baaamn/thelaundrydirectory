# Filename: Invoke-DomainRater.ps1
# Version: v1.0

<#
.SYNOPSIS
    Evaluates a list of domain name candidates against the Greg Isenberg B2B Directory Playbook rubric.

.DESCRIPTION
    This script formats a domain name evaluation prompt specifically calibrated for a pSEO laundromat 
    directory. It rates domains on three axes: B2B Authority, Local Search Intent, and pSEO Routing.
    The output prompt is designed to be fed directly into Gemini CLI or Antigravity IDE for AI rating.

.PARAMETER Domains
    An array of domain name strings to evaluate (e.g., @("TheLaundryDirectory.com", "suds.directory")).

.PARAMETER OutputFile
    Optional path to save the formatted prompt to a file. If omitted, outputs to console.

.EXAMPLE
    # Example 1: Interactive — Rate a quick list in the console
    $Domains = @("TheLaundryDirectory.com", "spincycle.city", "coinop.app")
    .\scripts\Invoke-DomainRater.ps1 -Domains $Domains

.EXAMPLE
    # Example 2: Script Scope — Save the prompt to a file and feed it to Gemini CLI
    $Domains = @("TheLaundryDirectory.com", "fluffandfold.it", "suds.directory")
    $PromptPath = Join-Path -Path $HOME -ChildPath "Projects\thelaundrydirectory\docs\domain-evaluation.md"
    .\scripts\Invoke-DomainRater.ps1 -Domains $Domains -OutputFile $PromptPath
    # Then run: gemini --file $PromptPath

.NOTES
    The rating rubric is modeled after Greg Isenberg's B2B Directory Playbook — NOT general 
    domain aftermarket valuation tools (Atom.com, EstiBot). Those tools rate flip-value, 
    not pSEO operational fitness.
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)]
    [string[]]$Domains,

    [Parameter(Mandatory=$false)]
    [string]$OutputFile
)

$DomainList = $Domains | ForEach-Object { "- $_" }
$DomainBlock = $DomainList -join "`n"

$Prompt = @"
# Role and Objective
You are a Senior Programmatic SEO (pSEO) Architect executing the Greg Isenberg B2B Directory Playbook.
Your objective is to ruthlessly rate the following domain names for a hyper-local Laundromat Directory.

# The Business Model
- Revenue: High-ticket B2B sponsorships from commercial distributors (Speed Queen, Dexter), 
  repair technicians, and laundromat financing brokers ($500/month per placement).
- Traffic: Programmatic SEO via thousands of dynamic city/state pages ("/seattle-wa", "/portland-or").
- Target users: (1) Consumers searching Google for local laundromats; (2) Laundromat OWNERS 
  being cold-emailed from a professional directory domain.

# Grading Rubric (Strict — 1-10 per domain)
Grade ONLY on these three axes. Do NOT factor in startup trendiness or domain flip value.

1. B2B Authority (40% weight)
   Will a 60-year-old commercial equipment distributor trust a cold email from this domain?
   Favor: official-sounding, .com, industry-specific terms.
   Penalize: .app, .quest, .now, .io (confuses non-technical owners), slang.

2. Local Search Intent (35% weight)
   Does this match what a consumer physically types into Google when they need a laundromat?
   Favor: words like "directory", "laundromat", "laundry", "finder", geographic terms.
   Penalize: abstract names, domain hacks that require explanation, ambiguous phrases.

3. pSEO Routing Readiness (25% weight)
   Does the domain look natural when a city/state slug is appended?
   Example: "TheLaundryDirectory.com/seattle-wa" vs. "Washr.io/seattle-wa"
   Favor: noun-form domains that read as a destination. Penalize: verb forms, domain hacks.

# Domains to Evaluate
$DomainBlock

# Required Output Format
For each domain, provide:
- Domain name
- B2B Authority score (x/10) with one-sentence justification
- Local Search Intent score (x/10) with one-sentence justification  
- pSEO Routing score (x/10) with one-sentence justification
- Weighted Final Score (x/10)
- Tier: S-Tier (Buy Now) | A-Tier (Strong) | B-Tier (Viable) | C-Tier (Avoid)

End with a single "Architect's Recommendation" paragraph naming the top pick.
"@

if ($OutputFile) {
    $Prompt | Set-Content -Path $OutputFile -Encoding UTF8
    Write-Host "Domain rating prompt saved to: $OutputFile" -ForegroundColor Green
    Write-Host "Feed to Gemini CLI with: gemini --file '$OutputFile'" -ForegroundColor Cyan
} else {
    Write-Output $Prompt
}
