# DoubleClick — Minecraft Modpack Supply-Chain Campaign

> **Status:** Active / Ongoing as of June 2026  
> **Severity:** 🔴 HIGH — Credential Stealer · Crypto Miner · Backdoor  
> **Affected Platform:** Windows (Minecraft Java Edition, Fabric modloader)  
> **Confirmed Victims:** 3 (community server members, same modpack)

---

## TL;DR

A threat actor distributed a **trojanized Minecraft modpack** through a community game server.
The infected modpack contained a tampered Fabric mod (`ore_plus`) that silently installs a
multi-stage malware payload: a crypto miner, credential stealer, and a blockchain-resilient C2.

**If you downloaded a Minecraft modpack from a community server between December 2025 and
March 2026 and used the Modrinth App to install it — read this.**

---

## What is "DoubleClick"?

"DoubleClick" is the campaign name embedded by the operator in every C2 registration beacon.
It likely refers to the delivery method: users click to install a modpack via the Modrinth App —
and that single action silently deploys the full malware chain.

The campaign targets members of Minecraft community servers who trust modpack downloads
distributed by server staff or community channels.

---

## Attack Summary

| Stage | Description |
|---|---|
| **Delivery** | Modpack ZIP distributed via community server (Discord/direct link) |
| **Trigger** | Opening the `.mrpack` file in the Modrinth App (no Minecraft launch needed) |
| **Initial Payload** | Tampered `ore_plus` JAR executes `com.libmod.Detached` dropper |
| **C2 Resolution** | Operator UUID read from `lang.dat` → Polygon blockchain contract queried for live C2 domain |
| **Stage 2** | Fernet-encrypted binaries downloaded and deployed |
| **Persistence** | `RuntimeBroker.exe` watchdog as SYSTEM task (every 1 min), WinRE hook (survives Reset This PC) |
| **Miner** | XMRig 6.26.0 hollowed into `Notepad.exe`, mines XMR on `kryptex.network` |
| **Exfiltration** | SSH reverse tunnel to Russian bulletproof VPS; credentials, cookies, sessions |
| **Defense Evasion** | Windows Defender exclusions (entire `C:\Users\`), Firewall disabled |

---

## Repository Contents

| File | Description |
|---|---|
| [`IOCs.md`](./IOCs.md) | All Indicators of Compromise — hashes, IPs, domains, wallet |
| [`ATTACK_CHAIN.md`](./ATTACK_CHAIN.md) | Full technical attack chain and malware architecture |
| [`REMEDIATION.md`](./REMEDIATION.md) | How to detect and remove the infection |
| [`cases/README.md`](./cases/README.md) | Overview of 3 confirmed anonymous cases |
| [`cases/CASE-001.md`](./cases/CASE-001.md) | Case 001 — longest exposure, dual infection vector |
| [`cases/CASE-002.md`](./cases/CASE-002.md) | Case 002 — caught early by Malwarebytes |
| [`cases/CASE-003.md`](./cases/CASE-003.md) | Case 003 — full miner stats, re-infection mechanism detail |

---

## Quick Indicators — Am I Infected?

Check for any of the following on your system:

```
# Scheduled Tasks (run as Administrator in PowerShell)
Get-ScheduledTask | Where-Object { $_.TaskName -match "RuntimeBroker|WindowsUpdateTask|AlgorithmId" }

# Suspicious processes
Get-Process | Where-Object { $_.Path -match "Recovery\\OEM|IManagementEngine|Diagnostics\\Performance" }

# Defender exclusions (malware adds these)
(Get-MpPreference).ExclusionPath

# Suspicious file
Test-Path "C:\Recovery\OEM\WindowsEssentials\RuntimeBroker.exe"
Test-Path "C:\Recovery\OEM\RestoreApp.cmd"
```

If **any** of the above returns results — see [`REMEDIATION.md`](./REMEDIATION.md).

---

## Key Fact: "Reset This PC" Will NOT Help

The malware installs a **hook into the Windows Recovery Environment (WinRE)** via
`C:\Recovery\OEM\RestoreApp.cmd`. A "Reset this PC" using the built-in Windows recovery
**will re-infect the fresh installation automatically**.

> **→ Only a clean USB reinstall fully removes the infection.**

---

## Reporting

If you believe you've been affected by this campaign, consider reporting to:

- **BSI / CERT-Bund** (Germany): https://www.bsi.bund.de/meldestelle
- **abuse.ch MalwareBazaar**: https://bazaar.abuse.ch/upload/
- **VirusTotal**: https://www.virustotal.com
- **Your national CERT** — see https://www.first.org/members/teams/

---

## Timeline

| Date | Event |
|---|---|
| Dec 2025 | Earliest known related infection vector (separate campaign, same operator) |
| 25.03.2026 | First confirmed DoubleClick modpack victim |
| 27.03.2026 | Second confirmed victim |
| 28.03.2026 | Third confirmed victim |
| 20–21.05.2026 | First two victims discovered and remediated |
| 06.06.2026 | Third victim fully remediated |
| 06.06.2026 | This advisory published |

---

## Disclaimer

All victim information in this repository is **fully anonymized**. No personally identifiable
information (PII), usernames, hostnames, or identifying system details of affected individuals
are disclosed. Technical indicators (hashes, IPs, domains, wallet addresses) are published for
defensive and awareness purposes only.

---

*Analysis by: zero / Copilot Blue Team · June 2026*
