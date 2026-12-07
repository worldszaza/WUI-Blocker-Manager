# install.ps1 - WUI Blocker Manager Installer (Console Only, No Windows Forms)
$ErrorActionPreference = "Stop"

$ScriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
$CertFile  = Join-Path $ScriptDir "WUIBlockerManager_certificate.cer"

function Pause-Exit {
    param([int]$Code = 0)
    Write-Host ""
    Read-Host "Press Enter to exit"
    exit $Code
}

# 1. Verify Certificate Installation in Local Machine -> Trusted Root Certification Authorities
Clear-Host
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "            WUI Blocker Manager - Installer                 " -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

if (-not (Test-Path $CertFile)) {
    Write-Host "ERROR: Certificate file 'WUIBlockerManager_certificate.cer' was not found." -ForegroundColor Red
    Write-Host "Please run create.ps1 first to generate WUIBlockerManager_certificate.cer." -ForegroundColor Yellow
    Pause-Exit 1
}

try {
    $CertObj = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2($CertFile)
    $InstalledCert = Get-ChildItem -Path "Cert:\LocalMachine\Root" -ErrorAction SilentlyContinue |
                     Where-Object { $_.Thumbprint -eq $CertObj.Thumbprint }
}
catch {
    $InstalledCert = $null
}

if (-not $InstalledCert) {
    Write-Host "ERROR: You can't install without installing the certificate." -ForegroundColor Red
    Write-Host ""
    Write-Host "Please follow these exact steps:" -ForegroundColor Yellow
    Write-Host "  1. Click the file 'WUIBlockerManager_certificate.cer'." -ForegroundColor White
    Write-Host "  2. Click 'Install Certificate'." -ForegroundColor White
    Write-Host "  3. Choose 'Local Machine' and click Next." -ForegroundColor White
    Write-Host "  4. Choose 'Place all certificates in the following store'." -ForegroundColor White
    Write-Host "  5. Select 'Trusted Root Certification Authorities' and press OK." -ForegroundColor White
    Write-Host "  6. Click Next, and keep pressing Next and OK until finished." -ForegroundColor White
    Write-Host ""
    Write-Host "After installing the certificate, run install.ps1 again." -ForegroundColor Cyan
    Pause-Exit 1
}

# 2. Ensure Administrator Privileges (without force closing on error)
$Principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $Principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "Certificate verified. Requesting Administrator privileges..." -ForegroundColor Yellow
    try {
        Start-Process -FilePath "powershell.exe" `
            -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" `
            -Verb RunAs
        exit 0
    }
    catch {
        Write-Host "ERROR: Administrator privileges are required to install WUI Blocker Manager." -ForegroundColor Red
        Pause-Exit 1
    }
}

