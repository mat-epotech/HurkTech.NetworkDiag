# =============================================================================
# HurkTech.NetworkDiag
# File      : Computer.ps1
# Version   : 1.00
# Developer : Mat Banke
# =============================================================================

function Get-ComputerInformation {

    Write-Info "Collecting computer information..."

    $OS   = Get-CimInstance Win32_OperatingSystem
    $BIOS = Get-CimInstance Win32_BIOS
    $CPU  = Get-CimInstance Win32_Processor
    $CS   = Get-CimInstance Win32_ComputerSystem

    $Boot = $OS.LastBootUpTime

    [PSCustomObject]@{

        ComputerName      = $env:COMPUTERNAME
        UserName          = $env:USERNAME
        Domain            = $env:USERDOMAIN

        Manufacturer      = $CS.Manufacturer
        Model             = $CS.Model

        OperatingSystem   = $OS.Caption
        Version           = $OS.Version
        Build             = $OS.BuildNumber
        Architecture      = $OS.OSArchitecture

        InstallDate       = $OS.InstallDate
        LastBoot          = $Boot
        Uptime            = (Get-Date) - $Boot

        BIOSManufacturer  = $BIOS.Manufacturer
        BIOSVersion       = ($BIOS.SMBIOSBIOSVersion -join ", ")
        BIOSReleaseDate   = $BIOS.ReleaseDate

        CPU               = $CPU.Name.Trim()
        Cores             = $CPU.NumberOfCores
        LogicalProcessors = $CPU.NumberOfLogicalProcessors
        MaxClockMHz       = $CPU.MaxClockSpeed

        TotalMemoryGB     = [Math]::Round($CS.TotalPhysicalMemory / 1GB,2)

    }

}

function Get-DiskInformation {

    Write-Info "Collecting disk information..."

    Get-CimInstance Win32_LogicalDisk |
        Where-Object {$_.DriveType -eq 3} |
        ForEach-Object {

            [PSCustomObject]@{

                Drive      = $_.DeviceID
                Label      = $_.VolumeName
                FileSystem = $_.FileSystem

                SizeGB     = [Math]::Round($_.Size / 1GB,2)

                FreeGB     = [Math]::Round($_.FreeSpace / 1GB,2)

                UsedGB     = [Math]::Round(($_.Size - $_.FreeSpace) / 1GB,2)

                PercentFree = if($_.Size -gt 0)
                {
                    [Math]::Round(($_.FreeSpace / $_.Size) * 100,1)
                }
                else
                {
                    0
                }

            }

        }

}

function Get-MemoryInformation {

    Write-Info "Collecting memory information..."

    $OS = Get-CimInstance Win32_OperatingSystem

    [PSCustomObject]@{

        TotalGB = [Math]::Round($OS.TotalVisibleMemorySize / 1MB,2)

        FreeGB = [Math]::Round($OS.FreePhysicalMemory / 1MB,2)

        UsedGB = [Math]::Round(
            ($OS.TotalVisibleMemorySize - $OS.FreePhysicalMemory) / 1MB,
            2
        )

    }

}

function Get-BIOSInformation {

    Get-CimInstance Win32_BIOS |
    Select-Object `
        Manufacturer,
        Name,
        SMBIOSBIOSVersion,
        SerialNumber,
        ReleaseDate

}

function Get-SystemSummary {

    $Computer = Get-ComputerInformation
    $Memory   = Get-MemoryInformation
    $Disks    = Get-DiskInformation

    [PSCustomObject]@{

        Computer = $Computer

        Memory   = $Memory

        Disks    = $Disks

    }

}

function Show-ComputerInformation {

    Clear-Host

    Write-Header "Computer Information"

    $Info = Get-ComputerInformation

    $Info | Format-List

    Write-Section "Memory"

    Get-MemoryInformation | Format-List

    Write-Section "Disks"

    Get-DiskInformation | Format-Table -AutoSize

    Pause-Tool

}

Write-Info "Computer module loaded."