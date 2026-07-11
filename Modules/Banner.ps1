# =============================================================================
# HurkTech.NetworkDiag
# File      : Banner.ps1
# Version   : 1.00
# Developer : Mat Banke
# =============================================================================

function Show-Banner {

    Clear-Host

    $Width = 70

    Write-Host ("=" * $Width) -ForegroundColor Cyan
    Write-Host ""
    Write-Host "                 HurkTech.NetworkDiag" -ForegroundColor Green
    Write-Host "                     Version $($script:Version)" -ForegroundColor White
    Write-Host ""
    Write-Host ("=" * $Width) -ForegroundColor Cyan

    Write-Host ""
    Write-Host (" Computer : " + $env:COMPUTERNAME) -ForegroundColor Yellow
    Write-Host (" User     : " + $env:USERNAME) -ForegroundColor Yellow
    Write-Host (" Date     : " + (Get-Date -Format "dddd, MMMM dd, yyyy")) -ForegroundColor Yellow
    Write-Host (" Time     : " + (Get-Date -Format "hh:mm:ss tt")) -ForegroundColor Yellow

    if (Test-IsAdministrator)
    {
        Write-Host ""
        Write-Host " Status   : Running as Administrator" -ForegroundColor Green
    }
    else
    {
        Write-Host ""
        Write-Host " Status   : NOT Running as Administrator" -ForegroundColor Red
    }

    Write-Host ""
    Write-Host ("=" * $Width) -ForegroundColor Cyan
    Write-Host ""

}

function Show-MainMenu {

    Show-Banner

    Write-Host "+----------------------+ +----------------------+ +----------------------+ +----------------------+" -ForegroundColor DarkGray
    Write-Host "| REPORTS              | | NETWORK              | | CONNECTIVITY         | | REPAIRS             |" -ForegroundColor Cyan
    Write-Host "+----------------------+ +----------------------+ +----------------------+ +----------------------+" -ForegroundColor DarkGray

    $fmt = "|{0,-22}| |{1,-22}| |{2,-22}| |{3,-22}|"

    Write-Host ($fmt -f "1  HTML Report",      "3  Computer Info",      "15 Internet Test",    "20 Flush DNS")
    Write-Host ($fmt -f "2  Raw Report",       "4  Interfaces",         "16 Ping Host",        "21 Renew DHCP")
    Write-Host ($fmt -f "",                    "5  IP Config",          "17 Continuous Ping",  "22 Reset Winsock")
    Write-Host ($fmt -f "",                    "6  DNS Config",         "18 Trace Route",      "23 Reset TCP/IP")
    Write-Host ($fmt -f "",                    "7  Gateway Info",       "19 DNS Lookup",       "24 Restart Adapter")
    Write-Host ($fmt -f "",                    "8  Routing Table",      "",                    "")
    Write-Host ($fmt -f "",                    "9  ARP Cache",          "",                    "")
    Write-Host ($fmt -f "",                    "10 Active Connections", "",                    "")
    Write-Host ($fmt -f "",                    "11 Wireless Info",      "",                    "")
    Write-Host ($fmt -f "",                    "12 Wi-Fi Profiles",     "",                    "")
    Write-Host ($fmt -f "",                    "13 Trace Interfaces",   "",                    "")
    Write-Host ($fmt -f "",                    "14 Trace Scenarios",    "",                    "")

    Write-Host "+----------------------+ +----------------------+ +----------------------+ +----------------------+" -ForegroundColor DarkGray
    Write-Host ""

    Write-Host "+----------------------+ +----------------------+ +----------------------+ +----------------------+" -ForegroundColor DarkGray
    Write-Host "| WINDOWS              | | TOOLS               | | TRACING             | | EXIT                |" -ForegroundColor Cyan
    Write-Host "+----------------------+ +----------------------+ +----------------------+ +----------------------+" -ForegroundColor DarkGray

    Write-Host ($fmt -f "25 Firewall",         "29 Network Connections","33 Start Trace",      "35 Exit")
    Write-Host ($fmt -f "26 Defender",         "30 Device Manager",     "34 Stop Trace",       "")
    Write-Host ($fmt -f "27 Windows Update",   "31 Control Panel",      "",                    "")
    Write-Host ($fmt -f "28 Services",         "32 Event Viewer",       "",                    "")

    Write-Host "+----------------------+ +----------------------+ +----------------------+ +----------------------+" -ForegroundColor DarkGray
    Write-Host ""
}

function Get-MenuSelection {

    do {

        $Selection = Read-Host "Select an option"

        if ($Selection -match '^\d+$')
        {
            return [int]$Selection
        }

        Write-Host ""
        Write-Host "Invalid selection." -ForegroundColor Red

    } while ($true)

}

Write-Log "Banner module loaded."