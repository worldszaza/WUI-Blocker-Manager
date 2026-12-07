<div align="center">

# WUI Blocker Manager

**Console-Driven Windows Update Blocker, Settings Cloak & Shutdown Update Guard**

[![Platform](https://img.shields.io/badge/Platform-Windows%2010%20%7C%2011%20(x86%20%26%20x64)-0078D6?style=for-the-badge&logo=windows)](https://www.microsoft.com/windows)
[![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B%20Console%20Only-5391FE?style=for-the-badge&logo=powershell)](https://learn.microsoft.com/powershell/)
[![Compiler](https://img.shields.io/badge/.NET%20csc.exe-v4.0.30319%20(x86%20%26%20x64)-512BD4?style=for-the-badge&logo=dotnet)](https://dotnet.microsoft.com/)
[![WinForms](https://img.shields.io/badge/Windows%20Forms-None%20(Pure%20CLI)-2EA44F?style=for-the-badge)](#architecture--design-principles)
[![Files Built](https://img.shields.io/badge/Generated%20Artifacts-189%20Unique%20Files-F59E0B?style=for-the-badge)](#complete-189-file--12-subsystem-architecture)
[![License](https://img.shields.io/badge/License-MIT-black?style=for-the-badge)](#license)

*Stop unexpected Windows Updates during restart and shutdown. Hide Windows Update cleanly from Settings. Restore everything with one script.*

---

[Overview](#overview) •
[Key Features](#key-features) •
[Requirements](#system-requirements) •
[Repository Structure](#repository-structure) •
[Installation Guide](#step-by-step-installation-guide) •
[File Architecture](#complete-189-file--12-subsystem-architecture) •
[Technical Reference](#technical-reference-system-modifications) •
[Uninstallation](#uninstallation--full-system-restoration) •
[Troubleshooting](#troubleshooting-matrix) •
[FAQ](#frequently-asked-questions)

</div>

---

## Overview

**WUI Blocker Manager** is an administrative Windows utility engineered to eliminate surprise **"Update and Restart"** and **"Update and Shut down"** interruptions while removing the Windows Update panel from the Windows Settings interface.

Built strictly for the Windows PowerShell console with **zero Windows Forms dependencies**, WUI Blocker Manager enforces a certificate-verified installation gate (`WUIBlockerManager_certificate.cer`), dynamically compiles unique 32-bit and 64-bit `.exe` and `.dll` modules on-device using Microsoft's native `.NET Framework v4.0.30319` C# compilers (`csc.exe`), deploys a structured 189-file modular directory tree into `C:\Program Files (x86)\WUI Blocker Manager`, applies multi-layer Windows Update policies, and provides a 100% reversible uninstaller.

### Why WUI Blocker Manager?

| Behavior | Default Windows | With WUI Blocker Manager Installed | After Running `uninstall.ps1` |
| :--- | :--- | :--- | :--- |
| **Restart / Shutdown Menu** | Frequently forces *Update and Restart* / *Update and Shut down* | Standard *Restart* and *Shut down* only | Restored to default Windows behavior |
| **Settings -> Windows Update** | Visible and actively polling | Completely hidden & inaccessible in Settings | Restored and visible in Settings |
| **Windows Update Services** | Running automatically in background | Stopped and disabled (`Start = 4`) | Restored to default startup modes |
| **Update Scheduled Tasks** | Automatically wakes/restarts PC | Disabled (`WindowsUpdate` & `UpdateOrchestrator`) | Re-enabled |
| **Installation Footprint** | N/A | `C:\Program Files (x86)\WUI Blocker Manager` (189 files) | Completely deleted |

---

## Key Features

- **Strict Certificate Trust Gatekeeper:** `install.ps1` validates `WUIBlockerManager_certificate.cer` against `Cert:\LocalMachine\Root` (**Local Machine -> Trusted Root Certification Authorities**). If untrusted or missing, installation stops cleanly with exact step-by-step instructions and never force-closes the console.
- **Dual-Architecture `csc.exe` Native Compilation:** Compiles unique managed x86 and x64 `.exe` executables and `.dll` libraries using both:
  - `C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe`
  - `C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe`
- **189 Uniquely Named Multi-Format Artifacts:** Populates `C:\Program Files (x86)\WUI Blocker Manager` (21 unique root files) and 12 dedicated subsystem folders (168 unique files) covering `.exe`, `.dll`, `.cat`, `.xml`, `.inf`, `.ini`, and `.reg` formats—zero duplicate filenames.
- **100% Console-Only Experience (No Windows Forms):** Both `install.ps1` and `uninstall.ps1` run purely inside the console with structured status logging, live progress bars (`Write-Progress`), and safe pause-on-exit handlers (`Pause-Exit`).
- **Four-Layer Windows Update Blocking:** Combines Service disabling, Group Policy Registry enforcement, Scheduled Task suppression, and Explorer Settings cloaking (`SettingsPageVisibility`).
- **External HTML Completion Triggers:** Opens `Files\Thankyouinstall.html` after installation and `Files\Thankyouuninstall.html` after uninstallation without generating or altering your HTML code.
- **AutoRun & Removable Media Ready:** Includes a comprehensive `autorun.inf` providing custom drive branding and right-click context menu verbs for ISO, CD/DVD, and USB distribution.

---

## Architecture & Design Principles

```text
+-----------------------------------------------------------------------------+
|                        WUI BLOCKER MANAGER WORKFLOW                         |
+-----------------------------------------------------------------------------+
                                      |
                                      v
+-----------------------------------------------------------------------------+
| 1. BUILD & SIGN (create.ps1)                                                |
|    - Verifies Framework & Framework64 v4.0.30319\csc.exe                    |
|    - Prepares Files\Thankyouinstall.html & Files\Thankyouuninstall.html     |
|    - Generates WUIBlockerManager_certificate.cer (CN=WUI Blocker Manager)   |
|    - Signs install.ps1 and uninstall.ps1 with Authenticode                  |
+-----------------------------------------------------------------------------+
                                      |
                                      v
+-----------------------------------------------------------------------------+
| 2. CERTIFICATE TRUST (Manual User Step)                                     |
|    - Click WUIBlockerManager_certificate.cer -> Install Certificate         |
|    - Local Machine -> Place all certificates in the following store         |
|    - Select: Trusted Root Certification Authorities -> OK -> Next -> Finish |
+-----------------------------------------------------------------------------+
                                      |
                                      v
+-----------------------------------------------------------------------------+
| 3. INSTALLATION (install.ps1 - Pure Console, No WinForms)                   |
|    - Checks Cert:\LocalMachine\Root thumbprint (halts safely if missing)    |
|    - Elevates to Administrator via UAC                                      |
|    - Compiles 54 unique .exe/.dll binaries via x86 & x64 csc.exe            |
|    - Writes 135 unique .cat/.xml/.inf/.ini/.reg files across 13 folders     |
|    - Disables WU services, tasks, shutdown updates & hides Settings page    |
|    - Opens Files\Thankyouinstall.html -> Prompts to Restart PC              |
+-----------------------------------------------------------------------------+
                                      |
                                      v
+-----------------------------------------------------------------------------+
| 4. UNINSTALLATION (uninstall.ps1 - Pure Console, No WinForms)               |
|    - Deletes C:\Program Files (x86)\WUI Blocker Manager (all 189 files)     |
|    - Removes SettingsPageVisibility & WindowsUpdate policy keys             |
|    - Restores WU services & Scheduled Tasks                                 |
|    - Opens Files\Thankyouuninstall.html -> Prompts to Restart PC            |
+-----------------------------------------------------------------------------+
```

---

## System Requirements

| Requirement | Minimum / Supported Specification |
| :--- | :--- |
| **Operating System** | Windows 10 (64-bit) or Windows 11 (64-bit); compatible with Windows 7/8/8.1 x64 |
| **PowerShell Version** | Windows PowerShell 5.1 or later |
| **User Permissions** | Local Administrator rights (required for `LocalMachine\Root` cert store, `Program Files (x86)`, Services, and HKLM Registry) |
| **32-bit C# Compiler** | `C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe` |
| **64-bit C# Compiler** | `C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe` |
| **Free Disk Space** | At least 25 MB free on `C:` |
| **Default Web Browser** | Any browser associated with `.html` files |

---

## Repository Structure

```text
WUI-Blocker-Manager/
├── autorun.inf                         # AutoRun & Explorer right-click menu configuration
├── create.ps1                          # Certificate creator, compiler verifier & script signer
├── install.ps1                         # Console installer, compiler runner & WU blocker
├── uninstall.ps1                       # Console uninstaller & full WU restorer
├── WUIBlockerManager_certificate.cer   # Generated by create.ps1 (required before install.ps1)
├── README.txt                          # Exhaustive plain-text offline manual
├── README.md                           # GitHub repository documentation
└── Files/
    ├── Thankyouinstall.html            # User-supplied HTML opened upon install completion
    └── Thankyouuninstall.html          # User-supplied HTML opened upon uninstall completion
```

> **Note on HTML Files:** Neither `create.ps1`, `install.ps1`, nor `uninstall.ps1` generates HTML source code. `create.ps1` only guarantees the `Files\` directory and filenames exist if absent; place your own HTML content in `Files\Thankyouinstall.html` and `Files\Thankyouuninstall.html`.

---

## Step-by-Step Installation Guide

### Phase 1: Generate the Certificate & Sign Scripts

1. Clone or download this repository to a local folder:
   ```powershell
   git clone [https://github.com/](https://github.com/)<your-username>/WUI-Blocker-Manager.git
   cd WUI-Blocker-Manager
   ```
2. Run `create.ps1`:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .\create.ps1
   ```
3. Verify the console confirms:
   - Both `csc.exe` compilers (`Framework` and `Framework64`) are detected.
   - `Files\Thankyouinstall.html` and `Files\Thankyouuninstall.html` entries exist.
   - `WUIBlockerManager_certificate.cer` is exported to the repository root.
   - `install.ps1` and `uninstall.ps1` are digitally signed.

---

### Phase 2: Install `WUIBlockerManager_certificate.cer` (Mandatory)

If you attempt to run `install.ps1` before trusting the certificate, the script will halt without force-closing and display:

> `ERROR: You can't install without installing the certificate.`

Follow these exact steps to trust the certificate:

1. Double-click **`WUIBlockerManager_certificate.cer`**.
2. Click **Install Certificate...**.
3. Select **Local Machine** and click **Next** (approve the UAC prompt).
4. Select **Place all certificates in the following store**.
5. Click **Browse...**, select **Trusted Root Certification Authorities**, and click **OK**.
6. Click **Next**, then **Finish**, then **OK** on the confirmation dialog.

---

### Phase 3: Run `install.ps1`

1. Launch `install.ps1` (right-click -> **Run with PowerShell**, or execute in terminal):
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
   ```
2. Wait patiently while `install.ps1` builds the directory tree inside `C:\Program Files (x86)\WUI Blocker Manager`.
   - *Why does this take time?* The installer runs `csc.exe` 54 times sequentially (for both x86 and x64 targets) and writes 135 uniquely named auxiliary files, totaling **189 unique files** across **13 directories**.
3. Once the progress bar reaches **100%**, Windows Update policies, service blocks, scheduled task disables, and Settings hiding are applied automatically.
4. **`Files\Thankyouinstall.html`** opens in your default browser.
5. Press **Enter** in the PowerShell console to restart your PC.

---

### Phase 4: Verify Installation After Restart

1. Open **Windows Settings** (`Win + I`).
2. Confirm **Windows Update** has been removed/hidden from the Settings interface.
3. Open File Explorer and navigate to `C:\Program Files (x86)\WUI Blocker Manager` to inspect the 21 root files and 12 populated subfolders.
4. Click **Start -> Power**: confirm *Restart* and *Shut down* operate cleanly without forced update prompts.

---

## Complete 189-File & 12-Subsystem Architecture

### Compiler Configuration

| Target Architecture | Compiler Executable | Flags Applied | Generated Types |
| :--- | :--- | :--- | :--- |
| **32-bit (x86)** | `C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe` | `/nologo /optimize+ /platform:x86` | 26 binaries (`.exe` & `.dll`) |
| **64-bit (x64)** | `C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe` | `/nologo /optimize+ /platform:x64` | 28 binaries (`.exe` & `.dll`) |

### Root Directory (`C:\Program Files (x86)\WUI Blocker Manager`) — 21 Unique Files

| Extension | Count | Unique Filenames |
| :--- | :---: | :--- |
| **`.exe`** | 3 | `WUIBlockerManager.exe` (x86), `WUIBlockerDaemon64.exe` (x64), `WUIBlockerWatchdog.exe` (x86) |
| **`.dll`** | 3 | `WUIBlockerCore32.dll` (x86), `WUIBlockerCore64.dll` (x64), `WUIBlockerPolicyNet.dll` (x64) |
| **`.cat`** | 3 | `WUIBlockerRootSig.cat`, `WUIBlockerIntegrity.cat`, `WUIBlockerTrustCatalog.cat` |
| **`.xml`** | 3 | `WUIBlockerManifest.xml`, `WUIBlockerPolicyMap.xml`, `WUIBlockerTopology.xml` |
| **`.inf`** | 3 | `WUIBlockerInstall.inf`, `WUIBlockerFilterDrv.inf`, `WUIBlockerSvcDriver.inf` |
| **`.ini`** | 3 | `WUIBlockerSettings.ini`, `WUIBlockerPaths.ini`, `WUIBlockerDefaults.ini` |
| **`.reg`** | 3 | `WUIBlockerDisableWU.reg`, `WUIBlockerHideSettings.reg`, `WUIBlockerNoShutdownWU.reg` |

### 12 Subfolders — 168 Unique Files (14 Unique Files per Subfolder)

Every subfolder generates 2 `.exe` (x86 & x64), 2 `.dll` (x86 & x64), 2 `.cat`, 2 `.xml`, 2 `.inf`, 2 `.ini`, and 2 `.reg` files using distinct module prefixes:

| # | Subfolder Name | Prefix A (x86 / Primary) | Prefix B (x64 / Secondary) | File Count |
| :-: | :--- | :--- | :--- | :-: |
| 01 | `CoreEngine` | `CoreEngAlpha*` | `CoreEngBeta*` | 14 |
| 02 | `UpdateShield` | `UpdShieldGuard*` | `UpdShieldWall*` | 14 |
| 03 | `PolicyGuard` | `PolGuardEnforce*` | `PolGuardAudit*` | 14 |
| 04 | `ServiceBlocker` | `SvcBlockWua*` | `SvcBlockUso*` | 14 |
| 05 | `OrchestratorLock` | `OrchLockGate*` | `OrchLockSeal*` | 14 |
| 06 | `SettingsCloak` | `SetCloakHide*` | `SetCloakMask*` | 14 |
| 07 | `ShutdownSentinel` | `ShutSentPre*` | `ShutSentPost*` | 14 |
| 08 | `CatalogStore` | `CatStoreLocal*` | `CatStoreVerify*` | 14 |
| 09 | `DriverManifests` | `DrvManHook*` | `DrvManStub*` | 14 |
| 10 | `RegistryVault` | `RegVaultBackup*` | `RegVaultRule*` | 14 |
| 11 | `RuntimeX86` | `Rt86Loader*` | `Rt86Worker*` | 14 |
| 12 | `RuntimeX64` | `Rt64Loader*` | `Rt64Worker*` | 14 |

**Per-Subfolder Naming Pattern:**
- `<PrefixA>Host32.exe`, `<PrefixB>Host64.exe`
- `<PrefixA>Lib32.dll`, `<PrefixB>Lib64.dll`
- `<PrefixA>Catalog.cat`, `<PrefixB>Signed.cat`
- `<PrefixA>Schema.xml`, `<PrefixB>Config.xml`
- `<PrefixA>Setup.inf`, `<PrefixB>Driver.inf`
- `<PrefixA>Params.ini`, `<PrefixB>Profile.ini`
- `<PrefixA>Policy.reg`, `<PrefixB>Override.reg`

---

## Technical Reference: System Modifications

### 1. Windows Services Controlled

| Service Name | Display Name | State After `install.ps1` | State After `uninstall.ps1` |
| :--- | :--- | :--- | :--- |
| `wuauserv` | Windows Update | Stopped & Disabled (`Start = 4`) | Manual (`Start = 3`) & Started |
| `UsoSvc` | Update Orchestrator Service | Stopped & Disabled (`Start = 4`) | Automatic (`Start = 2`) |
| `DoSvc` | Delivery Optimization | Stopped & Disabled (`Start = 4`) | Automatic (`Start = 2`) |
| `WaaSMedicSvc` | Windows Update Medic Service | Disabled (`Start = 4`, where permitted) | Manual (`Start = 3`) |

### 2. Registry Policy Keys Applied

| Registry Path | Value Name | Type | Installed Value | Purpose |
| :--- | :--- | :--- | :--- | :--- |
| `HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate` | `DisableWindowsUpdateAccess` | `REG_DWORD` | `1` | Blocks user access to Windows Update |
| `HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate` | `DoNotConnectToWindowsUpdateInternetLocations` | `REG_DWORD` | `1` | Stops cloud update checks |
| `HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate` | `SetDisableUXWUAccess` | `REG_DWORD` | `1` | Disables Windows Update UX entry points |
| `HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate` | `WUServer` / `WUStatusServer` | `REG_SZ` | `http://127.0.0.1` | Null-routes WSUS endpoint lookups |
| `HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU` | `NoAutoUpdate` | `REG_DWORD` | `1` | Turns off automatic updates |
| `HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU` | `AUOptions` | `REG_DWORD` | `1` | Never check for updates |
| `HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU` | `NoAutoRebootWithLoggedOnUsers` | `REG_DWORD` | `1` | Prevents forced update reboots |
| `HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU` | `UseWUServer` | `REG_DWORD` | `1` | Directs client to loopback WSUS server |
| `HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU` | `NoAUShutdownOption` | `REG_DWORD` | `1` | Removes "Install Updates and Shut Down" option |
| `HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU` | `NoAUAsDefaultShutdownOption` | `REG_DWORD` | `1` | Keeps standard Shut Down as default |
| `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer` | `SettingsPageVisibility` | `REG_SZ` | `hide:windowsupdate;windowsupdate-action;windowsupdate-options;windowsupdate-restartoptions;windowsupdate-history;windowsupdate-activehours;windowsupdate-optionalupdates` | Hides Windows Update completely in Settings |

### 3. Scheduled Tasks Managed

- `\Microsoft\Windows\WindowsUpdate\*` — Disabled on install, re-enabled on uninstall.
- `\Microsoft\Windows\UpdateOrchestrator\*` — Disabled on install, re-enabled on uninstall.

---

## Uninstallation & Full System Restoration

To remove WUI Blocker Manager and restore Windows Update back into Settings:

1. Run `uninstall.ps1`:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .\uninstall.ps1
   ```
2. Approve the Administrator elevation prompt if requested.
3. The script will:
   - Delete every file and subfolder inside `C:\Program Files (x86)\WUI Blocker Manager` and remove the root folder.
   - Delete the `SettingsPageVisibility` value from `Policies\Explorer`.
   - Delete the `HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate` key tree.
   - Restore default service startup values and re-enable Windows Update & UpdateOrchestrator scheduled tasks.
4. **`Files\Thankyouuninstall.html`** opens automatically in your browser.
5. Press **Enter** to restart your PC.
6. After rebooting, open **Windows Settings** and verify **Windows Update** is restored and operational.

---

## AutoRun & Media Deployment (`autorun.inf`)

When burning the repository to an ISO/CD/DVD or placing it at the root of a USB flash drive, `autorun.inf` configures:
- Custom drive label (`WUI Blocker Manager v1.0`).
- Explorer right-click menu shortcuts to launch `install.ps1`, `uninstall.ps1`, `create.ps1`, certificate import (`WUIBlockerManager_certificate.cer`), compiler diagnostics, `README.txt`, `README.md`, and the `Files\` HTML pages.
- Separate `[AutoRun]` (x86), `[AutoRun.Amd64]` (x64), and `[AutoRun.ARM64]` command blocks.

---

## Troubleshooting Matrix

| Symptom / Error Message | Likely Cause | Resolution |
| :--- | :--- | :--- |
| `ERROR: You can't install without installing the certificate.` | Certificate not imported, or imported into *Current User* instead of *Local Machine*. | Double-click `WUIBlockerManager_certificate.cer` -> **Install Certificate** -> **Local Machine** -> **Place all certificates in the following store** -> **Trusted Root Certification Authorities** -> **OK** -> **Next** -> **Finish**. |
| `Certificate file 'WUIBlockerManager_certificate.cer' was not found.` | `create.ps1` has not been run yet. | Run `create.ps1` in the same folder first. |
| `Missing compiler: C:\Windows\Microsoft.NET\Framework...\csc.exe` | Missing .NET Framework 4.x installation or 32-bit-only OS. | Verify Windows 64-bit with .NET Framework 4.8 installed so both `Framework` and `Framework64` `v4.0.30319\csc.exe` exist. |
| `cannot be loaded because running scripts is disabled on this system` | PowerShell Execution Policy is set to `Restricted`. | Run `powershell -ExecutionPolicy Bypass -File .\install.ps1` or set `Set-ExecutionPolicy RemoteSigned -Scope LocalMachine`. |
| `Thankyouinstall.html` opens empty | `create.ps1` creates empty `.html` placeholders without writing HTML code. | Replace the files inside `Files\` with your own `Thankyouinstall.html` and `Thankyouuninstall.html`. |
| Windows Update still appears in Settings before reboot | Explorer and Settings cache policy keys in memory. | Restart your PC as prompted at the end of `install.ps1`. |

---

## Frequently Asked Questions

<details>
<summary><strong>1. Why does install.ps1 take noticeably longer than a basic registry script?</strong></summary>

`install.ps1` dynamically compiles 54 distinct `.exe` and `.dll` assemblies using both the 32-bit and 64-bit `.NET Framework v4.0.30319` C# compilers (`csc.exe`) and writes 135 additional `.cat`, `.xml`, `.inf`, `.ini`, and `.reg` files across 13 directories inside `C:\Program Files (x86)\WUI Blocker Manager`.
</details>

<details>
<summary><strong>2. Do install.ps1 or uninstall.ps1 use Windows Forms?</strong></summary>

No. Both scripts are 100% pure console PowerShell scripts with zero `System.Windows.Forms` references.
</details>

<details>
<summary><strong>3. Why did install.ps1 stay open instead of closing automatically on error?</strong></summary>

Both `install.ps1` and `uninstall.ps1` wrap execution in `try/catch` blocks with a `Pause-Exit` prompt (`Read-Host "Press Enter to exit"`), ensuring you can always read certificate instructions or diagnostic messages without forced console closures.
</details>

<details>
<summary><strong>4. How do I remove the self-signed certificate if I no longer need WUI Blocker Manager?</strong></summary>

Press `Win + R`, run `certlm.msc`, expand **Trusted Root Certification Authorities -> Certificates**, right-click **WUI Blocker Manager**, and select **Delete**.
</details>

<details>
<summary><strong>5. Is it safe to leave Windows Update disabled permanently?</strong></summary>

Disabling Windows Update stops automatic OS security patches. For best security hygiene, periodically run `uninstall.ps1`, reboot, install critical security patches on your own schedule, and re-run `install.ps1` afterward.
</details>

---

## Security & Responsible Use

- Always inspect PowerShell scripts before granting Administrator privileges.
- Generate your own local certificate using `create.ps1` rather than trusting unknown third-party root certificates.
- Use this utility only on machines you own or are explicitly authorized to administer.

---

## Changelog

### `v1.0.0` (2026)
- Initial release of **WUI Blocker Manager**.
- Added `create.ps1` for self-signed code signing certificate generation (`WUIBlockerManager_certificate.cer`) and Authenticode script signing.
- Added console-only `install.ps1` with `LocalMachine\Root` certificate verification, dual-architecture `csc.exe` compilation, 189 uniquely named multi-format files across 13 directories, 4-layer Windows Update blocking, and `Files\Thankyouinstall.html` launch.
- Added console-only `uninstall.ps1` for full folder cleanup, Settings & Service restoration, and `Files\Thankyouuninstall.html` launch.
- Added `autorun.inf`, `README.txt`, and `README.md`.

---

## License

This project is licensed under the **MIT License**.

```text
MIT License

Copyright (c) 2026 WUI Blocker Manager Contributors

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
```
