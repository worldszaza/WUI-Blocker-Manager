================================================================================
                          WUI BLOCKER MANAGER v1.0.0
         Windows Update Blocker, Settings Cloak & Shutdown Guard Suite
================================================================================
Product Name    : WUI Blocker Manager
Release Version : 1.0.0.0
Platform        : Microsoft Windows (x86 / x64)
Interface Mode  : Pure Console PowerShell (No Windows Forms / No GUI Bloat)
Compilers Used  : C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe
                  C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe
Install Path    : C:\Program Files (x86)\WUI Blocker Manager
Certificate     : WUIBlockerManager_certificate.cer (Local Machine -> Root)
================================================================================


================================================================================
                              TABLE OF CONTENTS
================================================================================
  01. Overview & Purpose
  02. Core Features
  03. System Requirements & Prerequisites
  04. Repository & Package File Structure
  05. Phase 1: Creating the Certificate & Signing Scripts (create.ps1)
  06. Phase 2: Installing WUIBlockerManager_certificate.cer (REQUIRED)
  07. Phase 3: Installing WUI Blocker Manager (install.ps1)
  08. Installed Directory & Complete 189-File Architecture
  09. Technical Breakdown of Windows Update Modifications
  10. Phase 4: Uninstalling & Restoring Windows Update (uninstall.ps1)
  11. Post-Install & Post-Uninstall Verification Checklists
  12. Using autorun.inf (ISO / USB / Optical Media Integration)
  13. Comprehensive Troubleshooting & Error Reference
  14. Security, Safety & Administrative Notes
  15. Frequently Asked Questions (FAQ)
  16. Changelog & Version History
  17. License & Legal Notice
================================================================================


--------------------------------------------------------------------------------
01. OVERVIEW & PURPOSE
--------------------------------------------------------------------------------
WUI Blocker Manager is a console-driven Windows system utility built in native
PowerShell and compiled .NET assemblies designed to completely disable Windows
Update, hide the Windows Update section from the Windows Settings application,
and prevent unexpected "Update and Restart" or "Update and Shut down" screens
when rebooting or powering off your computer.

Many Windows users encounter disruptive situations where shutting down or
restarting a PC triggers mandatory background updates, delaying work, gaming,
presentations, or maintenance windows. WUI Blocker Manager provides a clean,
certificate-verified, fully reversible install/uninstall workflow:

  * INSTALL   : Builds a complete modular installation inside
                "C:\Program Files (x86)\WUI Blocker Manager", disables Windows
                Update services, scheduled tasks, shutdown update triggers,
                and hides Windows Update from Windows Settings.
  * UNINSTALL : Completely deletes "C:\Program Files (x86)\WUI Blocker Manager",
                reverses all policy restrictions, restores Windows Update
                visibility in Settings, and re-enables Windows Update services
                and scheduled tasks.


--------------------------------------------------------------------------------
02. CORE FEATURES
--------------------------------------------------------------------------------
  [1] Certificate Trust Gatekeeper
      install.ps1 refuses to run unless WUIBlockerManager_certificate.cer is
      explicitly trusted in the Local Machine -> Trusted Root Certification
      Authorities store. If missing, it displays clear step-by-step recovery
      instructions and pauses cleanly without force-closing.

  [2] Dual-Architecture Native .NET Compilation (csc.exe)
      During installation, install.ps1 compiles fresh, uniquely named 32-bit
      (x86) and 64-bit (x64) .exe and .dll binaries directly on your machine
      using both official Microsoft .NET Framework v4.0.30319 compilers:
        - C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe
        - C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe

  [3] Full Multi-Format Modular File Deployment (189 Unique Files)
      Generates 21 unique root files plus 12 specialized subfolders containing
      14 unique files each (168 subfolder files), spanning all 7 file formats:
        .exe | .dll | .cat | .xml | .inf | .ini | .reg
      Every single file and folder has a distinct, non-duplicate name.

  [4] Pure Console Interface (Zero Windows Forms)
      Neither install.ps1 nor uninstall.ps1 imports System.Windows.Forms or
      spawns WinForms popups. Every stage runs cleanly in the PowerShell
      console with real-time percentage progress bars and color-coded status
      output, staying open until acknowledged so errors are never missed.

  [5] Complete Windows Update & Settings Suppression
      Removes Windows Update pages from the Windows Settings app, stops and
      disables update services, locks down Windows Update Group Policy keys,
      disables UpdateOrchestrator tasks, and suppresses shutdown/restart
      auto-update prompts.

  [6] External HTML Completion Pages
      Automatically opens your custom HTML files located in the "Files" folder:
        - Files\Thankyouinstall.html   (after installation completes)
        - Files\Thankyouuninstall.html (after uninstallation completes)
      No HTML code is generated or overwritten by the PowerShell scripts.

  [7] Clean, Reversible Uninstallation
      Running uninstall.ps1 removes the entire installation folder and restores
      Windows Update to normal operation after a system restart.


