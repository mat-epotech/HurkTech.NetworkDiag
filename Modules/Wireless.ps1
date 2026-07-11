# =============================================================================
# HurkTech.NetworkDiag
# File      : Wireless.ps1
# Version   : 1.00
# Developer : Mat Banke
# =============================================================================

function Get-WirelessInterfaces {

    Write-Info "Collecting wireless interface information..."

    try {

        Get-NetAdapter |
            Where-Object {
                $_.InterfaceDescription -match "Wireless|Wi-Fi|802.11|WLAN"
            } |
            Select-Object `
                Name,
                Status,
                LinkSpeed,
                MacAddress,
                InterfaceDescription

    }
    catch {

        @()

    }

}

function Get-WirelessStatus {

    Invoke-ConsoleCommand "netsh wlan show interfaces"

}

function Get-WirelessProfiles {

    Invoke-ConsoleCommand "netsh wlan show profiles"

}

function Get-WirelessDrivers {

    Invoke-ConsoleCommand "netsh wlan show drivers"

}

function Get-WirelessCapabilities {

    Invoke-ConsoleCommand "netsh wlan show wirelesscapabilities"

}

function Get-WirelessNetworks {

    Invoke-ConsoleCommand "netsh wlan show networks mode=bssid"

}

function Get-WirelessProfilePassword {

    param(
        [Parameter(Mandatory)]
        [string]$ProfileName
    )

    Invoke-ConsoleCommand "netsh wlan show profile name=""$ProfileName"" key=clear"

}

function Get-SavedWifiProfiles {

    $Output = Get-WirelessProfiles

    $Profiles = @()

    foreach($Line in ($Output -split "`r?`n"))
    {

        if($Line -match ":\s*(.+)$")
        {
            $Value = $Matches[1].Trim()

            if($Value.Length -gt 0)
            {
                $Profiles += $Value
            }
        }

    }

    $Profiles | Sort-Object -Unique

}

function Export-WifiPasswords {

    $Profiles = Get-SavedWifiProfiles

    $Results = @()

    foreach($Profile in $Profiles)
    {

        $Info = Get-WirelessProfilePassword $Profile

        $Password = ""

        foreach($Line in ($Info -split "`r?`n"))
        {

            if($Line -match "Key Content\s*:\s*(.+)$")
            {
                $Password = $Matches[1].Trim()
            }

        }

        $Results += [PSCustomObject]@{

            Profile  = $Profile
            Password = $Password

        }

    }

    return $Results

}

function Show-WirelessInformation {

    Clear-Host

    Write-Header "Wireless Information"

    Write-Section "Wireless Adapter(s)"

    $Adapters = Get-WirelessInterfaces

    if($Adapters.Count -eq 0)
    {
        Write-Host "No wireless adapters detected." -ForegroundColor Yellow
    }
    else
    {
        $Adapters | Format-Table -AutoSize
    }

    Write-Section "Current Wireless Status"

    Write-Host (Get-WirelessStatus)

    Pause-Tool

}

function Show-WirelessProfiles {

    Clear-Host

    Write-Header "Saved Wi-Fi Profiles"

    Write-Host (Get-WirelessProfiles)

    Pause-Tool

}

function Show-WirelessDrivers {

    Clear-Host

    Write-Header "Wireless Drivers"

    Write-Host (Get-WirelessDrivers)

    Pause-Tool

}

function Show-WirelessNetworks {

    Clear-Host

    Write-Header "Nearby Wireless Networks"

    Write-Host (Get-WirelessNetworks)

    Pause-Tool

}

function Show-WifiPasswords {

    Clear-Host

    Write-Header "Saved Wi-Fi Passwords"

    $Passwords = Export-WifiPasswords

    if($Passwords.Count -eq 0)
    {
        Write-Host "No saved profiles found." -ForegroundColor Yellow
    }
    else
    {
        $Passwords | Format-Table -AutoSize
    }

    Pause-Tool

}

function Get-WirelessSummary {

    $Status = Get-WirelessStatus

    $SSID = ""
    $Signal = ""
    $Radio = ""

    foreach($Line in ($Status -split "`r?`n"))
    {

        if($Line -match "^\s*SSID\s*:\s*(.+)$")
        {
            if($Line -notmatch "BSSID")
            {
                $SSID = $Matches[1].Trim()
            }
        }

        if($Line -match "^\s*Signal\s*:\s*(.+)$")
        {
            $Signal = $Matches[1].Trim()
        }

        if($Line -match "^\s*Radio type\s*:\s*(.+)$")
        {
            $Radio = $Matches[1].Trim()
        }

    }

    [PSCustomObject]@{

        SSID = $SSID
        Signal = $Signal
        Radio = $Radio
        Profiles = (Get-SavedWifiProfiles).Count

    }

}

Write-Info "Wireless module loaded."