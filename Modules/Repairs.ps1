# =============================================================================
# HurkTech.NetworkDiag
# File      : Repairs.ps1
# Version   : 1.00
# Developer : Mat Banke
# =============================================================================

function Invoke-FlushDNS {

    Write-Info "Flushing DNS cache..."

    Clear-Host
    Write-Header "Flush DNS Cache"

    ipconfig /flushdns

    Write-SuccessLog "DNS cache flushed."

    Pause-Tool

}

function Invoke-ReleaseRenew {

    Write-Info "Releasing DHCP lease..."

    Clear-Host
    Write-Header "Release / Renew DHCP"

    Write-Host ""
    Write-Host "Releasing IP Address..."
    ipconfig /release

    Write-Host ""
    Write-Host "Renewing IP Address..."
    ipconfig /renew

    Write-SuccessLog "DHCP lease renewed."

    Pause-Tool

}

function Invoke-ResetWinsock {

    Write-Info "Resetting Winsock..."

    Clear-Host
    Write-Header "Reset Winsock"

    netsh winsock reset

    Write-Host ""
    Write-Host "A reboot is required." -ForegroundColor Yellow

    Write-SuccessLog "Winsock reset completed."

    Pause-Tool

}

function Invoke-ResetTCPIP {

    Write-Info "Resetting TCP/IP..."

    Clear-Host
    Write-Header "Reset TCP/IP"

    netsh int ip reset

    Write-Host ""
    Write-Host "A reboot is required." -ForegroundColor Yellow

    Write-SuccessLog "TCP/IP reset completed."

    Pause-Tool

}

function Invoke-RestartNetworkAdapters {

    Clear-Host

    Write-Header "Restart Network Adapter"

    $Adapters = Get-NetAdapter |
        Where-Object Status -eq "Up"

    if($Adapters.Count -eq 0)
    {
        Write-Host "No active adapters found." -ForegroundColor Yellow
        Pause-Tool
        return
    }

    $Index = 1

    foreach($Adapter in $Adapters)
    {
        Write-Host ("{0}. {1}" -f $Index,$Adapter.Name)
        $Index++
    }

    Write-Host ""

    $Choice = Read-Host "Select adapter"

    if($Choice -notmatch '^\d+$')
    {
        return
    }

    $Selected = $Adapters[[int]$Choice-1]

    if($null -eq $Selected)
    {
        return
    }

    Disable-NetAdapter `
        -Name $Selected.Name `
        -Confirm:$false

    Start-Sleep -Seconds 3

    Enable-NetAdapter `
        -Name $Selected.Name `
        -Confirm:$false

    Write-SuccessLog "Restarted adapter $($Selected.Name)"

    Write-Host ""
    Write-Host "Adapter restarted successfully." -ForegroundColor Green

    Pause-Tool

}

function Invoke-ClearARP {

    Clear-Host

    Write-Header "Clear ARP Cache"

    netsh interface ip delete arpcache

    Write-SuccessLog "ARP cache cleared."

    Pause-Tool

}

function Invoke-ResetFirewall {

    Clear-Host

    Write-Header "Reset Windows Firewall"

    netsh advfirewall reset

    Write-SuccessLog "Firewall reset."

    Pause-Tool

}

function Invoke-NetworkReset {

    Clear-Host

    Write-Header "Complete Network Reset"

    Write-Host ""
    Write-Host "This will:"
    Write-Host " - Flush DNS"
    Write-Host " - Reset Winsock"
    Write-Host " - Reset TCP/IP"
    Write-Host ""

    $Confirm = Read-Host "Continue? (Y/N)"

    if($Confirm.ToUpper() -ne "Y")
    {
        return
    }

    ipconfig /flushdns

    netsh winsock reset

    netsh int ip reset

    Write-SuccessLog "Complete network reset completed."

    Write-Host ""
    Write-Host "A reboot is recommended." -ForegroundColor Yellow

    Pause-Tool

}

function Show-RepairMenu {

    Clear-Host

    Write-Header "Repair Tools"

    Write-Host "1  Flush DNS"
    Write-Host "2  Release / Renew DHCP"
    Write-Host "3  Reset Winsock"
    Write-Host "4  Reset TCP/IP"
    Write-Host "5  Restart Network Adapter"
    Write-Host "6  Clear ARP Cache"
    Write-Host "7  Reset Windows Firewall"
    Write-Host "8  Complete Network Reset"
    Write-Host "9  Back"
    Write-Host ""

    $Choice = Read-Host "Select"

    switch($Choice)
    {
        "1" { Invoke-FlushDNS }
        "2" { Invoke-ReleaseRenew }
        "3" { Invoke-ResetWinsock }
        "4" { Invoke-ResetTCPIP }
        "5" { Invoke-RestartNetworkAdapters }
        "6" { Invoke-ClearARP }
        "7" { Invoke-ResetFirewall }
        "8" { Invoke-NetworkReset }
    }

}

Write-Info "Repairs module loaded."