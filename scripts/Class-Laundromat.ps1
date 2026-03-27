# Filename: Class-Laundromat.ps1
# Version: v1.1

<#
.SYNOPSIS
    Defines the structured data class for a Laundromat directory object.

.DESCRIPTION
    This script establishes a robust, schema-strict blueprint (class) for a Laundromat record.
    It encapsulates core identity, granular geographic coordinates for spatial querying,
    operational hours, dynamic amenities, and monetization/subscription tier metadata.
    
    This class must be dot-sourced or loaded before any ingestion script runs.

.PARAMETER None
    Classes do not take parameters directly at the script level.

.EXAMPLE
    # Example 1: Interactive — Instantiate a basic free-tier laundromat and inspect it
    . .\Class-Laundromat.ps1
    $NewLaundromat = [Laundromat]::new()
    $NewLaundromat.BusinessName = "Suds & Duds"
    $NewLaundromat.Slug = "suds-and-duds-seattle-wa"
    $NewLaundromat | Format-List

.EXAMPLE
    # Example 2: Script/Automation Scope — Export a configured object to JSON for database insertion
    . .\scripts\Class-Laundromat.ps1
    $Laundromat = [Laundromat]::new()
    $Laundromat.BusinessName = "Coin-Op King"
    $Laundromat.Latitude = 47.6062
    $Laundromat.Longitude = -122.3321
    $Laundromat.Amenities += "Large Machines"
    $Laundromat.HasCardPayment = $true
    $ExportPath = Join-Path -Path $HOME -ChildPath "Projects\thelaundrydirectory\data\LaundromatData.json"
    $Laundromat | ConvertTo-Json | Out-File -FilePath $ExportPath
    Write-Host "Exported to $ExportPath" -ForegroundColor Green

.NOTES
    - Requires PowerShell 5.0+ for custom class support.
    - Version 1.1 adds "Data Moat" boolean fields for high-speed filtering (Payment, Dog Wash).
    - Amenities use a string array for schema extensibility.
    - Latitude/Longitude are mandatory for radius-based geospatial queries.
#>

class Laundromat {

    # ─── Core Identity ─────────────────────────────────────────────────────────
    # Logic Block: The UUID is auto-generated to ensure every record has a truly unique,
    # portable identifier that doesn't collide across data sources.
    [string]$Id = [guid]::NewGuid().ToString()
    
    [string]$BusinessName
    
    # Logic Block: The Slug is critical for programmatic SEO URL routing.
    # Format: "business-name-city-state"
    [string]$Slug

    # ─── Geographic Data ───────────────────────────────────────────────────────
    [string]$StreetAddress
    [string]$City
    [string]$State
    [string]$ZipCode
    [double]$Latitude
    [double]$Longitude

    # ─── Contact & Operational Metadata ───────────────────────────────────────
    [string]$Phone
    [string]$Website
    
    # Logic Block: We flag 24-hour separately for fast filtering.
    [bool]$Is24Hours
    [hashtable]$OperatingHours

    # ─── Data Moat Features (High-Speed Filtering) ─────────────────────────────
    # Logic Block: Boolean fields for the most requested search filters.
    # These are promoted from the 'Amenities' array to dedicated properties
    # to enable faster indexing and cleaner pSEO state management.
    [bool]$HasCardPayment    # Core pain point #1
    [bool]$HasDogWash        # High-value expansion niche
    [bool]$HasWaterVending   # High-value expansion niche
    [int]$MachineCount       # Indicator of scale
    [string]$CapacityRating  # "Small", "Medium", "XL", "Jumbo"
    
    # ─── Amenities Architecture (General) ──────────────────────────────────────
    # Array values: "Free WiFi", "Wash-and-fold", "Attendant on Duty", 
    #              "Wheelchair Accessible", "Vending", "TV", "Coffee"
    [string[]]$Amenities

    # ─── Review & Rating Data ─────────────────────────────────────────────────
    [double]$GoogleRating
    [int]$ReviewCount
    [string]$GooglePlaceId

    # ─── Monetization & Directory Status ─────────────────────────────────────
    [bool]$IsClaimed
    [string]$SubscriptionTier  # "Free", "Premium", "Featured"

    # ─── Data Provenance & Verification ───────────────────────────────────────
    [datetime]$DateAdded
    [datetime]$LastUpdated
    [datetime]$VerifiedDate    # Core pain point #2: "Is this data still accurate?"
    [string]$DataSource        # "OSM", "GooglePlaces", "Manual"

    # ─── Constructor ──────────────────────────────────────────────────────────
    Laundromat() {
        $this.IsClaimed        = $false
        $this.Is24Hours        = $false
        $this.HasCardPayment   = $false
        $this.HasDogWash       = $false
        $this.HasWaterVending  = $false
        $this.MachineCount     = 0
        $this.CapacityRating   = "Medium"
        $this.SubscriptionTier = "Free"
        $this.Amenities        = @()
        $this.OperatingHours   = @{}
        $this.DateAdded        = (Get-Date)
        $this.LastUpdated      = (Get-Date)
        $this.VerifiedDate     = (Get-Date)
        $this.DataSource       = "Unknown"
    }
}