--------------------------------------------------------------------------------
03. SYSTEM REQUIREMENTS & PREREQUISITES
--------------------------------------------------------------------------------
  Operating System : Windows 10 (64-bit) or Windows 11 (64-bit)
                     (Compatible with Windows 7 / 8 / 8.1 x64 with PowerShell 5)
  Privileges       : Local Administrator account (UAC elevation supported)
  PowerShell       : Windows PowerShell 5.1 or newer
  .NET Framework   : .NET Framework 4.0 / 4.5 / 4.8 (default on Windows 10/11)
  Required Tools   : C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe
                     C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe
  Disk Space       : Minimum 25 MB free space on drive C:
  Web Browser      : Any default browser registered for .html files


--------------------------------------------------------------------------------
04. REPOSITORY & PACKAGE FILE STRUCTURE
--------------------------------------------------------------------------------
Ensure all files remain in the exact relative layout below before running any
scripts:

  WUI-Blocker-Manager\
  |
  +-- autorun.inf                         (Windows AutoRun & shell context menu)
  +-- create.ps1                          (Certificate generator & script signer)
  +-- install.ps1                         (Console installer & WU blocker)
  +-- uninstall.ps1                       (Console uninstaller & WU restorer)
  +-- WUIBlockerManager_certificate.cer   (Generated by create.ps1)
  +-- README.txt                          (This plain-text user manual)
  +-- README.md                           (GitHub Markdown documentation)
  |
  +-- Files\
      +-- Thankyouinstall.html            (User-provided install completion page)
      +-- Thankyouuninstall.html          (User-provided uninstall completion page)


--------------------------------------------------------------------------------
05. PHASE 1: CREATING THE CERTIFICATE & SIGNING SCRIPTS (create.ps1)
--------------------------------------------------------------------------------
Before distributing or running the installer for the first time, run create.ps1
to prepare the environment and generate the trust certificate.

  Step 1: Right-click "create.ps1" and select "Run with PowerShell"
          (or open PowerShell in the project folder and run: .\create.ps1).
  Step 2: create.ps1 will automatically perform four checks and actions:
            [1/4] Verifies both 32-bit and 64-bit csc.exe compilers exist.
            [2/4] Ensures the "Files" folder and empty placeholders for
                  Thankyouinstall.html and Thankyouuninstall.html exist if
                  you have not placed your HTML files yet (never overwrites
                  existing HTML files and never injects HTML code).
            [3/4] Generates a 5-year Code Signing Certificate named:
                  "CN=WUI Blocker Manager"
                  and exports it to:
                  "WUIBlockerManager_certificate.cer".
            [4/4] Digitally signs install.ps1 and uninstall.ps1 using
                  Set-AuthenticodeSignature.
  Step 3: Press Enter to close create.ps1 once "Creation completed successfully"
          appears.


--------------------------------------------------------------------------------
06. PHASE 2: INSTALLING WUIBlockerManager_certificate.cer (REQUIRED)
--------------------------------------------------------------------------------
IMPORTANT: If you run install.ps1 before completing this phase, install.ps1
will block installation and show the error:
  "You can't install without installing the certificate."

Follow these exact steps to trust the certificate:

  Step 1: Locate the file "WUIBlockerManager_certificate.cer" in the root
          project folder and double-click (click) it.
  Step 2: In the Certificate window, click the "Install Certificate..." button.
  Step 3: Under Store Location, select "Local Machine" and click "Next".
          (Accept the User Account Control / Administrator prompt if shown.)
  Step 4: Select "Place all certificates in the following store".
  Step 5: Click "Browse...".
  Step 6: Select "Trusted Root Certification Authorities" and press "OK".
  Step 7: Click "Next", then click "Finish".
  Step 8: Click "OK" on the confirmation dialog ("The import was successful")
          and press "OK" to close the Certificate window.

