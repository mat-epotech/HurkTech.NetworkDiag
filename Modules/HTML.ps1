# =============================================================================
# HurkTech.NetworkDiag
# File      : HTML.ps1
# Version   : 1.00
# Developer : Mat Banke
# =============================================================================

function Convert-StatusColor {

    param([bool]$Status)

    if($Status)
    {
        return "status-good"
    }

    return "status-bad"

}

function New-Section {

    param(
        [string]$Title,
        [string]$Body
    )

@"
<details open>
<summary>$Title</summary>
<div class="section">
$Body
</div>
</details>

"@

}

function Convert-ObjectToTable {

    param(
        [Parameter(Mandatory)]
        $Object
    )

    if($null -eq $Object)
    {
        return "<i>No data available.</i>"
    }

    return ($Object |
        ConvertTo-Html `
            -Fragment `
            | Out-String)

}

function Convert-TextBlock {

    param([string]$Text)

    $Safe = Convert-ToHtmlSafe $Text

    return "<pre>$Safe</pre>"

}

function New-HealthCards {

    $Summary = Get-InternetSummary
    $Gateway = Test-DefaultGateway
    $Health = Get-HealthScore

$GatewayColor = Convert-StatusColor $Gateway.Reachable
$DNSColor = Convert-StatusColor $Summary.DNSWorking
$InternetColor = Convert-StatusColor $Summary.InternetReachable

@"

<div class="cards">

<div class="card">
<h3>Health Score</h3>
<div class="big">$($Health.Score)%</div>
</div>

<div class="card $GatewayColor">
<h3>Gateway</h3>
<div class="big">$($Gateway.Status)</div>
</div>

<div class="card $DNSColor">
<h3>DNS</h3>
<div class="big">
$(if($Summary.DNSWorking){"Working"}else{"Failed"})
</div>
</div>

<div class="card $InternetColor">
<h3>Internet</h3>
<div class="big">
$(if($Summary.InternetReachable){"Connected"}else{"Offline"})
</div>
</div>

</div>

"@

}

function New-HTMLReport {

    Write-Info "Generating HTML report..."

    $ReportFile = New-ReportFileName

    $Computer = Get-ComputerInformation
    $Memory = Get-MemoryInformation
    $Disks = Get-DiskInformation

    $Adapters = Get-NetworkAdapters
    $IP = Get-IPAddresses
    $DNS = Get-DnsInformation
    $Gateway = Get-GatewayInformation

    $Wireless = Get-WirelessSummary

    $Internet = Test-InternetConnection

    $Firewall = Test-Firewall

    $Defender = Test-WindowsDefender

    $Updates = Test-WindowsUpdates

    $Events = Get-RecentNetworkEvents

    $Trace = Get-TraceSummary

$html = @"

<!DOCTYPE html>

<html>

<head>

<meta charset="utf-8">

<title>HurkTech.NetworkDiag Report</title>

<link rel="stylesheet" href="../Assets/report.css">

<script src="../Assets/report.js"></script>

</head>

<body>

<div class="header">

<h1>HurkTech.NetworkDiag</h1>

<div class="subtitle">

Version $($script:Version)

<br>

Generated $(Get-Date)

<br>

Computer $env:COMPUTERNAME

</div>

</div>

$(New-HealthCards)

$(New-Section "Computer Information" (Convert-ObjectToTable $Computer))

$(New-Section "Memory" (Convert-ObjectToTable $Memory))

$(New-Section "Disk Information" (Convert-ObjectToTable $Disks))

$(New-Section "Network Adapters" (Convert-ObjectToTable $Adapters))

$(New-Section "IP Addresses" (Convert-ObjectToTable $IP))

$(New-Section "DNS Servers" (Convert-ObjectToTable $DNS))

$(New-Section "Gateways" (Convert-ObjectToTable $Gateway))

$(New-Section "Wireless Summary" (Convert-ObjectToTable $Wireless))

$(New-Section "Internet Connectivity" (Convert-ObjectToTable $Internet))

$(New-Section "Firewall" (Convert-ObjectToTable $Firewall))

$(New-Section "Windows Defender" (Convert-ObjectToTable $Defender))

$(New-Section "Recent Updates" (Convert-ObjectToTable $Updates))

$(New-Section "Recent Network Events" (Convert-ObjectToTable $Events))

$(New-Section "Trace Summary" (Convert-ObjectToTable $Trace))

$(New-Section "IPCONFIG /ALL" (Convert-TextBlock (Get-IPConfiguration)))

$(New-Section "Route Print" (Convert-TextBlock (Get-RoutingTable)))

$(New-Section "ARP Cache" (Convert-TextBlock (Get-ArpTable)))

$(New-Section "Active Connections" (Convert-TextBlock (Get-Netstat)))

$(New-Section "Wireless Interfaces" (Convert-TextBlock (Get-WirelessStatus)))

$(New-Section "Saved WiFi Profiles" (Convert-TextBlock (Get-WirelessProfiles)))

$(New-Section "Trace Interfaces" (Convert-TextBlock (Get-TraceInterfaces)))

$(New-Section "Trace Scenarios" (Convert-TextBlock (Get-TraceScenarios)))

</body>

</html>

"@

    Set-Content `
        -Path $ReportFile `
        -Value $html `
        -Encoding UTF8

    Write-SuccessLog "HTML report created."

    Invoke-Item $ReportFile

}

Write-Info "HTML module loaded."