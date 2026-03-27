# Filename: Invoke-OSMDataPipeline.ps1
# Version: v2.1

<#
.SYNOPSIS
    Advanced, fault-tolerant ingestion pipeline for OpenStreetMap laundromat data.

.DESCRIPTION
    This script is the primary data ingestion pipeline for TheLaundryDirectory.
    It queries the OSM Overpass API for laundromat nodes within a given city/state 
    geographic bounding area. Key engineering features:

    - Exponential Backoff retry logic for API rate limiting and timeouts
    - Dynamic amenity mapping from raw OSM tags to clean, indexable strings
    - NEW: "Data Moat" extraction (Card Payment, Dog Wash, Water Vending)
    - Regex-based data hygiene (phone number normalization)
    - URL-friendly slug auto-generation for pSEO routing
    - Timestamped output filenames to preserve historical pull records

    Requires Class-Laundromat.ps1 to be dot-sourced before execution.

.PARAMETER City
    The target city for the data ingestion (e.g., "Seattle").

.PARAMETER State
    The full state name required by OSM for accurate bounding (e.g., "Washington", NOT "WA").

.PARAMETER MaxRetries
    Maximum number of API retry attempts before aborting. Default: 3.

.PARAMETER OutputDir
    Override the default data output directory. Defaults to $HOME\Projects\thelaundrydirectory\data.

.EXAMPLE
    # Example 1: Interactive — Test a single city, pipe results to console for inspection
    . .\scripts\Class-Laundromat.ps1
    .\scripts\Invoke-OSMDataPipeline.ps1 -City "Portland" -State "Oregon" -MaxRetries 1 -Verbose

.EXAMPLE
    # Example 2: Automation/Script Scope — Run via Windows Scheduled Task or global symlink
    # Assumes Class-Laundromat.ps1 is dot-sourced in the scheduled task script
    . "$HOME\Projects\thelaundrydirectory\scripts\Class-Laundromat.ps1"
    & "$HOME\BIN\Invoke-OSMDataPipeline.ps1" -City "Seattle" -State "Washington"

.NOTES
    - OpenStreetMap Overpass API rate limit: 10,000 queries/day.
    - Version 2.1 aligns with Laundromat Class v1.1 for specialized "Data Moat" filtering.
#>

[CmdletBinding()]
param (
    [Parameter(Mandatory=$true, HelpMessage="City to search (e.g., Seattle)")]
    [string]$City,

    [Parameter(Mandatory=$true, HelpMessage="Full state name (e.g., Washington)")]
    [string]$State,

    [Parameter(Mandatory=$false)]
    [int]$MaxRetries = 3,

    [Parameter(Mandatory=$false)]
    [string]$OutputDir = (Join-Path -Path $HOME -ChildPath "Projects\thelaundrydirectory\data")
)

# Logic Block: Dot-source the class definition if it hasn't been loaded yet.
$ClassPath = Join-Path -Path $PSScriptRoot -ChildPath "Class-Laundromat.ps1"
if (-not ([System.Management.Automation.PSTypeName]'Laundromat').Type) {
    if (Test-Path $ClassPath) {
        . $ClassPath
        Write-Verbose "Loaded [Laundromat] class from $ClassPath"
    } else {
        Write-Error "Class-Laundromat.ps1 not found at $ClassPath. Cannot proceed."
        return
    }
}

# Logic Block: Validate and prepare the output directory.
if (-not (Test-Path -Path $OutputDir)) {
    Write-Verbose "Creating output directory at: $OutputDir"
    New-Item -ItemType Directory -Path $OutputDir | Out-Null
}

# Logic Block: Construct the advanced Overpass Query Language (QL) payload.
$OverpassQL = @"
[out:json][timeout:50];
area[name="$City"]->.searchArea;
area[name="$State"]->.stateArea;
(
  node["shop"="laundry"](area.searchArea)(area.stateArea);
  node["amenity"="laundry"](area.searchArea)(area.stateArea);
);
out body;
"@

$Uri = "https://overpass-api.de/api/interpreter"
$Attempt = 0
$Success = $false
$Response = $null