Once installed in Local Machine -> Trusted Root Certification Authorities,
install.ps1 will pass certificate validation without errors.


--------------------------------------------------------------------------------
07. PHASE 3: INSTALLING WUI BLOCKER MANAGER (install.ps1)
--------------------------------------------------------------------------------
  Step 1: Run "install.ps1" (right-click -> Run with PowerShell, or launch
          from a PowerShell window).
  Step 2: install.ps1 verifies that WUIBlockerManager_certificate.cer matches
          an installed thumbprint inside Cert:\LocalMachine\Root.
  Step 3: If not already running as Administrator, install.ps1 automatically
          requests elevation via UAC while keeping the console open on error.
  Step 4: Wait for the build and deployment process to complete.
          NOTE: This process intentionally takes some time because install.ps1
          invokes both 32-bit and 64-bit csc.exe compilers sequentially to
          compile dozens of distinct .exe and .dll modules and write all 189
          configuration, catalog, manifest, driver INF, and registry files.
          Do not close the console window during the progress bar.
  Step 5: Once file generation reaches 100%, install.ps1 applies all Windows
          Update block policies, disables update services and scheduled tasks,
          and hides Windows Update from the Settings app.
  Step 6: Your default browser will open:
            Files\Thankyouinstall.html
  Step 7: Return to the console window and press Enter to restart your PC
          (or enter N if you prefer to restart manually later).
  Step 8: After restarting, open Windows Settings -> Windows Update.
          The Windows Update section will be removed/hidden, and shutdown or
          restart will no longer trigger surprise Windows Updates.


--------------------------------------------------------------------------------
08. INSTALLED DIRECTORY & COMPLETE 189-FILE ARCHITECTURE
--------------------------------------------------------------------------------
After installation, open "C:\Program Files (x86)\WUI Blocker Manager".
You will find 21 uniquely named files in the root folder and 12 uniquely named
subfolders, each containing 14 uniquely named files (168 subfolder files), for
a combined total of 189 distinct files.

A. ROOT FOLDER FILES (21 Files):
   [EXE - Compiled via csc.exe]
     - WUIBlockerManager.exe       (x86 via Framework\v4.0.30319\csc.exe)
     - WUIBlockerDaemon64.exe      (x64 via Framework64\v4.0.30319\csc.exe)
     - WUIBlockerWatchdog.exe      (x86 via Framework\v4.0.30319\csc.exe)
   [DLL - Compiled via csc.exe]
     - WUIBlockerCore32.dll        (x86 via Framework\v4.0.30319\csc.exe)
     - WUIBlockerCore64.dll        (x64 via Framework64\v4.0.30319\csc.exe)
     - WUIBlockerPolicyNet.dll     (x64 via Framework64\v4.0.30319\csc.exe)
   [CAT - Catalog Metadata]
     - WUIBlockerRootSig.cat
     - WUIBlockerIntegrity.cat
     - WUIBlockerTrustCatalog.cat
   [XML - Component Manifests]
     - WUIBlockerManifest.xml
     - WUIBlockerPolicyMap.xml
     - WUIBlockerTopology.xml
   [INF - Setup & Driver Information]
     - WUIBlockerInstall.inf
     - WUIBlockerFilterDrv.inf
     - WUIBlockerSvcDriver.inf
   [INI - Configuration Profiles]
     - WUIBlockerSettings.ini
     - WUIBlockerPaths.ini
     - WUIBlockerDefaults.ini
   [REG - Registry Policy Snapshots]
     - WUIBlockerDisableWU.reg
     - WUIBlockerHideSettings.reg
     - WUIBlockerNoShutdownWU.reg

