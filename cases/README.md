# Confirmed Cases — DoubleClick Campaign

> **Privacy note:** All victim information is fully anonymized. No names, hostnames,
> or identifying system details are disclosed.

---

## Summary

| Case | OS | Infection Date | Discovery | Duration Active | Status |
|---|---|---|---|---|---|
| [CASE-001](./CASE-001.md) | Windows 10/11 | 25.03.2026 | 20.05.2026 | ~56 days (DoubleClick) + prior | ✅ Remediated |
| [CASE-002](./CASE-002.md) | Windows 10 | 27.03.2026 | 28.03.2026 | ~35 minutes | ✅ Remediated |
| [CASE-003](./CASE-003.md) | Windows 11 | 28.03.2026 | 21.05.2026 | ~54 days | ✅ Remediated |

---

## Common Pattern

All three cases share:
- **Identical modpack** (`^Leas bum 1.0.0.mrpack`, SHA256: `F7D8DE049A7F71BCBD9EB5938C56777489D403A61068D31CA122C190A5393B0B`)
- **Identical binaries** (same SHA256 hashes for `RuntimeBroker.exe`, `PerfMonHost.exe`)
- **Same operator UUID** (`6ed773d7-038d-47f9-9419-8abba2132eec`)
- **Same mining pool and wallet**
- **Same C2 infrastructure**
- All were members of the same Minecraft community server

The modpack was distributed through a community server channel. All victims installed it
expecting a legitimate server modpack.
