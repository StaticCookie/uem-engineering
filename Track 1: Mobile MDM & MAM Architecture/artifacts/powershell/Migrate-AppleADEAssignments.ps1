#Requires -Modules Microsoft.Graph.Authentication

<#
    Bulk-reassigns Apple ADE devices from legacy Enrollment Profiles to new Enrollment Policies.
    Configure each Profile as needed, Rename Enrollment Profile # to the Historic profile & Enrollment Policy # to the New Policy, 
    Add additional lines where needed
#>

# ==========================================
# 1. EDIT YOUR MAPPING HERE ("Old Profile" = "New Policy")
# ==========================================
$ProfileMap = @{
    "Enrollment Profile A" = "Enrollment Policy A"
    "Enrollment Profile B" = "Enrollment Policy B"
    # Add as many pairs as needed (old and new names must be distinct)
}

$DryRun    = $true   # Keep $true first to preview; set $false to make changes
$BatchSize = 50      # Devices reassigned per API call

# ==========================================
# 2. CONNECT TO MICROSOFT GRAPH
# ==========================================
Connect-MgGraph -Scopes "DeviceManagementServiceConfig.ReadWrite.All" -NoWelcome

# Small helper to handle Graph paging (needed if you have >100 devices)
function Get-GraphAll {
    param([string]$Uri)
    $items = @()
    do {
        $res = Invoke-MgGraphRequest -Method GET -Uri $Uri
        if ($res.value) { $items += $res.value }
        $Uri = $res.'@odata.nextLink'
    } while ($Uri)
    return $items
}

# ==========================================
# 3. LOOP THROUGH TOKENS & REASSIGN DEVICES
# ==========================================
$tokens = Get-GraphAll -Uri "https://graph.microsoft.com/beta/deviceManagement/depOnboardingSettings"

foreach ($token in $tokens) {
    Write-Host "`nChecking ABM Token: $($token.tokenName)" -ForegroundColor White

    $allProfiles = Get-GraphAll -Uri "https://graph.microsoft.com/beta/deviceManagement/depOnboardingSettings/$($token.id)/enrollmentProfiles"
    $devices     = Get-GraphAll -Uri "https://graph.microsoft.com/beta/deviceManagement/depOnboardingSettings/$($token.id)/importedAppleDeviceIdentities"

    foreach ($map in $ProfileMap.GetEnumerator()) {
        $oldName = $map.Key
        $newName = $map.Value

        $oldProfile = $allProfiles | Where-Object { $_.displayName -eq $oldName } | Select-Object -First 1
        $newPolicy  = $allProfiles | Where-Object { $_.displayName -eq $newName } | Select-Object -First 1

        if (-not $oldProfile -or -not $newPolicy) {
            Write-Warning "Skipping '$oldName' -> '$newName' (not found on token '$($token.tokenName)')."
            continue
        }

        # Grab serial numbers currently assigned to the old profile
        $serials = @(
            $devices |
                Where-Object { $_.requestedEnrollmentProfileId -eq $oldProfile.id } |
                Select-Object -ExpandProperty serialNumber
        )

        if ($serials.Count -eq 0) {
            Write-Host "  0 devices on '$oldName' — nothing to do." -ForegroundColor DarkGray
            continue
        }

        Write-Host "  Found $($serials.Count) device(s): '$oldName' -> '$newName'" -ForegroundColor Cyan

        if ($DryRun) {
            Write-Host "  [DRY RUN] No changes made. Set `$DryRun = `$false to execute." -ForegroundColor Yellow
            continue
        }

        # Reassign in batches (Graph expects serial numbers in 'deviceIds')
        for ($i = 0; $i -lt $serials.Count; $i += $BatchSize) {
            $end   = [Math]::Min($i + $BatchSize - 1, $serials.Count - 1)
            $batch = @($serials[$i..$end])
            $body  = @{ deviceIds = $batch } | ConvertTo-Json -Depth 3

            $uri = "https://graph.microsoft.com/beta/deviceManagement/depOnboardingSettings/$($token.id)/enrollmentProfiles/$($newPolicy.id)/updateDeviceProfileAssignment"
            Invoke-MgGraphRequest -Method POST -Uri $uri -Body $body -ContentType "application/json"

            Write-Host "  Reassigned batch of $($batch.Count) device(s) to '$newName'." -ForegroundColor Green
        }
    }
}