B. SUBFOLDER MODULES (12 Subfolders x 14 Files = 168 Files):
   Each subfolder contains 2 .exe (x86 & x64), 2 .dll (x86 & x64), 2 .cat,
   2 .xml, 2 .inf, 2 .ini, and 2 .reg files with completely unique names:

   01. CoreEngine\
       Prefixes: CoreEngAlpha*, CoreEngBeta*
       Files: CoreEngAlphaHost32.exe, CoreEngBetaHost64.exe,
              CoreEngAlphaLib32.dll, CoreEngBetaLib64.dll,
              CoreEngAlphaCatalog.cat, CoreEngBetaSigned.cat,
              CoreEngAlphaSchema.xml, CoreEngBetaConfig.xml,
              CoreEngAlphaSetup.inf, CoreEngBetaDriver.inf,
              CoreEngAlphaParams.ini, CoreEngBetaProfile.ini,
              CoreEngAlphaPolicy.reg, CoreEngBetaOverride.reg

   02. UpdateShield\
       Prefixes: UpdShieldGuard*, UpdShieldWall*

   03. PolicyGuard\
       Prefixes: PolGuardEnforce*, PolGuardAudit*

   04. ServiceBlocker\
       Prefixes: SvcBlockWua*, SvcBlockUso*

   05. OrchestratorLock\
       Prefixes: OrchLockGate*, OrchLockSeal*

   06. SettingsCloak\
       Prefixes: SetCloakHide*, SetCloakMask*

   07. ShutdownSentinel\
       Prefixes: ShutSentPre*, ShutSentPost*

   08. CatalogStore\
       Prefixes: CatStoreLocal*, CatStoreVerify*

   09. DriverManifests\
       Prefixes: DrvManHook*, DrvManStub*

   10. RegistryVault\
       Prefixes: RegVaultBackup*, RegVaultRule*

   11. RuntimeX86\
       Prefixes: Rt86Loader*, Rt86Worker*

   12. RuntimeX64\
       Prefixes: Rt64Loader*, Rt64Worker*


--------------------------------------------------------------------------------
09. TECHNICAL BREAKDOWN OF WINDOWS UPDATE MODIFICATIONS
--------------------------------------------------------------------------------
When install.ps1 executes, it applies four layers of Windows Update protection:

  LAYER 1 - WINDOWS SERVICES (Set to Disabled / Start = 4):
    - wuauserv     (Windows Update Service)
    - UsoSvc       (Update Orchestrator Service)
    - DoSvc        (Delivery Optimization Service)
    - WaaSMedicSvc (Windows Update Medic Service)

  LAYER 2 - WINDOWS UPDATE GROUP POLICY REGISTRY KEYS:
    Path: HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate
      * DisableWindowsUpdateAccess                   = 1 (DWORD)
      * DoNotConnectToWindowsUpdateInternetLocations = 1 (DWORD)
      * SetDisableUXWUAccess                         = 1 (DWORD)
      * WUServer                                     = "http://127.0.0.1"
      * WUStatusServer                               = "http://127.0.0.1"

    Path: HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU
      * NoAutoUpdate                = 1 (DWORD)
      * AUOptions                   = 1 (DWORD)
      * NoAutoRebootWithLoggedOnUsers = 1 (DWORD)
      * UseWUServer                 = 1 (DWORD)
      * NoAUShutdownOption          = 1 (DWORD)
      * NoAUAsDefaultShutdownOption = 1 (DWORD)

  LAYER 3 - WINDOWS SETTINGS VISIBILITY CLOAK:
    Path: HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer
      * SettingsPageVisibility =
        "hide:windowsupdate;windowsupdate-action;windowsupdate-options;
         windowsupdate-restartoptions;windowsupdate-history;
         windowsupdate-activehours;windowsupdate-optionalupdates"

  LAYER 4 - SCHEDULED TASKS DISABLED:
    - All tasks under: \Microsoft\Windows\WindowsUpdate\
    - All tasks under: \Microsoft\Windows\UpdateOrchestrator\


