# =============================================================================
# HurkTech.NetworkDiag
# File      : Utilities.ps1
# Version   : 1.00
# Developer : Mat Banke
# =============================================================================

#region Global Variables

if (-not $script:AppRoot) {
    $script:AppRoot = Split-Path $PSScriptRoot -Parent
}

$script:Version      = "1.00"
$script:ReportsPath  = Join-Path $script:AppRoot "Reports"
$script:LogsPath     = Join-Path $script:AppRoot "Logs"
$script:AssetsPath   = Join-Path $script:AppRoot "Assets"

#endregion

#region Folder Creation

function Initialize-Folders {

    foreach ($Folder in @(
        $script:ReportsPath,
        $script:LogsPath,
        $script:AssetsPath
    ))
    {
        if (!(Test-Path $Folder))
        {
            New-Item -ItemType Directory -Path $Folder -Force | Out-Null
        }
    }

}

#endregion

#region Date/Time

function Get-TimeStamp {

    return (Get-Date -Format "yyyy-MM-dd HH:mm:ss")

}

function Get-FileTimeStamp {

    return (Get-Date -Format "yyyyMMdd_HHmmss")

}

#endregion

#region Logging

function Write-Log {

    param(
        [string]$Message,
        [string]$Level = "INFO"
    )

    Initialize-Folders

    $LogFile = Join-Path $script:LogsPath ("NetworkDiag_" + (Get-Date -Format "yyyyMMdd") + ".log")

    $Line = "[{0}] [{1}] {2}" -f (Get-TimeStamp),$Level.ToUpper(),$Message

    Add-Content -Path $LogFile -Value $Line

}

#endregion

#region Screen Helpers

function Pause-Tool {

    Write-Host ""
    Read-Host "Press ENTER to continue"

}

function Clear-Tool {

    Clear-Host

}

#endregion

#region Administrator

function Test-IsAdministrator {

    $Identity = [Security.Principal.WindowsIdentity]::GetCurrent()

    $Principal = New-Object Security.Principal.WindowsPrincipal($Identity)

    return $Principal.IsInRole(
        [Security.Principal.WindowsBuiltInRole]::Administrator
    )

}

#endregion

#region Command Helpers

function Invoke-ConsoleCommand {

    param(
        [Parameter(Mandatory)]
        [string]$Command
    )

    try {

        $Output = cmd.exe /c $Command 2>&1

        return ($Output | Out-String)

    }

    catch {

        return $_.Exception.Message

    }

}

#endregion

#region Formatting

function Write-Header {

    param(
        [string]$Title
    )

    Write-Host ""
    Write-Host ("=" * 70) -ForegroundColor Cyan
    Write-Host ("  " + $Title) -ForegroundColor Green
    Write-Host ("=" * 70) -ForegroundColor Cyan
    Write-Host ""

}

function Write-Section {

    param(
        [string]$Title
    )

    Write-Host ""
    Write-Host ("-" * 60) -ForegroundColor DarkCyan
    Write-Host (" " + $Title) -ForegroundColor Yellow
    Write-Host ("-" * 60) -ForegroundColor DarkCyan

}

#endregion

#region HTML Encoding

function Convert-ToHtmlSafe {

    param(
        [string]$Text
    )

    if ($null -eq $Text)
    {
        return ""
    }

    $Text = $Text.Replace("&","&amp;")
    $Text = $Text.Replace("<","&lt;")
    $Text = $Text.Replace(">","&gt;")

    return $Text

}

#endregion

#region Ping

function Test-HostPing {

    param(
        [string]$HostName
    )

    try {

        $Ping = Test-Connection -ComputerName $HostName -Count 1 -Quiet -ErrorAction Stop

        return $Ping

    }

    catch {

        return $false

    }

}

#endregion

#region Divider

function Write-Divider {

    Write-Host ("-" * 70) -ForegroundColor DarkGray

}

#endregion

#region Execution Timer

$script:ExecutionStart = Get-Date

function Get-ExecutionTime {

    return ((Get-Date) - $script:ExecutionStart)

}

#endregion

#region Environment

function Get-EnvironmentSummary {

    [PSCustomObject]@{

        ComputerName = $env:COMPUTERNAME

        UserName     = $env:USERNAME

        Domain       = $env:USERDOMAIN

        PowerShell   = $PSVersionTable.PSVersion.ToString()

        Windows      = (Get-CimInstance Win32_OperatingSystem).Caption

        Version      = $script:Version

    }

}

#endregion

#region Report Filename

function New-ReportFileName {

    $Stamp = Get-FileTimeStamp

    return Join-Path $script:ReportsPath ("NetworkReport_" + $Stamp + ".html")

}

#endregion

#region Initialization

Initialize-Folders

Write-Log "Utilities module loaded."

#endregion