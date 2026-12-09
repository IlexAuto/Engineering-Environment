# LS XGB (XEC/XEM, IEC) engineering standard — working draft

Status: **DRAFT rev 0.2, 2026-12-07** · Scope: LS Electric XGB IEC CPUs (measured on XEM-DxxxHP project type,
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

Added rev 0.2 (OD-067 CP-R10, 2026-12-07):

| File | Topic |
|---|---|
| [HMI-COMMUNICATION.md](HMI-COMMUNICATION.md) | Boolean packing, scaling, register blocks, ownership, Modbus transactions, polling, network budget, performance qualification |
| [HMI-MESSAGE-BANNER.md](HMI-MESSAGE-BANNER.md) | Numeric operator messages, master registry + generator, PLC arbitration, colour-coded banner |
| [CMORE-MICRO.md](CMORE-MICRO.md) | Native C-more Micro facts (4.51) and desktop-automation lessons |
| [REGRESSION-TESTING.md](REGRESSION-TESTING.md) | Host ST interpreter, equivalence, mutation, protocol mock, qualification classes |
| [SESSION-RECOVERY.md](SESSION-RECOVERY.md) | Interrupted-session prevention and recovery |
| [TASK-OWNERSHIP-PATTERN.md](TASK-OWNERSHIP-PATTERN.md) | P-TASK-01 task ownership, cross-task exchange, workload planning (PROVISIONAL) |

Added rev 0.3 (OD-071, 2026-12-08):

| File | Topic |
|---|---|
| [CONVENTIONAL-MACHINE-CONTROL.md](CONVENTIONAL-MACHINE-CONTROL.md) | **Part A: owner-approved conventional machine-control principles** (maintainability without AI, machine-oriented programs, manufacturer blocks first, justified custom FBs, central fault classification, packed direct-addressed fault words, axis program ownership, coordinated motion, central HMI communication, incremental native compile, cumulative resource ledger, owner checkpoints). Part B: LS-specific findings with their evidence class |

### CP-R10 topic map — qualified standard vs promising technique

| # | Topic | Where | Maturity |
|---|---|---|---|
| 1 | ST optimization patterns | COMPILER-EFFICIENCY-MATRIX R1–R7, CONSTRUCTS | **Standard** (NATIVE-COMPILED) |
| 2 | Native compiler memory benchmarks | COMPILER-EFFICIENCY-MATRIX | **Standard** (NATIVE-COMPILED) |
| 3 | Efficient Boolean communication | HMI-COMMUNICATION §1 | ST cost: standard; network effect: promising (calculated) |
| 4 | Numerical scaling conventions | HMI-COMMUNICATION §2 | Promising (design; DINT word order unverified) |
| 5 | Register block organization | HMI-COMMUNICATION §3 | Promising (calculated) |
| 6 | HMI communication ownership | HMI-COMMUNICATION §4 | Promising (host-tested protocol) |
| 7 | Modbus transaction optimization | HMI-COMMUNICATION §5 | Promising (calculated + host mock) |
| 8 | HMI polling strategies | HMI-COMMUNICATION §5 | Promising (panel behaviour unverified) |
| 9 | Numeric operator messages | HMI-MESSAGE-BANNER §1–2 | Arbiter compile/cost: standard; behaviour: promising (host) |
| 10 | Colour-coded banner | HMI-MESSAGE-BANNER §3 | Promising (simulator; comm-loss gap open) |
| 11 | Network budgeting | HMI-COMMUNICATION §5 | Promising (method) |
| 12 | Communication performance qualification | HMI-COMMUNICATION §6 | Procedure only (not executed) |
| 13 | C-more development/automation | CMORE-MICRO | Standard for the tool facts listed; automation: practice |
| 14 | PLC/HMI regression testing | REGRESSION-TESTING | Standard practice (host class only) |
| 15 | Interrupted-session recovery | SESSION-RECOVERY | Applied once successfully |

Planned: XG-SIM qualification procedure,
environment requirements.

## Known limitations of this draft

- All measurements come from one project type (XEM-DxxxHP) and one XG5000 version (4.82.1).
- Which memory figure the physical CPU enforces (size check "Max. 384 KB" vs write summary "Max. 1024 KB") is
  unresolved; plan against the size check (the smaller). The XEM CPU manual states "Program capacity 384KB" only.
- Retained-memory write atomicity at power loss is undocumented publicly; patterns assume it is **not** atomic.
