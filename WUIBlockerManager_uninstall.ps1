# uninstall.ps1 - WUI Blocker Manager Uninstaller (Console Only, No Windows Forms)
$ErrorActionPreference = "Stop"

$ScriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }

function Pause-Exit {
    param([int]$Code = 0)
    Write-Host ""
    Read-Host "Press Enter to exit"
    exit $Code
}

# 1. Ensure Administrator Privileges
$Principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $Principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "Requesting Administrator privileges..." -ForegroundColor Yellow
    try {
        Start-Process -FilePath "powershell.exe" `
            -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" `
            -Verb RunAs
        exit 0
    }
    catch {
        Write-Host "ERROR: Administrator privileges are required to uninstall WUI Blocker Manager." -ForegroundColor Red
        Pause-Exit 1
    }
}

# 2. Main Uninstallation Routine
try {
    $InstallDir = "C:\Program Files (x86)\WUI Blocker Manager"

    Clear-Host
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host "            WUI Blocker Manager - Uninstaller               " -ForegroundColor Cyan
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host ""

    # Step 1: Remove installed files and folder
    Write-Host "[1/4] Removing '$InstallDir'..." -ForegroundColor Yellow
    if (Test-Path $InstallDir) {
        $AllItems = Get-ChildItem -Path $InstallDir -Recurse -Force -ErrorAction SilentlyContinue
        $Total = ($AllItems | Measure-Object).Count
        $Count = 0

        # Remove files first for visual progress, then remove the directory tree
        foreach ($Item in ($AllItems | Where-Object { -not $_.PSIsContainer })) {
            $Count++
            $Pct = if ($Total -gt 0) { [int](($Count / $Total) * 100) } else { 100 }
            Write-Progress -Activity "Uninstalling WUI Blocker Manager" -Status "Removing $($Item.Name)" -PercentComplete $Pct
            Remove-Item -Path $Item.FullName -Force -ErrorAction SilentlyContinue
        }

        Write-Progress -Activity "Uninstalling WUI Blocker Manager" -Completed
        Remove-Item -Path $InstallDir -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host "      OK: Folder removed." -ForegroundColor Green
    } else {
        Write-Host "      Folder not found (already removed)." -ForegroundColor DarkYellow
    }

    # Step 2: Restore Windows Update visibility in Settings
    Write-Host "[2/4] Restoring Windows Update in Settings..." -ForegroundColor Yellow
    $ExplorerPolicyPath = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer"
    if (Test-Path $ExplorerPolicyPath) {
        Remove-ItemProperty -Path $ExplorerPolicyPath -Name "SettingsPageVisibility" -ErrorAction SilentlyContinue
    }
    Write-Host "      OK: Windows Update Settings page restored." -ForegroundColor Green

    # Step 3: Remove Windows Update block policy registry keys
    Write-Host "[3/4] Removing Windows Update block policies..." -ForegroundColor Yellow
    $WuPolicyPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate"
    if (Test-Path $WuPolicyPath) {
        Remove-Item -Path $WuPolicyPath -Recurse -Force -ErrorAction SilentlyContinue
    }
    Write-Host "      OK: Policy keys cleared." -ForegroundColor Green

    # Step 4: Re-enable Windows Update services and scheduled tasks
    Write-Host "[4/4] Re-enabling Windows Update services and tasks..." -ForegroundColor Yellow
    $ServiceDefaults = @{
        "wuauserv"     = 3   # Manual
        "UsoSvc"       = 2   # Automatic
        "DoSvc"        = 2   # Automatic
        "WaaSMedicSvc" = 3   # Manual
    }

    foreach ($Svc in $ServiceDefaults.Keys) {
        try {
            $SvcRegPath = "HKLM:\SYSTEM\CurrentControlSet\Services\$Svc"
            if (Test-Path $SvcRegPath) {
                Set-ItemProperty -Path $SvcRegPath -Name "Start" -Value $ServiceDefaults[$Svc] -Type DWord -ErrorAction SilentlyContinue
            }
        } catch {}
    }

    foreach ($TaskPath in @("\Microsoft\Windows\WindowsUpdate\", "\Microsoft\Windows\UpdateOrchestrator\")) {
        Get-ScheduledTask -TaskPath $TaskPath -ErrorAction SilentlyContinue | ForEach-Object {
            Enable-ScheduledTask -InputObject $_ -ErrorAction SilentlyContinue | Out-Null
        }
    }

    try {
        Start-Service -Name "wuauserv" -ErrorAction SilentlyContinue
    } catch {}

    Write-Host "      OK: Services and scheduled tasks restored." -ForegroundColor Green

    Write-Host ""
    Write-Host "============================================================" -ForegroundColor Green
    Write-Host "     WUI Blocker Manager uninstalled successfully!          " -ForegroundColor Green
    Write-Host "============================================================" -ForegroundColor Green
    Write-Host "Windows Update has been restored to Settings." -ForegroundColor White
    Write-Host ""

    # Open Files\Thankyouuninstall.html
    $ThankYouUninstall = Join-Path (Join-Path $ScriptDir "Files") "Thankyouuninstall.html"
    if (Test-Path $ThankYouUninstall) {
        Write-Host "Opening Files\Thankyouuninstall.html..." -ForegroundColor Cyan
        Start-Process -FilePath $ThankYouUninstall
    } else {
        Write-Host "Warning: Files\Thankyouuninstall.html not found." -ForegroundColor Yellow
    }

    # Restart PC after user acknowledgment
    Write-Host ""
    Write-Host "A restart is required to restore Windows Update completely." -ForegroundColor Yellow
    $Choice = Read-Host "Press Enter to restart your PC now (or type N to restart later)"
    if ($Choice -ne "N" -and $Choice -ne "n") {
        Write-Host "Restarting PC..." -ForegroundColor Cyan
        Restart-Computer -Force
    } else {
        Pause-Exit 0
    }
}
catch {
    Write-Host ""
    Write-Host "UNINSTALLATION ERROR: $($_.Exception.Message)" -ForegroundColor Red
    Pause-Exit 1
}