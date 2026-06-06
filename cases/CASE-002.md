# Case 002 — Caught Early, Minimal Exposure

| Field | Value |
|---|---|
| **OS** | Windows 10 Home (64-bit) |
| **Infection date** | 27.03.2026 ~19:39 |
| **Discovery date** | 28.03.2026 ~14:12 |
| **Active C2 duration** | ~35 minutes |
| **Status** | ✅ Active malware removed 28.03.2026 by Malwarebytes |

---

## What Made This Case Unique

This was the **shortest-exposure victim** in the campaign. The user installed
**Malwarebytes** the day after noticing something was wrong, and the scanner terminated
active malware components after approximately **35 minutes of C2 activity**.

For comparison, the other two victims had months of active exposure.

**`broker.log` size: 311 KB** (vs. 82 MB for the longest-exposure victim) — directly
reflecting the short C2 active window.

---

## Timeline

| Date | Time | Event |
|---|---|---|
| 27.03.2026 | ~19:39 | `^Leas bum 1.0.0.mrpack` opened in Modrinth App — infection begins |
| 28.03.2026 | ~14:12 | User installs Malwarebytes, scan initiated |
| 28.03.2026 | ~14:47 | Malwarebytes terminates active malware components (~35 min C2 window) |
| 06.06.2026 | — | Full cleanup completed (persistence artifacts removed) |

---

## Infection Confirmed — Shared IOCs

Despite the short window, all campaign IOCs matched:

| IOC | Confirmed |
|---|---|
| `^Leas bum 1.0.0.mrpack` SHA256 | ✅ Identical to all other victims |
| `RuntimeBroker.exe` SHA256 | ✅ Identical |
| `PerfMonHost.exe` SHA256 | ✅ Identical |
| Operator UUID `6ed773d7-...` | ✅ Identical |
| C2 `thisisafalsepositive.ru` | ✅ Active in broker.log |
| SSH tunnel to `92.119.89.19` | ✅ Confirmed connection |

---

## Remaining Artifacts (found during full cleanup on 06.06.2026)

Even though Malwarebytes removed the active components, **persistence artifacts remained**:

| Artifact | Found | Removed |
|---|---|---|
| `AfterImageApply_*.cmd` (WinRE hook) | ✅ | ✅ |
| `ResetConfig_*.xml` (WinRE config) | ✅ | ✅ |
| `broker.log` (C2 activity log, SYSTEM-locked) | ✅ | ✅ |
| `^Leas bum 1.0.0.mrpack` | ✅ | ✅ |
| Scheduled Tasks | ✅ | ✅ |
| Defender Exclusions | ✅ | ✅ |

> **`broker.log` was SYSTEM-locked** — required `takeown` + `icacls /grant Administrators:F`
> to delete. Important to know if you encounter this during cleanup.

---

## Lessons Learned

- **Malwarebytes caught the active components quickly** — real-time protection would likely
  have prevented the infection entirely.
- **Persistence artifacts survive AV cleanup** — a full manual check is required even after
  AV reports clean. The WinRE hook (`AfterImageApply.cmd`) was still present weeks later.
- **35 minutes of C2 access is not nothing** — the SSH tunnel was confirmed active. Treat
  credential compromise as possible even in short-exposure cases.

---

*Anonymized — no PII disclosed. Case documented for awareness purposes only.*
