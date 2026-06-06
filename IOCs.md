# Indicators of Compromise — DoubleClick Campaign

> Last updated: 2026-06-06  
> All IOCs verified across 3 confirmed victim machines.

---

## Malware Binaries

| File (disguised as) | SHA256 | Size | Role |
|---|---|---|---|
| `RuntimeBroker.exe` | `F083EBD45A6C488274BD4A5F568EB8A6169BE47A745BEA92737E1E870C5A26FD` | 2.39 MB | Watchdog / SYSTEM persistence |
| `PerfMonHost.exe` | `044CE80C10F4507BA40847261B885829EEAFCA657E31FF68A228E584D40F6FA2` | 1.61 MB | Process hollowing injector |
| `app.pyd` | `6FF06C21DE8B085D664B8AA5FD0BC5E297664739019A08DCBD3FA4D75E016744` | 1.53 MB | Main Python payload |
| `python.exe` (orchestrator) | `CA60CF785B2314A6D6599ECED15BDF094E6DB171BEC996B97A70B995942C3C37` | 101 KB | Renamed Python interpreter |
| `dllhost.exe` (AlgorithmId variant) | `954612EDC607BA9FE7DEDAE23F10B1A8A6A794CC25BCD1DC6790B1971829C9EC` | 662 KB | Secondary backdoor component |

> ⚠️ **`RuntimeBroker.exe`, `PerfMonHost.exe`, and `dllhost.exe` hashes are IDENTICAL across all confirmed victims** — proving a single operator and single build.

---

## Infection Vector — Tampered Minecraft Mod

### `^Leas bum 1.0.0.mrpack` (Modpack)

| Attribute | Value |
|---|---|
| **SHA256** | `F7D8DE049A7F71BCBD9EB5938C56777489D403A61068D31CA122C190A5393B0B` |
| **Format** | Minecraft Modpack (`.mrpack` / ZIP) |
| **Distribution** | Community game server (private channel) |
| **Confirmed malicious** | ✅ All 3 victims had identical hash |

### `ore_plus-3.88.94.0_x2.jar` (Tampered Mod inside modpack)

| Attribute | Value |
|---|---|
| **Malicious SHA1** | `612d26749bba865be0d19147da55ff681d36d2da` |
| **Legitimate SHA1** | `43ec96cfab59885a6a6a12f8e445f088953efa8c` |
| **Modrinth mod** | "Ore Plus" by `wen-wen520` |
| **Note** | Official GitHub + Modrinth release is CLEAN. Only redistributed copies in community modpacks are tampered. |
| **Injected package** | `com.libmod.*` (Dropper, Obfuscation Oracle, RPC Helper) |
| **Modified entrypoint** | `fabric.mod.json` → `com.libmod.Libmod` |

---

## Related Infection Vector — Fake TinyTask Dropper

A secondary infection vector observed in one case (separate campaign, same operator):

| Attribute | Value |
|---|---|
| **File** | `tinytask.exe` (fake) |
| **SHA256** | `75E06AC5B7C1ADB01AB994633466685E3DCEF31D635EBA1734FE16C7893FFE12` |
| **Size** | 36,352 bytes (vs. legitimate 32,768 bytes) |
| **Source URL** | `https://github.com/Berniece-wq/tinytask/` (repo **DELETED**) |
| **Legitimate source** | `github.com/UltimateSolver/tinytask` |
| **Technique** | Complete recompile of TinyTask v1.77 with dropper code baked into `WinMain` |

---

## Network Infrastructure

### C2 Domain

| Indicator | Value |
|---|---|
| **Domain** | `v3.thisisafalsepositive.ru` |
| **CDN IPs** (Cloudflare) | `104.21.91.94`, `172.67.214.234` |
| **Status (as of 2026-06-06)** | HTTP 403 — domain live, possibly inactive |
| **Note** | Domain literally named to defeat blue-team triage. Resolved via blockchain. |

### C2 Endpoints (observed in `broker.log`)

| Path | Purpose |
|---|---|
| `/cdn/f3a7d1e9b5c2` | Version heartbeat (polled every 10 seconds) |
| `/cdn/b7e2f1d9c3a6` | Payload URLs / requirements |
| `/cdn/e/e9b2c7f4a8d1` | `dllhost.exe` payload download (677,888 bytes, Fernet-encrypted) |

### SSH Exfiltration VPS

| Indicator | Value |
|---|---|
| **IP** | `92.119.89.19` |
| **Port** | `22` (SSH) |
| **PTR** | `free.ds.melbicom.net` |
| **ASN** | Melbicom / Russia — bulletproof hosting |
| **Role** | Reverse SSH tunnel for active exfiltration |

