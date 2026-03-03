#Requires -Modules Microsoft.Graph.Authentication, Microsoft.Graph.Identity.SignIns
<#
.SYNOPSIS
    Creates a Named Location for your corporate network (IP address ranges).

.DESCRIPTION
    Create this BEFORE running Create-HybridCAPolicy.ps1.
    Add your office/VPN IP ranges. Users connecting from these IPs will be considered "on corporate network."

.PARAMETER IPRanges
    Array of IP ranges in CIDR format, e.g. @("192.168.1.0/24", "10.0.0.0/8")

.EXAMPLE
    .\New-CorporateNetworkLocation.ps1 -IPRanges @("203.0.113.0/24", "198.51.100.50/32")
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string[]]$IPRanges
)

Connect-MgGraph -Scopes "Policy.ReadWrite.ConditionalAccess"

$cidrRanges = $IPRanges | ForEach-Object {
    @{ cidrAddress = $_ }
}

$params = @{
    displayName = "Corporate Network"
    "@odata.type" = "#microsoft.graph.ipNamedLocation"
    ipRanges = $cidrRanges
    isTrusted = $true
}

$location = New-MgIdentityConditionalAccessNamedLocation -BodyParameter $params
Write-Host "Created Named Location: $($location.DisplayName)" -ForegroundColor Green
Write-Host "Id: $($location.Id)" -ForegroundColor Cyan
Write-Host "`nUse this Id with Create-HybridCAPolicy.ps1:" -ForegroundColor Yellow
Write-Host "  .\Create-HybridCAPolicy.ps1 -CorporateNetworkLocationId `"$($location.Id)`"" -ForegroundColor White

Disconnect-MgGraph | Out-Null