--------------------------------------------------------------------------------
10. PHASE 4: UNINSTALLING & RESTORING WINDOWS UPDATE (uninstall.ps1)
--------------------------------------------------------------------------------
Whenever you want Windows Update back (for example, to install security patches
or feature updates), run uninstall.ps1:

  Step 1: Run "uninstall.ps1" (it will automatically prompt for Administrator
          privileges if needed).
  Step 2: uninstall.ps1 performs four restoration stages with live progress:
            [1/4] Deletes all 189 files, all 12 subfolders, and removes
                  "C:\Program Files (x86)\WUI Blocker Manager".
            [2/4] Removes the SettingsPageVisibility restriction so Windows
                  Update reappears in Windows Settings.
            [3/4] Removes the HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate
                  policy registry tree.
            [4/4] Restores default Start types for wuauserv (Manual/3),
                  UsoSvc (Automatic/2), DoSvc (Automatic/2), and WaaSMedicSvc
                  (Manual/3), re-enables all WindowsUpdate and
                  UpdateOrchestrator scheduled tasks, and starts wuauserv.
  Step 3: Your default browser will automatically open:
            Files\Thankyouuninstall.html
  Step 4: Press Enter in the console to restart your PC.
  Step 5: After rebooting, open Windows Settings. Windows Update is back and
          fully functional.


--------------------------------------------------------------------------------
11. POST-INSTALL & POST-UNINSTALL VERIFICATION CHECKLISTS
--------------------------------------------------------------------------------
POST-INSTALL CHECKLIST:
  [ ] Folder exists: C:\Program Files (x86)\WUI Blocker Manager
  [ ] Folder contains 21 root files and 12 subfolders (189 total files)
  [ ] Files\Thankyouinstall.html opened automatically
  [ ] PC restarted cleanly with no "Working on updates" screen
  [ ] Windows Settings no longer shows the Windows Update page
  [ ] Power menu displays standard "Shut down" and "Restart" without update tags

POST-UNINSTALL CHECKLIST:
  [ ] Folder deleted: C:\Program Files (x86)\WUI Blocker Manager no longer exists
  [ ] Files\Thankyouuninstall.html opened automatically
  [ ] PC restarted cleanly
  [ ] Windows Settings displays Windows Update normally again
  [ ] "Check for updates" responds normally


--------------------------------------------------------------------------------
12. USING autorun.inf (ISO / USB / OPTICAL MEDIA INTEGRATION)
--------------------------------------------------------------------------------
If you package the WUI Blocker Manager directory into an ISO image or copy it
to the root of a USB flash drive or CD/DVD:

  * Windows Explorer labels the drive "WUI Blocker Manager v1.0".
  * Right-clicking the drive icon provides quick access to:
      - Install WUI Blocker Manager (Disable Windows Update)
      - Uninstall WUI Blocker Manager (Restore Windows Update)
      - Create Certificate and Sign Scripts (create.ps1)
      - Install Certificate (WUIBlockerManager_certificate.cer)
      - View Certificate Properties
      - Open README.txt / README.md
      - Open Files Folder / Thankyouinstall.html / Thankyouuninstall.html
      - Verify .NET csc.exe Compilers
      - Open Installed Program Files Folder


--------------------------------------------------------------------------------
13. COMPREHENSIVE TROUBLESHOOTING & ERROR REFERENCE
--------------------------------------------------------------------------------
ISSUE 1: "You can't install without installing the certificate."
  CAUSE      : WUIBlockerManager_certificate.cer is either not installed or was
               installed into "Current User" instead of "Local Machine ->
               Trusted Root Certification Authorities".
  RESOLUTION : Re-open WUIBlockerManager_certificate.cer, click "Install
               Certificate", choose "Local Machine", choose "Place all
               certificates in the following store", select "Trusted Root
               Certification Authorities", click OK, Next, Finish, and OK.

ISSUE 2: "Certificate file 'WUIBlockerManager_certificate.cer' was not found."
  CAUSE      : create.ps1 has not been executed yet, or the .cer file was moved
               out of the script directory.
  RESOLUTION : Run create.ps1 first to generate WUIBlockerManager_certificate.cer
               in the same folder as install.ps1.

ISSUE 3: "Missing compiler: C:\Windows\Microsoft.NET\Framework...\csc.exe"
  CAUSE      : .NET Framework 4.x is corrupted or you are running on a 32-bit
               Windows installation that does not have Framework64.
  RESOLUTION : Repair or install .NET Framework 4.8 Runtime on a 64-bit Windows
               OS so both Framework and Framework64 v4.0.30319 paths exist.

ISSUE 4: PowerShell blocks running .ps1 files ("running scripts is disabled")
  CAUSE      : Local PowerShell ExecutionPolicy is set to Restricted.
  RESOLUTION : Open PowerShell as Administrator and run:
                 Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope LocalMachine
               Or launch directly with:
                 powershell -ExecutionPolicy Bypass -File .\install.ps1

