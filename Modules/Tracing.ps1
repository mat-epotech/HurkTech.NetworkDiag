# =============================================================================
# HurkTech.NetworkDiag
# File      : Tracing.ps1
# Version   : 1.00
# Developer : Mat Banke
# =============================================================================

$script:TraceOutputFolder = Join-Path $script:ReportsPath "Traces"

if (!(Test-Path $script:TraceOutputFolder))
{
    New-Item -ItemType Directory -Path $script:TraceOutputFolder -Force | Out-Null
}

function Get-TraceInterfaces {

    Write-Info "Listing trace interfaces..."

    Invoke-ConsoleCommand "netsh trace show interfaces"

}

function Get-TraceScenarios {

    Write-Info "Listing trace scenarios..."

    Invoke-ConsoleCommand "netsh trace show scenarios"

}

function Start-NetworkTrace {

    param(

        [string]$Scenario = "InternetClient"

    )

    $TimeStamp = Get-Date -Format "yyyyMMdd_HHmmss"

    $TraceFile = Join-Path `
        $script:TraceOutputFolder `
        ("Trace_" + $TimeStamp + ".etl")

    Write-Info "Starting trace using scenario [$Scenario]"

    netsh trace start `
        scenario=$Scenario `
        capture=yes `
        report=yes `
        persistent=no `
        overwrite=yes `
        tracefile="$TraceFile"

    Write-Host ""
    Write-Host "Trace started." -ForegroundColor Green
    Write-Host ""
    Write-Host "Output File:"
    Write-Host $TraceFile -ForegroundColor Yellow

}

function Stop-NetworkTrace {

    Write-Info "Stopping network trace..."

    netsh trace stop

    Write-Host ""
    Write-Host "Trace stopped." -ForegroundColor Green

}

function Show-TraceInterfaces {

    Clear-Host

    Write-Header "Trace Interfaces"

    Write-Host (Get-TraceInterfaces)

    Pause-Tool

}

function Show-TraceScenarios {

    Clear-Host

    Write-Header "Trace Scenarios"

    Write-Host (Get-TraceScenarios)

    Pause-Tool

}

function Show-TraceMenu {

    Clear-Host

    Write-Header "Network Tracing"

    Write-Host "1  Show Trace Interfaces"
    Write-Host "2  Show Trace Scenarios"
    Write-Host "3  Start InternetClient Trace"
    Write-Host "4  Start LAN Trace"
    Write-Host "5  Start WLAN Trace"
    Write-Host "6  Start VPN Trace"
    Write-Host "7  Stop Current Trace"
    Write-Host "8  Open Trace Folder"
    Write-Host "9  Back"
    Write-Host ""

    $Choice = Read-Host "Select"

    switch($Choice)
    {
        "1"
        {
            Show-TraceInterfaces
        }

        "2"
        {
            Show-TraceScenarios
        }

        "3"
        {
            Start-NetworkTrace "InternetClient"
            Pause-Tool
        }

        "4"
        {
            Start-NetworkTrace "LAN"
            Pause-Tool
        }

        "5"
        {
            Start-NetworkTrace "WLAN"
            Pause-Tool
        }

        "6"
        {
            Start-NetworkTrace "VPN"
            Pause-Tool
        }

        "7"
        {
            Stop-NetworkTrace
            Pause-Tool
        }

        "8"
        {
            Invoke-Item $script:TraceOutputFolder
        }

        Default
        {
            return
        }
    }

}

function Get-TraceSummary {

    $Running = $false

    $Status = Invoke-ConsoleCommand "netsh trace show status"

    if($Status -match "Running")
    {
        $Running = $true
    }

    [PSCustomObject]@{

        Running = $Running

        TraceFolder = $script:TraceOutputFolder

        TraceFiles = (
            Get-ChildItem `
                $script:TraceOutputFolder `
                -Filter *.etl `
                -ErrorAction SilentlyContinue
        ).Count

    }

}

Write-Info "Tracing module loaded."