# Logic Block: Robust API Call with Exponential Backoff.
do {
    $Attempt++
    try {
        Write-Verbose "Querying Overpass API for '$City, $State' (Attempt $Attempt of $MaxRetries)..."
        # Overpass expects 'data=' key in the POST body for direct QL strings.
        $Body = @{ data = $OverpassQL }
        $Response = Invoke-RestMethod -Uri $Uri -Method Post -Body $Body -ErrorAction Stop
        $Success = $true
    }
    catch {
        Write-Warning "API Call Failed (Attempt $Attempt): $($_.Exception.Message)"
        if ($Attempt -ge $MaxRetries) {
            Write-Error "Maximum retries reached. Aborting pipeline for $City, $State."
            return
        }
        $SleepTime = [math]::Pow(2, $Attempt) * 2
        Start-Sleep -Seconds $SleepTime
    }
} while (-not $Success)

Write-Verbose "API query returned $($Response.elements.Count) raw elements."

$NormalizedData = @()

# Logic Block: Data Normalization Loop
foreach ($Node in $Response.elements) {

    # --- "Data Moat" Mapping (Core Business Logic) ---
    # Logic Block: We extract highly-requested filters into boolean properties
    # for high-speed frontend filtering and SEO silo isolation.
    $HasCardPayment   = $false
    $HasDogWash       = $false
    $HasWaterVending  = $false
    
    # Card Payment Detection
    if ($Node.tags."payment:credit_cards" -match "yes" -or 
        $Node.tags."payment:contactless" -match "yes" -or 
        $Node.tags."payment:visa" -match "yes" -or
        $Node.tags."payment:debit_cards" -match "yes") {
        $HasCardPayment = $true
    }

    # Dog Wash Detection (Common adjacent tag)
    if ($Node.tags."dog_wash" -match "yes" -or 
        $Node.tags."amenity:dog_wash" -match "yes" -or
        $Node.tags."laundry:dog_wash" -match "yes") {
        $HasDogWash = $true
    }

    # Water Vending Detection
    if ($Node.tags."vending" -match "water" -or 
        $Node.tags."amenity" -match "water_point") {
        $HasWaterVending = $true
    }

    # --- Dynamic Amenity Mapping (General) ---
    $LocalAmenities = @()
    if ($Node.tags."payment:coins"         -match "yes") { $LocalAmenities += "Coin-Operated" }
    if ($HasCardPayment)                                { $LocalAmenities += "Card-Reader" }
    if ($Node.tags."payment:contactless"   -match "yes") { $LocalAmenities += "Contactless Pay" }
    if ($Node.tags."internet_access"       -match "wlan") { $LocalAmenities += "Free WiFi" }
    if ($Node.tags."wheelchair"            -match "yes") { $LocalAmenities += "Wheelchair Accessible" }
    if ($Node.tags."operator")                           { $LocalAmenities += "Attendant on Duty" }
    if ($Node.tags."laundry:service"       -match "yes") { $LocalAmenities += "Wash-and-fold" }
    if ($Node.tags."vending")                            { $LocalAmenities += "Vending Machines" }

    # --- Data Hygiene: Phone Normalization ---
    $CleanPhone = $null
    if ($Node.tags.phone) {
        $RawDigits = $Node.tags.phone -replace '\D', ''
        if ($RawDigits.Length -eq 11 -and $RawDigits.StartsWith("1")) { $RawDigits = $RawDigits.Substring(1) }
        if ($RawDigits.Length -eq 10) {
            $CleanPhone = "({0}) {1}-{2}" -f $RawDigits.Substring(0,3), $RawDigits.Substring(3,3), $RawDigits.Substring(6,4)
        }
    }

    # --- URL Slug Generation ---
    # Logic Block: The slug becomes the URL path for pSEO routing.
    # To prevent collisions (e.g. multiple "Independent Laundromat" in one city),
    # we append the last 4 or 5 digits of the OsmNodeId for generic names.
    $RawName = if ($Node.tags.name) { $Node.tags.name } else { "Independent Laundromat" }
    $SlugBase = ($RawName -replace '[^a-zA-Z0-9\s]', '' -replace '\s+', '-').ToLower()
    
    # Uniqueness check for slugs
    if ($SlugBase -match "laundromat|laundry" -and $SlugBase.Split("-").Count -le 3) {
        # Robust suffix extraction (last 5 digits of OsmNodeId)
        $IdStr = $Node.id.ToString()
        $UniqueSuffix = if ($IdStr.Length -ge 5) { $IdStr.Substring($IdStr.Length - 5) } else { $IdStr }
        $SlugBase = "$SlugBase-$UniqueSuffix"
    }

    $CitySlug = ($City -replace '\s+', '-').ToLower()
    $StateAbbr = switch ($State) {
        "Alabama" { "al" } "Alaska" { "ak" } "Arizona" { "az" } "Arkansas" { "ar" }
        "California" { "ca" } "Colorado" { "co" } "Connecticut" { "ct" } "Delaware" { "de" }
        "Florida" { "fl" } "Georgia" { "ga" } "Hawaii" { "hi" } "Idaho" { "id" }
        "Illinois" { "il" } "Indiana" { "in" } "Iowa" { "ia" } "Kansas" { "ks" }
        "Kentucky" { "ky" } "Louisiana" { "la" } "Maine" { "me" } "Maryland" { "md" }
        "Massachusetts" { "ma" } "Michigan" { "mi" } "Minnesota" { "mn" } "Mississippi" { "ms" }
        "Missouri" { "mo" } "Montana" { "mt" } "Nebraska" { "ne" } "Nevada" { "nv" }
        "New Hampshire" { "nh" } "New Jersey" { "nj" } "New Mexico" { "nm" } "New York" { "ny" }
        "North Carolina" { "nc" } "North Dakota" { "nd" } "Ohio" { "oh" } "Oklahoma" { "ok" }
        "Oregon" { "or" } "Pennsylvania" { "pa" } "Rhode Island" { "ri" } "South Carolina" { "sc" }
        "South Dakota" { "sd" } "Tennessee" { "tn" } "Texas" { "tx" } "Utah" { "ut" }
        "Vermont" { "vt" } "Virginia" { "va" } "Washington" { "wa" } "West Virginia" { "wv" }
        "Wisconsin" { "wi" } "Wyoming" { "wy" } default { $State.ToLower().Substring(0,2) }
    }
    $Slug = "$SlugBase-$CitySlug-$StateAbbr"

    # --- Construct Final [Laundromat] Object ---
    $Laundromat = [PSCustomObject]@{
        Id               = [guid]::NewGuid().ToString()
        BusinessName     = $RawName
        Slug             = $Slug
        StreetAddress    = if ($Node.tags."addr:street") { "$($Node.tags.'addr:housenumber') $($Node.tags.'addr:street')" } else { "Address Unavailable" }
        City             = if ($Node.tags."addr:city") { $Node.tags."addr:city" } else { $City }
        State            = $State
        ZipCode          = if ($Node.tags."addr:postcode") { $Node.tags."addr:postcode" } else { "" }
        Latitude         = $Node.lat
        Longitude        = $Node.lon
        Phone            = $CleanPhone
        Website          = $Node.tags.website
        Is24Hours        = ($Node.tags.opening_hours -match "24/7|00:00-24:00")
        HasCardPayment   = $HasCardPayment
        HasDogWash       = $HasDogWash
        HasWaterVending  = $HasWaterVending
        MachineCount     = 0 # Placeholder for enrichment
        CapacityRating   = "Medium" # Placeholder for enrichment
        Amenities        = $LocalAmenities
        GoogleRating     = $null
        ReviewCount      = 0
        IsClaimed        = $false
        SubscriptionTier = "Free"
        DateAdded        = (Get-Date -Format "o")
        LastUpdated      = (Get-Date -Format "o")
        VerifiedDate     = (Get-Date -Format "o")
        DataSource       = "OSM"
        OsmNodeId        = $Node.id
    }

    $NormalizedData += $Laundromat
}

# Logic Block: Export to timestamped JSON
$Timestamp = (Get-Date).ToString("yyyyMMdd_HHmmss")
$SafeCity = $City -replace '\s+', ''
$OutputFile = Join-Path -Path $OutputDir -ChildPath "OSM_${SafeCity}_${StateAbbr.ToUpper()}_$Timestamp.json"

$NormalizedData | ConvertTo-Json -Depth 4 | Out-File -FilePath $OutputFile -Encoding UTF8

Write-Host "Pipeline Complete: Extracted and normalized $($NormalizedData.Count) locations for $City, $State." -ForegroundColor Green
Write-Host "Output: $OutputFile" -ForegroundColor Cyan
