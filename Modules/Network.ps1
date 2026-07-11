# =============================================================================
# HurkTech.NetworkDiag
# File      : Network.ps1
# Version   : 1.00
# Developer : Mat Banke
# =============================================================================

function Get-NetworkAdapters {

    Write-Info "Collecting network adapters..."

    Get-NetAdapter -ErrorAction SilentlyContinue |
        Sort-Object InterfaceMetric, Name |
        Select-Object `
            Name,
            InterfaceDescription,
            Status,
            LinkSpeed,
            MacAddress,
            DriverInformation,
            InterfaceIndex

}

function Get-IPAddresses {

    Write-Info "Collecting IP addresses..."

    Get-NetIPAddress -ErrorAction SilentlyContinue |
        Where-Object {
            $_.AddressFamily -in @("IPv4","IPv6")
        } |
        Sort-Object InterfaceAlias |
        Select-Object `
            InterfaceAlias,
            AddressFamily,
            IPAddress,
            PrefixLength,
            Type,
            SuffixOrigin

}

function Get-GatewayInformation {

    Write-Info "Collecting gateways..."

    Get-NetRoute `
        -DestinationPrefix "0.0.0.0/0" `
        -ErrorAction SilentlyContinue |
    Select-Object `
        InterfaceAlias,
        NextHop,
        RouteMetric

}

function Get-DnsInformation {

    Write-Info "Collecting DNS configuration..."

    Get-DnsClientServerAddress `
        -ErrorAction SilentlyContinue |
    Select-Object `
        InterfaceAlias,
        AddressFamily,
        ServerAddresses

}

function Get-NetworkInterfaces {

    Invoke-ConsoleCommand "netsh interface show interface"

}

function Get-RoutingTable {

    Invoke-ConsoleCommand "route print"

}

function Get-ArpTable {

    Invoke-ConsoleCommand "arp -a"

}

function Get-Netstat {

    Invoke-ConsoleCommand "netstat -ano"

}

function Get-IPConfiguration {

    Invoke-ConsoleCommand "ipconfig /all"

}

function Test-DefaultGateway {

    $Gateway = Get-NetRoute `
        -DestinationPrefix "0.0.0.0/0" `
        -ErrorAction SilentlyContinue |
        Sort-Object RouteMetric |
        Select-Object -First 1

    if (!$Gateway)
    {
        return [PSCustomObject]@{

            Status="No Gateway"
            Reachable=$false
            Address=""

        }
    }

    $Reachable = Test-HostPing $Gateway.NextHop

    [PSCustomObject]@{

        Status = if($Reachable){"Reachable"}else{"Unreachable"}

        Reachable = $Reachable

        Address = $Gateway.NextHop

    }

}

function Get-NetworkSummary {

    $Adapters = Get-NetAdapter -ErrorAction SilentlyContinue

    $Connected = ($Adapters |
        Where-Object Status -eq "Up").Count

    $Disconnected = ($Adapters |
        Where-Object Status -ne "Up").Count

    $IPv4 = (Get-NetIPAddress `
        -AddressFamily IPv4 `
        -ErrorAction SilentlyContinue |
        Where-Object {$_.IPAddress -notlike "169.254*"}).Count

    [PSCustomObject]@{

        ConnectedAdapters = $Connected

        DisconnectedAdapters = $Disconnected

        IPv4Addresses = $IPv4

        Gateway = (Test-DefaultGateway).Status

    }

}

function Show-NetworkInterfaces {

    Clear-Host

    Write-Header "Network Interfaces"

    Get-NetworkAdapters |
        Format-Table -AutoSize

    Pause-Tool

}

function Show-IPConfiguration {

    Clear-Host

    Write-Header "IP Configuration"

    Write-Host (Get-IPConfiguration)

    Pause-Tool

}

function Show-DNSInformation {

    Clear-Host

    Write-Header "DNS Configuration"

    Get-DnsInformation |
        Format-Table -AutoSize

    Pause-Tool

}

function Show-GatewayInformation {

    Clear-Host

    Write-Header "Gateway Information"

    Test-DefaultGateway |
        Format-List

    Pause-Tool

}

function Show-RoutingTable {

    Clear-Host

    Write-Header "Routing Table"

    Write-Host (Get-RoutingTable)

    Pause-Tool

}

function Show-ArpTable {

    Clear-Host

    Write-Header "ARP Cache"

    Write-Host (Get-ArpTable)

    Pause-Tool

}

function Show-Netstat {

    Clear-Host

    Write-Header "Active Connections"

    Write-Host (Get-Netstat)

    Pause-Tool

}

Write-Info "Network module loaded."