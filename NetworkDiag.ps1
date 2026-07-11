# =============================================================================
# HurkTech.NetworkDiag
# File      : NetworkDiag.ps1
# Version   : 1.00
# Developer : Mat Banke
# =============================================================================

$ErrorActionPreference = "Continue"

#------------------------------------------------------------------------------
# Project Paths
#------------------------------------------------------------------------------

$AppRoot = Split-Path -Parent $MyInvocation.MyCommand.Path

$Modules = Join-Path $AppRoot "Modules"

#------------------------------------------------------------------------------
# Load Modules
#------------------------------------------------------------------------------

$RequiredModules = @(
    "Utilities.ps1",
    "Banner.ps1",
    "Logging.ps1",
    "Computer.ps1",
    "Network.ps1",
    "Wireless.ps1",
    "Internet.ps1",
    "Diagnostics.ps1",
    "Repairs.ps1",
    "Tracing.ps1",
    "HTML.ps1"
)

foreach($Module in $RequiredModules)
{
    $File = Join-Path $Modules $Module

    if(Test-Path $File)
    {
        . $File
    }
    else
    {
        Write-Host ""
        Write-Host "Missing module:" -ForegroundColor Red
        Write-Host $Module -ForegroundColor Yellow
        Pause
        exit
    }
}

Write-Info "============================================================="
Write-Info "HurkTech.NetworkDiag Started"
Write-Info "============================================================="

#------------------------------------------------------------------------------
# Helper Functions
#------------------------------------------------------------------------------

function Open-NetworkConnections {

    Write-Info "Opening Network Connections"

    Start-Process ncpa.cpl

}

function Open-DeviceManager {

    Write-Info "Opening Device Manager"

    Start-Process devmgmt.msc

}

function Open-ControlPanel {

    Write-Info "Opening Control Panel"

    Start-Process control.exe

}

function Open-EventViewer {

    Write-Info "Opening Event Viewer"

    Start-Process eventvwr.msc

}

function Export-RawDiagnostics {

    Write-Info "Creating raw diagnostic report..."

    $File = Join-Path `
        $script:ReportsPath `
        ("Diagnostics_" + (Get-Date -Format "yyyyMMdd_HHmmss") + ".txt")

    $Output = @()

    $Output += "====================================================="
    $Output += " HurkTech.NetworkDiag"
    $Output += "====================================================="
    $Output += ""
    $Output += "Generated: $(Get-Date)"
    $Output += ""
    $Output += "-----------------------------------------------------"
    $Output += " COMPUTER"
    $Output += "-----------------------------------------------------"
    $Output += (systeminfo | Out-String)

    $Output += ""
    $Output += "-----------------------------------------------------"
    $Output += " IPCONFIG"
    $Output += "-----------------------------------------------------"
    $Output += (ipconfig /all | Out-String)

    $Output += ""
    $Output += "-----------------------------------------------------"
    $Output += " ROUTES"
    $Output += "-----------------------------------------------------"
    $Output += (route print | Out-String)

    $Output += ""
    $Output += "-----------------------------------------------------"
    $Output += " NETSTAT"
    $Output += "-----------------------------------------------------"
    $Output += (netstat -ano | Out-String)

    $Output += ""
    $Output += "-----------------------------------------------------"
    $Output += " ARP"
    $Output += "-----------------------------------------------------"
    $Output += (arp -a | Out-String)

    $Output += ""
    $Output += "-----------------------------------------------------"
    $Output += " WLAN"
    $Output += "-----------------------------------------------------"
    $Output += (netsh wlan show interfaces | Out-String)

    $Output += ""
    $Output += "-----------------------------------------------------"
    $Output += " TRACE INTERFACES"
    $Output += "-----------------------------------------------------"
    $Output += (netsh trace show interfaces | Out-String)

    $Output |
        Out-File `
            $File `
            -Encoding UTF8

    Invoke-Item $File

    Pause-Tool

}

#------------------------------------------------------------------------------
# Main Menu Loop
#------------------------------------------------------------------------------

$ExitProgram = $false

while(-not $ExitProgram)
{

    Show-MainMenu

    $Choice = Get-MenuSelection

    switch($Choice)
    {
        1
        {
            New-HTMLReport
        }

        2
        {
            Export-RawDiagnostics
        }

        3
        {
            Show-ComputerInformation
        }

        4
        {
            Show-NetworkInterfaces
        }

        5
        {
            Show-IPConfiguration
        }

        6
        {
            Show-DNSInformation
        }

        7
        {
            Show-GatewayInformation
        }

        8
        {
            Show-RoutingTable
        }

        9
        {
            Show-ArpTable
        }

        10
        {
            Show-Netstat
        }

        11
        {
            Show-WirelessInformation
        }
        12
        {
            Show-WirelessProfiles
        }

        13
        {
            Show-TraceInterfaces
        }

        14
        {
            Show-TraceScenarios
        }

        15
        {
            Show-InternetTests
        }

        16
        {
            Show-Ping
        }

        17
        {
            Show-ContinuousPing
        }

        18
        {
            Show-Traceroute
        }

        19
        {
            Show-NSLookup
        }

        20
        {
            Invoke-FlushDNS
        }

        21
        {
            Invoke-ReleaseRenew
        }

        22
        {
            Invoke-ResetWinsock
        }

        23
        {
            Invoke-ResetTCPIP
        }

        24
        {
            Invoke-RestartNetworkAdapters
        }

        25
        {
            Show-FirewallStatus
        }

        26
        {
            Show-DefenderStatus
        }

        27
        {
            Show-WindowsUpdates
        }

        28
        {
            Clear-Host

            Write-Header "Running Services"

            Get-Service |
                Sort-Object Status,DisplayName |
                Format-Table `
                    Status,
                    DisplayName,
                    Name `
                    -AutoSize

            Pause-Tool
        }

        29
        {
            Open-NetworkConnections
        }

        30
        {
            Open-DeviceManager
        }

        31
        {
            Open-ControlPanel
        }

        32
        {
            Open-EventViewer
        }

        33
        {
            Start-NetworkTrace

            Pause-Tool
        }

        34
        {
            Stop-NetworkTrace

            Pause-Tool
        }

        35
        {
            $ExitProgram = $true
        }

        Default
        {
            Write-Host ""

            Write-Host "Invalid selection." `
                -ForegroundColor Red

            Pause-Tool
        }

    }

}

#------------------------------------------------------------------------------
# Shutdown
#------------------------------------------------------------------------------

try
{
    Stop-SessionLog
}
catch
{
}

try
{
    Stop-NetworkDiagTranscript
}
catch
{
}

Write-Info "============================================================="
Write-Info "HurkTech.NetworkDiag Closed"
Write-Info "============================================================="

Clear-Host

Write-Host ""
Write-Host "==============================================================" -ForegroundColor Cyan
Write-Host "              Thank you for using" -ForegroundColor White
Write-Host "             HurkTech.NetworkDiag" -ForegroundColor Green
Write-Host ""
Write-Host "                    Version $($script:Version)" -ForegroundColor Yellow
Write-Host "==============================================================" -ForegroundColor Cyan
Write-Host ""

$Elapsed = Get-ExecutionTime

Write-Host ("Execution Time : {0:hh\:mm\:ss}" -f $Elapsed)
Write-Host ("Reports Folder : " + $script:ReportsPath)
Write-Host ("Logs Folder    : " + $script:LogsPath)

Write-Host ""
Write-Host "Goodbye!" -ForegroundColor Green
Write-Host ""

Start-Sleep -Seconds 2

#------------------------------------------------------------------------------
# End of File
#------------------------------------------------------------------------------