ISSUE 5: WaaSMedicSvc registry value throws Access Denied
  CAUSE      : Windows protects WaaSMedicSvc with TrustedInstaller permissions
               on newer Windows 10/11 builds.
  RESOLUTION : install.ps1 handles this gracefully without crashing. The other
               three protection layers (Group Policy, wuauserv/UsoSvc/DoSvc,
               Scheduled Tasks, and SettingsPageVisibility) remain active.

ISSUE 6: Thankyouinstall.html or Thankyouuninstall.html opens as a blank page
  CAUSE      : By design, create.ps1 only creates empty .html placeholder files
               and never generates HTML code.
  RESOLUTION : Place your own custom HTML files named Thankyouinstall.html and
               Thankyouuninstall.html inside the "Files" folder.

ISSUE 7: Console closes too quickly before reading messages
  CAUSE      : Launching a .ps1 directly via Windows File Explorer without a
               wrapper can exit on syntax errors before the script starts.
  RESOLUTION : Both install.ps1 and uninstall.ps1 include Pause-Exit handlers
               and try/catch blocks to prevent forced closing. If launching
               manually, use: powershell -NoExit -ExecutionPolicy Bypass -File .\install.ps1


--------------------------------------------------------------------------------
14. SECURITY, SAFETY & ADMINISTRATIVE NOTES
--------------------------------------------------------------------------------
  * Disabling Windows Update stops automatic security patches and Defender
    platform updates delivered through Windows Update.
  * You are encouraged to temporarily run uninstall.ps1 periodically (for
    example, once a month) to install critical security updates, then run
    install.ps1 again when you want uninterrupted shutdowns and restarts.
  * Only run scripts signed with a certificate you generated yourself via
    create.ps1 or obtained from a trusted repository source.
  * If you wish to remove the certificate completely after uninstalling, open
    "certlm.msc" (Local Machine Certificates), expand "Trusted Root
    Certification Authorities -> Certificates", locate "WUI Blocker Manager",
    and delete it.


--------------------------------------------------------------------------------
15. FREQUENTLY ASKED QUESTIONS (FAQ)
--------------------------------------------------------------------------------
Q: Why does install.ps1 take longer than a normal script?
A: Because it compiles 54 real managed .NET executables and DLL libraries using
   both 32-bit and 64-bit csc.exe compilers and writes 135 additional unique
   .cat, .xml, .inf, .ini, and .reg files across 13 directories (root + 12
   subfolders).

Q: Does install.ps1 or uninstall.ps1 use Windows Forms?
A: No. Both scripts are 100% console-based PowerShell scripts.

Q: Will uninstall.ps1 really bring Windows Update back to Settings?
A: Yes. It deletes the SettingsPageVisibility policy, removes the WindowsUpdate
   policy keys, re-enables services and scheduled tasks, and deletes the
   Program Files (x86)\WUI Blocker Manager folder. After restarting, Windows
   Update reappears normally in Settings.

Q: Can I customize Thankyouinstall.html and Thankyouuninstall.html?
A: Yes. Place any HTML files you want inside the "Files" folder using those
   exact filenames. The scripts simply open them using Start-Process.


--------------------------------------------------------------------------------
16. CHANGELOG & VERSION HISTORY
--------------------------------------------------------------------------------
Version 1.0.0.0 (2026)
  + Initial public release of WUI Blocker Manager.
  + Added create.ps1 with self-signed certificate generation and script signing.
  + Added console-only install.ps1 with LocalMachine\Root certificate check.
  + Integrated dual csc.exe compilation (x86 Framework & x64 Framework64).
  + Added 189 uniquely named multi-format files across root + 12 subfolders.
  + Added Windows Update service, policy, task, shutdown, and Settings blocking.
  + Added console-only uninstall.ps1 with full restoration workflow.
  + Added Files\Thankyouinstall.html and Files\Thankyouuninstall.html triggers.
  + Added autorun.inf, README.txt, and README.md repository documentation.


--------------------------------------------------------------------------------
17. LICENSE & LEGAL NOTICE
--------------------------------------------------------------------------------
MIT License - Copyright (c) 2026 WUI Blocker Manager Contributors

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
================================================================================
                               END OF README.TXT
================================================================================