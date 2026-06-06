# Remediation Guide — DoubleClick Campaign

> **⚠️ CRITICAL: Do NOT use "Reset this PC" — it will re-infect the fresh install.**
> Only a bootable USB reinstall fully cleans this infection.

---

## Quick Check — Am I Infected?

Run these in **PowerShell as Administrator**:

```powershell
# 1. Check for malicious scheduled tasks
Get-ScheduledTask | Where-Object { $_.TaskName -match "RuntimeBroker|WindowsUpdateTask|AlgorithmId" } | Select-Object TaskName, TaskPath, State

# 2. Check for watchdog binary
Test-Path "C:\Recovery\OEM\WindowsEssentials\RuntimeBroker.exe"
Test-Path "C:\Recovery\OEM\RestoreApp.cmd"

# 3. Check for WinRE hook
Test-Path "C:\Windows\Setup\Scripts\SetupComplete.cmd"

# 4. Check Defender exclusions (look for C:\Users\ or C:\Recovery\OEM)
(Get-MpPreference).ExclusionPath
(Get-MpPreference).ExclusionProcess

# 5. Check for suspicious processes
Get-Process | Where-Object { $_.Path -match "Recovery\\OEM|IManagementEngine|Diagnostics\\Performance\\PerfMonHost" } | Select-Object Name, Id, Path

# 6. Check for hollowed Notepad (Notepad eating CPU is suspicious)
Get-Process notepad -ErrorAction SilentlyContinue | Select-Object Id, CPU, WorkingSet
```

---

## Step-by-Step Remediation

### Phase 1 — Kill Active Malware

```powershell
# Kill orchestrator and miner chain
Stop-Process -Name "RuntimeBroker" -Force -ErrorAction SilentlyContinue
Stop-Process -Name "python" -Force -ErrorAction SilentlyContinue
Stop-Process -Name "PerfMonHost" -Force -ErrorAction SilentlyContinue
Stop-Process -Name "notepad" -Force -ErrorAction SilentlyContinue
Stop-Process -Name "dllhost" -Force -ErrorAction SilentlyContinue
Stop-Process -Name "AlgorithmId" -Force -ErrorAction SilentlyContinue
```

### Phase 2 — Remove Scheduled Tasks

```powershell
Unregister-ScheduledTask -TaskName "RuntimeBroker"    -Confirm:$false -ErrorAction SilentlyContinue
Unregister-ScheduledTask -TaskName "WindowsUpdateTask" -Confirm:$false -ErrorAction SilentlyContinue
Unregister-ScheduledTask -TaskName "AlgorithmId"       -Confirm:$false -ErrorAction SilentlyContinue
```

### Phase 3 — Remove Malware Files

```powershell
# Main watchdog directory
Remove-Item -Recurse -Force "C:\Recovery\OEM\WindowsEssentials\" -ErrorAction SilentlyContinue

# WinRE hook (CRITICAL — this is what survives Reset This PC)
Remove-Item -Force "C:\Recovery\OEM\RestoreApp.cmd"    -ErrorAction SilentlyContinue
Remove-Item -Force "C:\Recovery\OEM\ResetConfig*.xml"  -ErrorAction SilentlyContinue
Remove-Item -Force "C:\Recovery\OEM\AfterImageApply*.cmd" -ErrorAction SilentlyContinue

# Orchestrator directory (in user AppData)
Remove-Item -Recurse -Force "$env:LOCALAPPDATA\Microsoft\Windows\IManagementEngine\" -ErrorAction SilentlyContinue

# Injector (in user AppData)
Remove-Item -Force "$env:LOCALAPPDATA\Microsoft\Windows\Diagnostics\Performance\PerfMonHost.exe" -ErrorAction SilentlyContinue

# AlgorithmId variant (SYSTEM profile)
Remove-Item -Force "C:\Windows\system32\config\systemprofile\AppData\Roaming\UseAttribute\AlgorithmId.exe" -ErrorAction SilentlyContinue

# INetworkService directory
Remove-Item -Recurse -Force "$env:LOCALAPPDATA\Microsoft\Windows\INetworkService\" -ErrorAction SilentlyContinue

# SetupComplete hook
Remove-Item -Force "C:\Windows\Setup\Scripts\SetupComplete.cmd" -ErrorAction SilentlyContinue

# broker.log (C2 activity log — keep a copy as evidence if needed)
Remove-Item -Force "C:\Recovery\OEM\broker.log" -ErrorAction SilentlyContinue

# Modpack (infection source)
# Find and remove ^Leas bum 1.0.0.mrpack from Downloads folder
Get-ChildItem "$env:USERPROFILE\Downloads" -Filter "*Leas bum*" | Remove-Item -Force
```

