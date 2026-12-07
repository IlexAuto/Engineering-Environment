# LS XGB (XEC/XEM, IEC) engineering standard — working draft

Status: **DRAFT rev 0.1, 2026-12-06** · Scope: LS Electric XGB IEC CPUs (measured on XEM-DxxxHP project type,
XG5000 4.82.1) · Origin: findings from the Cartoner project (CTN-DEV-6), kept free of machine-specific logic so the
folder can later be extracted into a dedicated standards repository (owner decision; no new remote created).

## Evidence classes (use exactly these)

| Class | Meaning |
|---|---|
| DOCUMENTED | Stated in an LS document (cite document, revision, page) — not yet reproduced |
| NATIVE-COMPILED | Reproduced by XG5000 itself (Check Program / size check / write summary); evidence recorded |
| SIMULATOR-QUALIFIED | Executed and observed in XG-SIM (not physical timing or physical memory behaviour) |
| HARDWARE-QUALIFIED | Observed on a physical CPU — **nothing in this draft has this class** |
| PROVISIONAL | Design rule or pattern verified only offline (host interpreter / analysis) |
| REJECTED | Tried and measured worse, or refused by the tool — do not use |

## Contents

| File | Topic |
|---|---|
| [CONSTRUCTS.md](CONSTRUCTS.md) | Supported / unsupported ST constructs and data-type restrictions (NC-001 … NC-017) |
| [COMPILER-EFFICIENCY-MATRIX.md](COMPILER-EFFICIENCY-MATRIX.md) | Measured native code cost per construct; efficient patterns and anti-patterns |
| [RETAINED-TRANSACTION-PATTERN.md](RETAINED-TRANSACTION-PATTERN.md) | P-RET-01 dual-bank retained configuration transaction |
| [../XG5000-AUTOMATION.md](../XG5000-AUTOMATION.md) | Desktop automation of XG5000, size measurement procedure, dialog/focus lessons |

Planned (not written yet): task ownership and cross-task exchange (P-TASK-01), XG-SIM qualification procedure,
C-more Micro integration, regression-test harness (host ST interpreter) guide, environment requirements.

## Known limitations of this draft

- All measurements come from one project type (XEM-DxxxHP) and one XG5000 version (4.82.1).
- Which memory figure the physical CPU enforces (size check "Max. 384 KB" vs write summary "Max. 1024 KB") is
  unresolved; plan against the size check (the smaller). The XEM CPU manual states "Program capacity 384KB" only.
- Retained-memory write atomicity at power loss is undocumented publicly; patterns assume it is **not** atomic.
