# =============================================================================
# HurkTech.NetworkDiag
# File      : Diagnostics.ps1
# Version   : 1.00
# Developer : Mat Banke
# =============================================================================

function Get-HealthScore {

    $Score = 100
    $Issues = @()

    # Default Gateway
    $Gateway = Test-DefaultGateway

    if (!$Gateway.Reachable)
    {
        $Score -= 25
        $Issues += "Default gateway is unreachable."
    }

    # DNS
    $DNS = Test-DNSResolution

    if (!$DNS.Success)
    {
        $Score -= 20
        $Issues += "DNS resolution failed."
    }

    # Internet
    $Internet = Test-InternetConnection

    if (($Internet | Where-Object Reachable).Count -eq 0)
    {
        $Score -= 30
        $Issues += "Internet connectivity failed."
    }

    # Connected Adapters
    $Adapters = Get-NetAdapter -ErrorAction SilentlyContinue

    if (($Adapters | Where-Object Status -eq "Up").Count -eq 0)
    {
        $Score -= 25
        $Issues += "No connected network adapters."
    }

    if ($Score -lt 0)
    {
        $Score = 0
    }

    [PSCustomObject]@{
        Score  = $Score
        Issues = $Issues
    }

}

function Test-APIPA {

    Get-NetIPAddress `
        -AddressFamily IPv4 `
        -ErrorAction SilentlyContinue |
    Where-Object {
        $_.IPAddress -like "169.254.*"
    }

}

function Test-MultipleGateways {

    (Get-NetRoute `
        -DestinationPrefix "0.0.0.0/0" `
        -ErrorAction SilentlyContinue).Count -gt 1

}

function Test-NetworkAdapters {

    Get-NetAdapter -ErrorAction SilentlyContinue |
    Select-Object `
        Name,
        Status,
        LinkSpeed,
        MacAddress,
        DriverVersion

}

function Test-DnsServers {

    Get-DnsClientServerAddress |
        Select-Object `
            InterfaceAlias,
            ServerAddresses

}

function Test-Firewall {

    Get-NetFirewallProfile |
        Select-Object `
            Name,
            Enabled,
            DefaultInboundAction,
            DefaultOutboundAction

}

function Test-WindowsDefender {

    try
    {
        Get-MpComputerStatus |
            Select-Object `
                AntivirusEnabled,
                RealTimeProtectionEnabled,
                AMServiceEnabled,
                AntivirusSignatureVersion
    }
    catch
    {
        return $null
    }

}

function Test-WindowsUpdates {

    try
    {
        Get-HotFix |
            Sort-Object InstalledOn -Descending |
            Select-Object -First 20
    }
    catch
    {
        return $null
    }

}

function Get-RecentNetworkEvents {

    try
    {

        Get-WinEvent `
            -LogName System `
            -MaxEvents 200 |
        Where-Object {

            $_.ProviderName -match "Tcpip|NetBT|DNS|Dhcp|WLAN|Kernel"

        } |
        Select-Object `
            TimeCreated,
            ProviderName,
            Id,
            LevelDisplayName,
            Message

    }
    catch
    {

        @()

    }

}

function Show-HealthSummary {

    Clear-Host

    Write-Header "Network Health"

    $Health = Get-HealthScore

    Write-Host ""
    Write-Host ("Overall Health Score : " + $Health.Score + "%")

    if($Health.Score -ge 90)
    {
        Write-Host "Status : Excellent" -ForegroundColor Green
    }
    elseif($Health.Score -ge 70)
    {
        Write-Host "Status : Good" -ForegroundColor Yellow
    }
    else
    {
        Write-Host "Status : Needs Attention" -ForegroundColor Red
    }

    Write-Host ""

    if($Health.Issues.Count -eq 0)
    {
        Write-Host "No issues detected." -ForegroundColor Green
    }
    else
    {
        Write-Host "Detected Issues:" -ForegroundColor Yellow

        foreach($Issue in $Health.Issues)
        {
            Write-Host (" • " + $Issue)
        }
    }

    Pause-Tool

}

function Show-FirewallStatus {

    Clear-Host

    Write-Header "Windows Firewall"

    Test-Firewall |
        Format-Table -AutoSize

    Pause-Tool

}

function Show-DefenderStatus {

    Clear-Host

    Write-Header "Windows Defender"

    $Defender = Test-WindowsDefender

    if($null -eq $Defender)
    {
        Write-Host "Windows Defender information unavailable."
    }
    else
    {
        $Defender | Format-List
    }

    Pause-Tool

}

function Show-WindowsUpdates {

    Clear-Host

    Write-Header "Recent Windows Updates"

    Test-WindowsUpdates |
        Format-Table -AutoSize

    Pause-Tool

}

function Show-NetworkEvents {

    Clear-Host

    Write-Header "Recent Network Events"

    Get-RecentNetworkEvents |
        Format-Table -Wrap -AutoSize

    Pause-Tool

}

Write-Info "Diagnostics module loaded."