### XMR Mining Pool

| Indicator | Value |
|---|---|
| **Pool** | `xmr.kryptex.network:7029` |
| **Resolved IP** | `142.132.131.238` (Hetzner DE) |
| **Algorithm** | RandomX (`rx/0`) |
| **XMRig version** | 6.26.0 |
| **Operator's XMR Wallet** | `45KU8RaHwRzC5NJY6HBALWZQ9dpwLjrMK8HYbk5svzHvLwC7W1QrxZb6bUop6FnDmYS3bHFCKg1MD28779yVKbwo6toBGAh` |

---

## Blockchain C2 — Polygon Smart Contract

The malware resolves its C2 domain from a **Polygon (MATIC) blockchain smart contract**.
This makes the C2 infrastructure immune to DNS-based takedowns.

| Attribute | Value |
|---|---|
| **Contract Address** | `0x9c0a507300fd902787bb193d80fca5ce6e1bff9a` |
| **Network** | Polygon (MATIC) Mainnet |
| **RPC used** | `https://rpc-mainnet.matic.quiknode.pro` (+ fallback list) |
| **Operator UUID** | `6ed773d7-038d-47f9-9419-8abba2132eec` |
| **Campaign env tag** | `"env":"DoubleClick"` |

> The operator can update the C2 domain by submitting a new blockchain transaction.
> No CERT takedown, no DNS block, no single point of failure.

---

## Disguised Process Names (on victim machines)

The malware uses **legitimate-sounding Windows process names** to blend in:

| Malicious Binary | Legitimate Windows Component It Impersonates |
|---|---|
| `RuntimeBroker.exe` (in `C:\Recovery\OEM\`) | Real `RuntimeBroker.exe` in `C:\Windows\System32\` |
| `PerfMonHost.exe` (in `Diagnostics\Performance\`) | Real performance monitor host |
| `python.exe` (in `IManagementEngine\`) | Impersonates Intel Management Engine component |
| `dllhost.exe` (in user AppData) | Real COM Surrogate host |
| `Notepad.exe` (hollowed) | Real Windows Notepad — hollowed to run XMRig |

---

## Defender Exclusions Added by Malware

The malware adds these Defender exclusions at **every boot**:

```
C:\Recovery\OEM
C:\Users\                    ← Entire user folder — Defender completely blind
C:\Windows\Microsoft.NET\Framework64\v4.0.30319\AddInProcess.exe
C:\Windows\Microsoft.NET\Framework64\v4.0.30319\AppLaunch.exe
C:\Windows\Microsoft.NET\Framework64\v4.0.30319\aspnet_compiler.exe
C:\Windows\Microsoft.NET\Framework64\v4.0.30319\InstallUtil.exe
C:\Windows\Microsoft.NET\Framework64\v4.0.30319\MSBuild.exe
C:\Windows\Microsoft.NET\Framework64\v4.0.30319\RegAsm.exe
```

---

## Scheduled Tasks Created by Malware

| Task Name | Principal | Trigger | Binary |
|---|---|---|---|
| `\RuntimeBroker` | SYSTEM (HIGHEST) | Every **1 minute** | `C:\Recovery\OEM\WindowsEssentials\RuntimeBroker.exe` |
| `\WindowsUpdateTask` | Current user (HIGHEST) | **At logon** | `[UserAppData]\Diagnostics\Performance\PerfMonHost.exe` |
| `\AlgorithmId` | SYSTEM (HIGHEST) | Every **4m 11s** | `[SystemAppData]\UseAttribute\AlgorithmId.exe` |

---

## VirusTotal Links

| File | VT Link |
|---|---|
| RuntimeBroker.exe | https://www.virustotal.com/gui/file/F083EBD45A6C488274BD4A5F568EB8A6169BE47A745BEA92737E1E870C5A26FD |
| PerfMonHost.exe | https://www.virustotal.com/gui/file/044CE80C10F4507BA40847261B885829EEAFCA657E31FF68A228E584D40F6FA2 |
| app.pyd | https://www.virustotal.com/gui/file/6FF06C21DE8B085D664B8AA5FD0BC5E297664739019A08DCBD3FA4D75E016744 |
| mrpack | https://www.virustotal.com/gui/file/F7D8DE049A7F71BCBD9EB5938C56777489D403A61068D31CA122C190A5393B0B |

---

*IOCs verified: 2026-06-06 — zero / Copilot Blue Team*