> **Note on `broker.log`:** If you want to keep evidence, copy it first:
> ```powershell
> Copy-Item "C:\Recovery\OEM\broker.log" "$env:USERPROFILE\Downloads\broker_evidence.log"
> ```
> This file may be SYSTEM-locked. If so, use:
> ```powershell
> takeown /f "C:\Recovery\OEM\broker.log"
> icacls "C:\Recovery\OEM\broker.log" /grant "Administrators:F"
> ```

### Phase 4 — Remove Defender Exclusions

```powershell
# Remove all exclusions added by malware
Remove-MpPreference -ExclusionPath "C:\Recovery\OEM"          -ErrorAction SilentlyContinue
Remove-MpPreference -ExclusionPath "C:\Users"                 -ErrorAction SilentlyContinue
Remove-MpPreference -ExclusionProcess "AddInProcess.exe"      -ErrorAction SilentlyContinue
Remove-MpPreference -ExclusionPath "C:\Windows\Microsoft.NET\Framework64\v4.0.30319\AddInProcess.exe"   -ErrorAction SilentlyContinue
Remove-MpPreference -ExclusionPath "C:\Windows\Microsoft.NET\Framework64\v4.0.30319\AppLaunch.exe"      -ErrorAction SilentlyContinue
Remove-MpPreference -ExclusionPath "C:\Windows\Microsoft.NET\Framework64\v4.0.30319\aspnet_compiler.exe"-ErrorAction SilentlyContinue
Remove-MpPreference -ExclusionPath "C:\Windows\Microsoft.NET\Framework64\v4.0.30319\InstallUtil.exe"    -ErrorAction SilentlyContinue
Remove-MpPreference -ExclusionPath "C:\Windows\Microsoft.NET\Framework64\v4.0.30319\MSBuild.exe"        -ErrorAction SilentlyContinue
Remove-MpPreference -ExclusionPath "C:\Windows\Microsoft.NET\Framework64\v4.0.30319\RegAsm.exe"         -ErrorAction SilentlyContinue

# Verify exclusions are clean
(Get-MpPreference).ExclusionPath
(Get-MpPreference).ExclusionProcess
```

### Phase 5 — Re-enable Windows Firewall

```powershell
Set-NetFirewallProfile -Profile Domain,Public,Private -Enabled True
Get-NetFirewallProfile | Select-Object Name, Enabled
```

### Phase 6 — Full Defender Scan

```powershell
Start-MpScan -ScanType FullScan
```

---

## ⚠️ After Remediation — Mandatory Steps

Even after completing the above, **assume full credential compromise** if the machine
was infected for more than a few hours. The malware had SSH access and specifically
targets credential stores.

**Change all passwords for:**
- [ ] Browser-saved passwords (Chrome, Edge, Opera, Brave, Firefox)
- [ ] Steam account
- [ ] Epic Games account
- [ ] Riot Games / Valorant account
- [ ] EA / Origin account
- [ ] Discord account
- [ ] Email accounts
- [ ] Any banking or financial sites logged into on this machine

**Revoke active sessions:**
- Discord: Settings → Devices → Log Out All Known Devices
- Steam: Settings → Security → Deauthorize All Other Devices
- Browser: Sign out of all Google/Microsoft/etc. accounts, revoke trusted devices

---

## Nuclear Option — Clean Reinstall (Strongly Recommended)

Given the WinRE hook and 5+ months of potential access in some cases, a clean reinstall
is the only way to be certain the system is clean.

**IMPORTANT: Do NOT use "Reset this PC" — it re-installs the malware via the WinRE hook.**

### Correct procedure:
1. Create a Windows installation USB using the [Media Creation Tool](https://www.microsoft.com/software-download/windows11)
2. Boot from the USB
3. Delete ALL existing partitions during install (format everything)
4. Install fresh Windows on the formatted drive
5. After install, change all passwords listed above before logging into any accounts

---

## Reporting

If you were affected, please report the infrastructure to help get it taken down:

| Target | Where to report |
|---|---|
| `v3.thisisafalsepositive.ru` (C2 domain) | [Cloudflare Abuse](https://www.cloudflare.com/abuse/) |
| `92.119.89.19` (SSH VPS, Melbicom RU) | [Melbicom Abuse](https://melbicom.net/) |
| `142.132.131.238` (XMR pool, Hetzner DE) | [Hetzner Abuse](https://www.hetzner.com/legal/abuse) |
| Polygon contract `0x9c0a507...` | [abuse.ch](https://abuse.ch) · [VirusTotal](https://www.virustotal.com) |
| Fake TinyTask GitHub repo | [GitHub DMCA/Abuse](https://github.com/contact/report-abuse) |
| BSI / CERT-Bund (Germany) | https://www.bsi.bund.de/meldestelle |

---

*Remediation guide: zero / Copilot Blue Team — 2026-06-06*
