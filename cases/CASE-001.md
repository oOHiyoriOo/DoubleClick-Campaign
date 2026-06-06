# Case 001 — Dual Infection, Longest Exposure

| Field | Value |
|---|---|
| **OS** | Windows 10 or 11 (64-bit) |
| **Infection date (DoubleClick)** | 25.03.2026 |
| **Discovery date** | 20.05.2026 |
| **DoubleClick active duration** | ~56 days |
| **Prior infection active** | ~5 months (December 2025 – May 2026) |
| **Status** | ✅ Remediated 20.05.2026 (partial) — reinstall recommended |

---

## What Made This Case Unique

This victim was hit by **two separate infections from the same operator**:

1. **Fake TinyTask dropper** — downloaded from a fake GitHub repository (`github.com/Berniece-wq/tinytask`, now deleted) in **December 2025**. This established initial access months before the Minecraft campaign.

2. **DoubleClick modpack** — the `^Leas bum 1.0.0.mrpack` was downloaded in **March 2026**, adding the full miner+backdoor chain on top of the pre-existing access.

The combination meant the operator had access to this machine for approximately **5 months** before discovery.

---

## Pre-Existing Infection (Fake TinyTask)

| Attribute | Value |
|---|---|
| **File** | `tinytask.exe` (trojanized) |
| **SHA256** | `75E06AC5B7C1ADB01AB994633466685E3DCEF31D635EBA1734FE16C7893FFE12` |
| **Downloaded from** | `github.com/Berniece-wq/tinytask` (repo **deleted**) |
| **First execution** | December 2025 |
| **Technique** | Complete TinyTask recompile (v1.77) with dropper code in `WinMain` |

The malicious binary was a **complete recompile** of TinyTask — not a patch. The version string,
build date, and manifest were all updated to appear as a plausible new version.

### What the Fake TinyTask Deployed

A separate backdoor component called `AlgorithmId.exe`:

| Attribute | Value |
|---|---|
| **Binary** | `AlgorithmId.exe` (662 KB) |
| **SHA256** | `954612EDC607BA9FE7DEDAE23F10B1A8A6A794CC25BCD1DC6790B1971829C9EC` |
| **Installed** | 25.03.2026 (same day as mrpack download — possibly triggered by mrpack) |
| **Path** | `C:\Windows\system32\config\systemprofile\AppData\Roaming\UseAttribute\` |
| **Task** | `\AlgorithmId` — SYSTEM, triggers every 4 minutes 11 seconds |
| **Purpose** | Watchdog / backdoor (purpose not fully determined) |

---

## Timeline

| Date | Event |
|---|---|
| Dec 2025 | Fake TinyTask downloaded and executed — initial compromise |
| 25.03.2026 | `^Leas bum 1.0.0.mrpack` downloaded |
| 25.03.2026 ~16:52 | `AlgorithmId.exe` deployed to SYSTEM profile |
| 12.05.2026 21:20 | XMRig miner chain planted (`PerfMonHost.exe` dropped) |
| 17.05.2026 13:35–13:37 | C2-triggered LOLBin execution cluster (PERFBOOST.EXE, APPVSHNOTIFY.EXE, INTEGRATOR.EXE, ADDINUTIL.EXE within 2 minutes) |
| 20.05.2026 16:22 | `Notepad.exe` hollowed with XMRig |
| 20.05.2026 16:42 | Infection discovered |
| 20.05.2026 16:49 | Initial remediation |
| 20.05.2026 ~18:30 | `AlgorithmId.exe` + all Defender exclusions removed |

---

## Defender Blind Spot

The malware added exclusions covering the **entire `C:\Users\` directory** — Defender was
completely blind to all user-profile data for the entire infection duration (~5 months).

> **Implication:** Any credentials, browser data, sessions, or files accessible to the user
> account must be considered fully compromised.

---

## Key Observation

The LOLBin execution cluster on 17.05.2026 — four legitimate .NET framework executables
firing within 2 minutes — was a **C2-triggered command execution event**, not normal system
behavior. This is consistent with an active operator remotely executing commands via the
established backdoor.

---

*Anonymized — no PII disclosed. Case documented for awareness purposes only.*
