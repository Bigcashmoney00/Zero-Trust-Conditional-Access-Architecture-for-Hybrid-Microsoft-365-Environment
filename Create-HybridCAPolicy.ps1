#Requires -Modules Microsoft.Graph.Authentication, Microsoft.Graph.Identity.SignIns
<#
.SYNOPSIS
    Creates a Hybrid Conditional Access policy that blocks cloud app access when users are NOT on the corporate network.

.DESCRIPTION
    This script creates a Conditional Access policy that:
    - Applies to: All users
    - Target cloud apps: Office 365, Microsoft Azure Management, Azure Active Directory
    - Target platforms: Windows 10/11, macOS
    - Condition: Block access when user location is NOT in the corporate network
    - Effect: Block access (user must connect to corporate network/VPN to access)

.PREREQUISITES
    1. Install-Module Microsoft.Graph.Authentication, Microsoft.Graph.Identity.SignIns
    2. Named location "Corporate Network" must exist in Entra ID with your corporate IP ranges
    3. Run as user with Conditional Access Administrator or Global Administrator role

.EXAMPLE
    .\Create-HybridCAPolicy.ps1 -CorporateNetworkLocationId "<guid-of-named-location>"
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, HelpMessage = "The Object ID of the Named Location for your corporate network. Get from: Get-MgIdentityConditionalAccessNamedLocation")]
    [string]$CorporateNetworkLocationId
)

# Connect to Microsoft Graph with required scopes
$scopes = @(
    "Policy.ReadWrite.ConditionalAccess",
    "Directory.Read.All"
)

try {
    Connect-MgGraph -Scopes $scopes -NoWelcome
} catch {
    Write-Error "Failed to connect to Microsoft Graph. Ensure you have the required permissions."
    exit 1
}

# Verify the named location exists
$namedLocation = Get-MgIdentityConditionalAccessNamedLocation -Filter "id eq '$CorporateNetworkLocationId'" -ErrorAction SilentlyContinue
if (-not $namedLocation) {
    Write-Warning "Named location with ID '$CorporateNetworkLocationId' not found. Listing available named locations:"
    Get-MgIdentityConditionalAccessNamedLocation | Format-Table Id, DisplayName -AutoSize
    exit 1
}

Write-Host "Using corporate network: $($namedLocation.DisplayName)" -ForegroundColor Green

# Cloud apps to protect
$cloudApps = @(
    "797f4846-ba00-4fd7-ba43-dac1f8f63013"  # Office 365
    "c44b4083-3bb0-49c1-b47d-974e53cbdf76"  # Microsoft Azure Management
    "00000002-0000-0000-c000-000000000000"   # Azure Active Directory (Microsoft Graph)
)

# Condition: Locations - exclude corporate network (block when NOT in corporate network)
$locationCondition = @{
    includeLocations = @("All")
    excludeLocations = @($CorporateNetworkLocationId)
}

# Condition: Device platforms - Windows, macOS
$platformCondition = @{
    includePlatforms = @("windows", "macOS")
    excludePlatforms = @()
}

# Build the Conditional Access policy
$params = @{
    displayName = "Block cloud apps when off corporate network"
    state       = "enabled"
    conditions  = @{
        users = @{
            includeUsers = @("All")
            excludeUsers = @()
        }
        applications = @{
            includeApplications = $cloudApps
            excludeApplications = @()
        }
        locations = $locationCondition
        platforms = $platformCondition
        clientAppTypes = @("all")  # Covers browser, mobile apps, desktop clients
    }
    grantControls = @{
        operator          = "AND"
        builtInControls   = @("block")
    }
}

try {
    New-MgIdentityConditionalAccessPolicy -BodyParameter $params
    Write-Host "`nConditional Access policy created successfully!" -ForegroundColor Green
    Write-Host "Policy name: Block cloud apps when off corporate network" -ForegroundColor Cyan
    Write-Host "`nUsers will be BLOCKED from Office 365, Azure, and Azure AD when not on the corporate network." -ForegroundColor Yellow
    Write-Host "They must connect to VPN or the corporate network to gain access." -ForegroundColor Yellow
} catch {
    Write-Error "Failed to create policy: $_"
    exit 1
}

Disconnect-MgGraph | Out-Null