# 3. Main Installation Routine
try {
    $InstallDir = "C:\Program Files (x86)\WUI Blocker Manager"
    $Csc32 = "C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe"
    $Csc64 = "C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
    $TempBuildDir = Join-Path $env:TEMP ("WUIBlockerBuild_" + [Guid]::NewGuid().ToString("N"))

    if (-not (Test-Path $Csc32)) { throw "Missing compiler: $Csc32" }
    if (-not (Test-Path $Csc64)) { throw "Missing compiler: $Csc64" }

    Write-Host "Certificate verified in Trusted Root Certification Authorities." -ForegroundColor Green
    Write-Host "Target directory: $InstallDir" -ForegroundColor Gray
    Write-Host "Building components and applying system policies. Please wait..." -ForegroundColor Yellow
    Write-Host ""

    New-Item -Path $InstallDir -ItemType Directory -Force | Out-Null
    New-Item -Path $TempBuildDir -ItemType Directory -Force | Out-Null

    function Build-ManagedBinary {
        param(
            [string]$OutPath,
            [string]$TargetType,   # exe or library
            [string]$Arch,         # x86 or x64
            [string]$ComponentName,
            [string]$Subsystem
        )

        $Compiler = if ($Arch -eq "x86") { $Csc32 } else { $Csc64 }
        $SafeClass = ($ComponentName -replace '[^a-zA-Z0-9]', '')
        $SafeNs    = ($Subsystem -replace '[^a-zA-Z0-9]', '')
        $TempCs    = Join-Path $TempBuildDir ("$SafeClass.cs")

        $EntryMethod = if ($TargetType -eq "exe") {
            "public static void Main(string[] args) { Console.WriteLine(`"WUI Blocker Manager :: $ComponentName [$Arch]`"); }"
        } else {
            "public static string GetComponentInfo() { return `"WUI Blocker Manager :: $ComponentName [$Arch]`"; }"
        }

        $SourceCode = @"
using System;
using System.Reflection;

[assembly: AssemblyTitle("$ComponentName")]
[assembly: AssemblyDescription("WUI Blocker Manager - $Subsystem Module")]
[assembly: AssemblyProduct("WUI Blocker Manager")]
[assembly: AssemblyCompany("WUI Blocker Manager")]
[assembly: AssemblyVersion("1.0.0.0")]
[assembly: AssemblyFileVersion("1.0.0.0")]

namespace WUIBlockerManager.$SafeNs
{
    public class $SafeClass
    {
        public static string Name { get { return "$ComponentName"; } }
        public static string Platform { get { return "$Arch"; } }
        $EntryMethod
    }
}
"@
        Set-Content -Path $TempCs -Value $SourceCode -Encoding UTF8
        $Output = & $Compiler /nologo /optimize+ "/target:$TargetType" "/platform:$Arch" "/out:$OutPath" "$TempCs" 2>&1
        Remove-Item -Path $TempCs -Force -ErrorAction SilentlyContinue
        if ($LASTEXITCODE -ne 0) {
            throw "Compilation failed for ${OutPath}: $Output"
        }
    }

    function Write-AuxFile {
        param(
            [string]$OutPath,
            [string]$Extension,
            [string]$ComponentName,
            [string]$Subsystem
        )

        $Guid = [Guid]::NewGuid().ToString().ToUpper()
        $Timestamp = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")

        switch ($Extension) {
            "xml" {
                $Content = @"
<?xml version="1.0" encoding="utf-8"?>
<WUIBlockerComponent id="$Guid">
  <Name>$ComponentName</Name>
  <Subsystem>$Subsystem</Subsystem>
  <InstalledAt>$Timestamp</InstalledAt>
  <PolicyState>WindowsUpdateDisabled</PolicyState>
</WUIBlockerComponent>
"@
                Set-Content -Path $OutPath -Value $Content -Encoding UTF8
            }
            "inf" {
                $Content = @"
[Version]
Signature="`$WINDOWS NT`$"
Class=System
Provider=%ProviderName%
DriverVer=01/01/2026,1.0.0.0
CatalogFile=$ComponentName.cat

[Strings]
ProviderName="WUI Blocker Manager"
ComponentDesc="$Subsystem - $ComponentName"
ComponentGuid="{$Guid}"
"@
                Set-Content -Path $OutPath -Value $Content -Encoding ASCII
            }
            "ini" {
                $Content = @"
[$ComponentName]
Subsystem=$Subsystem
Guid=$Guid
Enabled=1
BlockWindowsUpdate=1
HideSettingsPage=1
BlockShutdownUpdate=1
Timestamp=$Timestamp
"@
                Set-Content -Path $OutPath -Value $Content -Encoding ASCII
            }
            "reg" {
                $Content = @"
Windows Registry Editor Version 5.00

; WUI Blocker Manager Component: $ComponentName ($Subsystem)
[HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate]
"DisableWindowsUpdateAccess"=dword:00000001
"DoNotConnectToWindowsUpdateInternetLocations"=dword:00000001

[HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU]
"NoAutoUpdate"=dword:00000001
"AUOptions"=dword:00000001
"NoAUShutdownOption"=dword:00000001
"NoAUAsDefaultShutdownOption"=dword:00000001
"@
                Set-Content -Path $OutPath -Value $Content -Encoding Unicode
            }
            "cat" {
                $HeaderText = "WUIB-CAT-V1|$Subsystem|$ComponentName|$Guid|$Timestamp"
                $Bytes = [System.Text.Encoding]::UTF8.GetBytes($HeaderText)
                [System.IO.File]::WriteAllBytes($OutPath, $Bytes)
            }
        }
    }

    # Build a unique manifest of root files + 12 distinct subfolders (189 unique files total)
    $Tasks = New-Object System.Collections.Generic.List[PSObject]

    # Root folder files (all unique names across exe, dll, cat, xml, inf, ini, reg)
    $RootEntries = @(
        @{ Name="WUIBlockerManager";       Ext="exe"; Arch="x86" },
        @{ Name="WUIBlockerDaemon64";      Ext="exe"; Arch="x64" },
        @{ Name="WUIBlockerWatchdog";      Ext="exe"; Arch="x86" },
        @{ Name="WUIBlockerCore32";        Ext="dll"; Arch="x86" },
        @{ Name="WUIBlockerCore64";        Ext="dll"; Arch="x64" },
        @{ Name="WUIBlockerPolicyNet";     Ext="dll"; Arch="x64" },
        @{ Name="WUIBlockerRootSig";       Ext="cat"; Arch=""    },
        @{ Name="WUIBlockerIntegrity";     Ext="cat"; Arch=""    },
        @{ Name="WUIBlockerTrustCatalog";  Ext="cat"; Arch=""    },
        @{ Name="WUIBlockerManifest";      Ext="xml"; Arch=""    },
        @{ Name="WUIBlockerPolicyMap";     Ext="xml"; Arch=""    },
        @{ Name="WUIBlockerTopology";      Ext="xml"; Arch=""    },
        @{ Name="WUIBlockerInstall";       Ext="inf"; Arch=""    },
        @{ Name="WUIBlockerFilterDrv";     Ext="inf"; Arch=""    },
        @{ Name="WUIBlockerSvcDriver";     Ext="inf"; Arch=""    },
        @{ Name="WUIBlockerSettings";      Ext="ini"; Arch=""    },
        @{ Name="WUIBlockerPaths";         Ext="ini"; Arch=""    },
        @{ Name="WUIBlockerDefaults";      Ext="ini"; Arch=""    },
        @{ Name="WUIBlockerDisableWU";     Ext="reg"; Arch=""    },
        @{ Name="WUIBlockerHideSettings";  Ext="reg"; Arch=""    },
        @{ Name="WUIBlockerNoShutdownWU";  Ext="reg"; Arch=""    }
    )

    foreach ($Entry in $RootEntries) {
        $Tasks.Add([PSCustomObject]@{
            Folder = $InstallDir
            Sub    = "RootCore"
            Name   = $Entry.Name
            Ext    = $Entry.Ext
            Arch   = $Entry.Arch
        })
    }

    # 12 distinct subfolders, each with 14 uniquely named files covering all 7 extensions
    $Subsystems = @(
        @{ Folder="CoreEngine";        PrefixA="CoreEngAlpha";    PrefixB="CoreEngBeta"    },
        @{ Folder="UpdateShield";      PrefixA="UpdShieldGuard";  PrefixB="UpdShieldWall"  },
        @{ Folder="PolicyGuard";       PrefixA="PolGuardEnforce"; PrefixB="PolGuardAudit"  },
        @{ Folder="ServiceBlocker";    PrefixA="SvcBlockWua";     PrefixB="SvcBlockUso"    },
        @{ Folder="OrchestratorLock";  PrefixA="OrchLockGate";    PrefixB="OrchLockSeal"   },
        @{ Folder="SettingsCloak";     PrefixA="SetCloakHide";    PrefixB="SetCloakMask"   },
        @{ Folder="ShutdownSentinel";  PrefixA="ShutSentPre";     PrefixB="ShutSentPost"   },
        @{ Folder="CatalogStore";      PrefixA="CatStoreLocal";   PrefixB="CatStoreVerify" },
        @{ Folder="DriverManifests";   PrefixA="DrvManHook";      PrefixB="DrvManStub"     },
        @{ Folder="RegistryVault";     PrefixA="RegVaultBackup";  PrefixB="RegVaultRule"   },
        @{ Folder="RuntimeX86";        PrefixA="Rt86Loader";      PrefixB="Rt86Worker"     },
        @{ Folder="RuntimeX64";        PrefixA="Rt64Loader";      PrefixB="Rt64Worker"     }
    )

    foreach ($Sub in $Subsystems) {
        $SubPath = Join-Path $InstallDir $Sub.Folder
        New-Item -Path $SubPath -ItemType Directory -Force | Out-Null

        $SubItems = @(
            @{ Name="$($Sub.PrefixA)Host32";   Ext="exe"; Arch="x86" },
            @{ Name="$($Sub.PrefixB)Host64";   Ext="exe"; Arch="x64" },
            @{ Name="$($Sub.PrefixA)Lib32";    Ext="dll"; Arch="x86" },
            @{ Name="$($Sub.PrefixB)Lib64";    Ext="dll"; Arch="x64" },
            @{ Name="$($Sub.PrefixA)Catalog";  Ext="cat"; Arch=""    },
            @{ Name="$($Sub.PrefixB)Signed";   Ext="cat"; Arch=""    },
            @{ Name="$($Sub.PrefixA)Schema";   Ext="xml"; Arch=""    },
            @{ Name="$($Sub.PrefixB)Config";   Ext="xml"; Arch=""    },
            @{ Name="$($Sub.PrefixA)Setup";    Ext="inf"; Arch=""    },
            @{ Name="$($Sub.PrefixB)Driver";   Ext="inf"; Arch=""    },
            @{ Name="$($Sub.PrefixA)Params";   Ext="ini"; Arch=""    },
            @{ Name="$($Sub.PrefixB)Profile";  Ext="ini"; Arch=""    },
            @{ Name="$($Sub.PrefixA)Policy";   Ext="reg"; Arch=""    },
            @{ Name="$($Sub.PrefixB)Override"; Ext="reg"; Arch=""    }
        )

        foreach ($Item in $SubItems) {
            $Tasks.Add([PSCustomObject]@{
                Folder = $SubPath
                Sub    = $Sub.Folder
                Name   = $Item.Name
                Ext    = $Item.Ext
                Arch   = $Item.Arch
            })
        }
    }

    # Execute all file builds with live console progress
    $Total = $Tasks.Count
    $Current = 0

    foreach ($Task in $Tasks) {
        $Current++
        $Percent = [int](($Current / $Total) * 100)
        $FileName = "$($Task.Name).$($Task.Ext)"
        $FullPath = Join-Path $Task.Folder $FileName

        Write-Progress `
            -Activity "Installing WUI Blocker Manager ($Current / $Total)" `
            -Status "Creating $($Task.Sub)\$FileName" `
            -PercentComplete $Percent

        Write-Host ("[{0,3}%] Building {1}\{2}" -f $Percent, $Task.Sub, $FileName) -ForegroundColor DarkGray

        if ($Task.Ext -eq "exe") {
            Build-ManagedBinary -OutPath $FullPath -TargetType "exe" -Arch $Task.Arch -ComponentName $Task.Name -Subsystem $Task.Sub
        }
        elseif ($Task.Ext -eq "dll") {
            Build-ManagedBinary -OutPath $FullPath -TargetType "library" -Arch $Task.Arch -ComponentName $Task.Name -Subsystem $Task.Sub
        }
        else {
            Write-AuxFile -OutPath $FullPath -Extension $Task.Ext -ComponentName $Task.Name -Subsystem $Task.Sub
        }
    }

    Write-Progress -Activity "Installing WUI Blocker Manager" -Completed
    Remove-Item -Path $TempBuildDir -Recurse -Force -ErrorAction SilentlyContinue

    # 4. Disable Windows Update Services, Scheduled Tasks, Shutdown Updates & Hide from Settings
    Write-Host ""
    Write-Host "Applying Windows Update block policies..." -ForegroundColor Yellow

    # Stop and disable Windows Update services
    $ServicesToDisable = @("wuauserv", "UsoSvc", "DoSvc", "WaaSMedicSvc")
    foreach ($Svc in $ServicesToDisable) {
        try {
            Stop-Service -Name $Svc -Force -ErrorAction SilentlyContinue
        } catch {}
        try {
            $SvcRegPath = "HKLM:\SYSTEM\CurrentControlSet\Services\$Svc"
            if (Test-Path $SvcRegPath) {
                Set-ItemProperty -Path $SvcRegPath -Name "Start" -Value 4 -Type DWord -ErrorAction SilentlyContinue
            }
        } catch {}
    }

    # Apply Windows Update Group Policy registry keys (blocks updates & shutdown/restart update prompts)
    $WuPolicyPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate"
    $WuAuPath     = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU"
    New-Item -Path $WuPolicyPath -Force | Out-Null
    New-Item -Path $WuAuPath -Force | Out-Null

    Set-ItemProperty -Path $WuPolicyPath -Name "DisableWindowsUpdateAccess" -Value 1 -Type DWord
    Set-ItemProperty -Path $WuPolicyPath -Name "DoNotConnectToWindowsUpdateInternetLocations" -Value 1 -Type DWord
    Set-ItemProperty -Path $WuPolicyPath -Name "SetDisableUXWUAccess" -Value 1 -Type DWord
    Set-ItemProperty -Path $WuPolicyPath -Name "WUServer" -Value "http://127.0.0.1" -Type String
    Set-ItemProperty -Path $WuPolicyPath -Name "WUStatusServer" -Value "http://127.0.0.1" -Type String

    Set-ItemProperty -Path $WuAuPath -Name "NoAutoUpdate" -Value 1 -Type DWord
    Set-ItemProperty -Path $WuAuPath -Name "AUOptions" -Value 1 -Type DWord
    Set-ItemProperty -Path $WuAuPath -Name "NoAutoRebootWithLoggedOnUsers" -Value 1 -Type DWord
    Set-ItemProperty -Path $WuAuPath -Name "UseWUServer" -Value 1 -Type DWord
    Set-ItemProperty -Path $WuAuPath -Name "NoAUShutdownOption" -Value 1 -Type DWord
    Set-ItemProperty -Path $WuAuPath -Name "NoAUAsDefaultShutdownOption" -Value 1 -Type DWord

    # Hide Windows Update page from Windows Settings
    $ExplorerPolicyPath = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer"
    New-Item -Path $ExplorerPolicyPath -Force | Out-Null
    Set-ItemProperty -Path $ExplorerPolicyPath -Name "SettingsPageVisibility" `
        -Value "hide:windowsupdate;windowsupdate-action;windowsupdate-options;windowsupdate-restartoptions;windowsupdate-history;windowsupdate-activehours;windowsupdate-optionalupdates" `
        -Type String

    # Disable Windows Update & UpdateOrchestrator Scheduled Tasks
    foreach ($TaskPath in @("\Microsoft\Windows\WindowsUpdate\", "\Microsoft\Windows\UpdateOrchestrator\")) {
        Get-ScheduledTask -TaskPath $TaskPath -ErrorAction SilentlyContinue | ForEach-Object {
            Disable-ScheduledTask -InputObject $_ -ErrorAction SilentlyContinue | Out-Null
        }
    }

    Write-Host ""
    Write-Host "============================================================" -ForegroundColor Green
    Write-Host "     WUI Blocker Manager installed successfully!            " -ForegroundColor Green
    Write-Host "============================================================" -ForegroundColor Green
    Write-Host "Installed folder : $InstallDir" -ForegroundColor White
    Write-Host "Total files built: $Total" -ForegroundColor White
    Write-Host "Windows Update   : Disabled and hidden from Settings" -ForegroundColor White
    Write-Host ""

    # 5. Open Files\Thankyouinstall.html
    $ThankYouInstall = Join-Path (Join-Path $ScriptDir "Files") "Thankyouinstall.html"
    if (Test-Path $ThankYouInstall) {
        Write-Host "Opening Files\Thankyouinstall.html..." -ForegroundColor Cyan
        Start-Process -FilePath $ThankYouInstall
    } else {
        Write-Host "Warning: Files\Thankyouinstall.html not found." -ForegroundColor Yellow
    }

    # 6. Restart PC after user acknowledgment (no abrupt force close)
    Write-Host ""
    Write-Host "A restart is required for all changes to take full effect." -ForegroundColor Yellow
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
    Write-Host "INSTALLATION ERROR: $($_.Exception.Message)" -ForegroundColor Red
    Pause-Exit 1
}