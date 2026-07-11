# =============================================================================
# HurkTech.NetworkDiag
# File      : Internet.ps1
# Version   : 1.00
# Developer : Mat Banke
# =============================================================================

$script:DefaultPingTargets = @(
    "1.1.1.1",
    "8.8.8.8",
    "google.com"
)

function Test-InternetConnection {

    Write-Info "Running Internet connectivity tests..."

    $Results = @()

    foreach ($Target in $script:DefaultPingTargets)
    {
        try
        {
            $Ping = Test-Connection `
                -ComputerName $Target `
                -Count 2 `
                -ErrorAction Stop

            $Avg = ($Ping | Measure-Object ResponseTime -Average).Average

            $Results += [PSCustomObject]@{
                Target      = $Target
                Reachable   = $true
                AverageMS   = [Math]::Round($Avg,1)
            }
        }
        catch
        {
            $Results += [PSCustomObject]@{
                Target      = $Target
                Reachable   = $false
                AverageMS   = ""
            }
        }
    }

    return $Results

}

function Test-DNSResolution {

    Write-Info "Testing DNS..."

    try
    {
        Resolve-DnsName google.com -ErrorAction Stop | Out-Null

        return [PSCustomObject]@{
            Status = "Working"
            Success = $true
        }
    }
    catch
    {
        return [PSCustomObject]@{
            Status = "Failed"
            Success = $false
        }
    }

}

function Invoke-Ping {

    param(
        [Parameter(Mandatory)]
        [string]$Target
    )

    Invoke-ConsoleCommand "ping $Target"

}

function Invoke-ContinuousPing {

    param(
        [Parameter(Mandatory)]
        [string]$Target
    )

    cmd.exe /k "ping -t $Target"

}

function Invoke-Traceroute {

    param(
        [Parameter(Mandatory)]
        [string]$Target
    )

    Invoke-ConsoleCommand "tracert $Target"

}

function Invoke-NSLookup {

    param(
        [Parameter(Mandatory)]
        [string]$Target
    )

    Invoke-ConsoleCommand "nslookup $Target"

}

function Test-GatewayConnectivity {

    $Gateway = Get-NetRoute `
        -DestinationPrefix "0.0.0.0/0" `
        -ErrorAction SilentlyContinue |
        Sort-Object RouteMetric |
        Select-Object -First 1

    if(!$Gateway)
    {
        return $false
    }

    return (Test-HostPing $Gateway.NextHop)

}

function Get-InternetSummary {

    $Gateway = Test-GatewayConnectivity

    $DNS = Test-DNSResolution

    $Internet = Test-InternetConnection

    [PSCustomObject]@{

        GatewayReachable = $Gateway

        DNSWorking = $DNS.Success

        InternetReachable = (
            $Internet |
            Where-Object Reachable |
            Measure-Object
        ).Count -gt 0

    }

}

function Show-InternetTests {

    Clear-Host

    Write-Header "Internet Connectivity Tests"

    Test-InternetConnection |
        Format-Table -AutoSize

    Write-Section "DNS"

    Test-DNSResolution |
        Format-List

    Pause-Tool

}

function Show-Ping {

    Clear-Host

    Write-Header "Ping Test"

    $Target = Read-Host "Host or IP"

    Write-Host ""

    Write-Host (Invoke-Ping $Target)

    Pause-Tool

}

function Show-ContinuousPing {

    Clear-Host

    Write-Header "Continuous Ping"

    $Target = Read-Host "Host or IP"

    Invoke-ContinuousPing $Target

}

function Show-Traceroute {

    Clear-Host

    Write-Header "Traceroute"

    $Target = Read-Host "Host or IP"

    Write-Host ""

    Write-Host (Invoke-Traceroute $Target)

    Pause-Tool

}

function Show-NSLookup {

    Clear-Host

    Write-Header "DNS Lookup"

    $Target = Read-Host "Hostname"

    Write-Host ""

    Write-Host (Invoke-NSLookup $Target)

    Pause-Tool

}

Write-Info "Internet module loaded."