#Requires -Modules Microsoft.Graph.Authentication, Microsoft.Graph.Identity.SignIns
<#
.SYNOPSIS
    Lists all Named Locations in your tenant. Use the Id of "Corporate Network" with Create-HybridCAPolicy.ps1
#>

Connect-MgGraph -Scopes "Policy.Read.ConditionalAccess", "Directory.Read.All"

Write-Host "`nNamed Locations in your tenant:`n" -ForegroundColor Cyan
Get-MgIdentityConditionalAccessNamedLocation | Format-Table Id, DisplayName, @{N='Type';E={$_.AdditionalProperties.'@odata.type'}} -AutoSize

Write-Host "`nCopy the Id of your Corporate Network and use it with Create-HybridCAPolicy.ps1:" -ForegroundColor Yellow
Write-Host '  .\Create-HybridCAPolicy.ps1 -CorporateNetworkLocationId "<paste-id-here>"' -ForegroundColor White

Disconnect-MgGraph | Out-Null
