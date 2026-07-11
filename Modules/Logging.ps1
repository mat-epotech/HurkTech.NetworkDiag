# =============================================================================
# HurkTech.NetworkDiag
# File      : Logging.ps1
# Version   : 1.00
# Developer : Mat Banke
# =============================================================================

#region Configuration

$script:LogLevel = "INFO"

#endregion

#region Private

function Get-LogFile {

    if (!(Test-Path $script:LogsPath))
    {
        New-Item -ItemType Directory -Path $script:LogsPath -Force | Out-Null
    }

    Join-Path $script:LogsPath ("NetworkDiag_" + (Get-Date -Format "yyyyMMdd") + ".log")

}

function Write-LogEntry {

    param(
        [string]$Level,
        [string]$Message
    )

    $Line = "{0} [{1}] {2}" -f `
        (Get-Date -Format "yyyy-MM-dd HH:mm:ss"),
        $Level.ToUpper(),
        $Message

    Add-Content -Path (Get-LogFile) -Value $Line

}

#endregion

#region Public Logging

function Write-Info {

    param([string]$Message)

    Write-LogEntry "INFO" $Message

}

function Write-WarningLog {

    param([string]$Message)

    Write-LogEntry "WARNING" $Message

}

function Write-ErrorLog {

    param([string]$Message)

    Write-LogEntry "ERROR" $Message

}

function Write-SuccessLog {

    param([string]$Message)

    Write-LogEntry "SUCCESS" $Message

}

#endregion

#region Transcript

function Start-NetworkDiagTranscript {

    $File = Join-Path `
        $script:LogsPath `
        ("Transcript_" + (Get-Date -Format "yyyyMMdd_HHmmss") + ".txt")

    try {

        Start-Transcript `
            -Path $File `
            -Append `
            -ErrorAction Stop | Out-Null

        Write-SuccessLog "Transcript started."

    }
    catch {

        Write-ErrorLog $_.Exception.Message

    }

}

function Stop-NetworkDiagTranscript {

    try {

        Stop-Transcript | Out-Null

        Write-SuccessLog "Transcript stopped."

    }
    catch {

    }

}

#endregion

#region Session

function Start-SessionLog {

    Write-Info  ("=" * 70)
    Write-Info  "Session Started"
    Write-Info  ("Computer : " + $env:COMPUTERNAME)
    Write-Info  ("User     : " + $env:USERNAME)
    Write-Info  ("Version  : " + $script:Version)
    Write-Info  ("PowerShell : " + $PSVersionTable.PSVersion)
    Write-Info  ("=" * 70)

}

function Stop-SessionLog {

    $Elapsed = Get-ExecutionTime

    Write-Info ""
    Write-Info ("Elapsed : {0:hh\:mm\:ss}" -f $Elapsed)
    Write-Info "Session Ended"
    Write-Info ("=" * 70)

}

#endregion

#region Exceptions

function Write-Exception {

    param(
        [System.Exception]$Exception
    )

    Write-ErrorLog "Exception"

    Write-ErrorLog ("Message : " + $Exception.Message)

    if ($Exception.InnerException)
    {
        Write-ErrorLog ("Inner   : " + $Exception.InnerException.Message)
    }

    Write-ErrorLog ("Type    : " + $Exception.GetType().FullName)

}

#endregion

#region Cleanup

function Remove-OldLogs {

    param(
        [int]$Days = 30
    )

    if (!(Test-Path $script:LogsPath))
    {
        return
    }

    Get-ChildItem `
        -Path $script:LogsPath `
        -Filter *.log `
        -File |
    Where-Object {

        $_.LastWriteTime -lt (Get-Date).AddDays(-$Days)

    } |
    Remove-Item -Force -ErrorAction SilentlyContinue

}

#endregion

#region Startup

Remove-OldLogs

Start-SessionLog

Write-Info "Logging module loaded."

#endregion