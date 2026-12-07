# PLC ↔ HMI communication over Modbus TCP — patterns, budget, qualification

Status: **DRAFT rev 0.2, 2026-12-07** · Origin: Cartoner CTN-DEV-6 (CTN-COMM-1, CP-R5 audit, CP9 host Modbus mock) ·
Topics (OD-067 CP-R10): 3 Boolean communication, 4 numerical scaling, 5 register blocks, 6 ownership, 7 Modbus
transaction optimization, 8 polling, 11 network budget, 12 performance qualification.

Evidence classes as in [README.md](README.md). **Nothing here is HARDWARE-QUALIFIED or measured on a network.**
Numbers are CALCULATED from Modbus frame formulas and cross-checked against the byte counts of a host Modbus TCP
mock (0 mismatches) → class PROVISIONAL. Tooling: Python 3.12.10, host mock (Cartoner `tools/modbus_mock/`).

## 1. Qualified vs promising

| Rule | Class | Basis |
|---|---|---|
| Minimize **transactions/s**, not bytes; bandwidth is irrelevant on 100 Mb/s for panel traffic | PROVISIONAL (calculation) | per-tag worst case ≈ 57 kB/s ≈ 0.5 % of 100 Mb/s; transactions 432/s vs 12/s |
| Pack HMI status bits into WORDs; let the panel address bits inside holding registers | PROVISIONAL | 381 bit tags → 34 words, ride in the numeric block reads at zero extra transactions |
| In ST, build/consume packed words with WORD logic, not BOOL expressions | NATIVE-COMPILED | `wA := wA OR 16#0001;` 49 B vs `bA := bB AND NOT bC;` 162 B ([COMPILER-EFFICIENCY-MATRIX.md](COMPILER-EFFICIENCY-MATRIX.md)) |
| Do **not** map HMI bits to Modbus coils on XEM | PROVISIONAL (design) | default XEM coil map points at physical %IX/%QX (Cartoner RSK-26) — writing coils could reach outputs |
| Contiguous per-screen register blocks, read through small gaps (≤ 16 registers) | PROVISIONAL | a 40-word stride with 5-word holes: 44 → 6 tx/s per poll for one screen |
| Single writer per word; HMI writes only request words; PLC validates every change | PROVISIONAL (design, host-tested protocol) | ARCH-011-style staged command protocol, 420 host tests |
| Panel grouping behaviour, inactive-screen polling, retries, XEM server capacity | **UNVERIFIED** | not in the C-more Micro help; needs Wireshark on site (§6) |

## 2. Data types and scaling (topic 4)

- Interface types: 16-bit UINT and 32-bit DINT only; **no REAL, no strings** on the interface. Texts live in the HMI
  (numeric message IDs, see [HMI-MESSAGE-BANNER.md](HMI-MESSAGE-BANNER.md)).
- Scaling: integer engineering units with implied decimals (e.g. rate × 10); the PLC converts; the panel shows the
  same implied decimals. Positions use integer machine units with explicit modulo arithmetic (`MOD` truncates on XGB:
  normalise negatives explicitly).
- DINT word order across Modbus is **unverified until tested** with 16#12345678 and −2 on the real driver; until then
  no DINT is used for an operator decision. A word-order swap is not detected by echo/confirmation schemes that send
  the value back through the same mapping — test with an asymmetric pattern.
- Multiword values must be read in one transaction (block reads guarantee it, per-tag reads do not).
- Every panel-entered value is range-checked in the PLC **before any arithmetic on it** (a 16-bit selection
  multiplied by 256 overflowed in Cartoner CP9-F3).

## 3. Register block organization (topic 5)

| Block | Content | Writer | Poll class |
|---|---|---|---|
| requests (low addresses) | heartbeat, command code/args/id, request bit words, selections | HMI only | event / heartbeat |
| status + acknowledgement | machine state, permissives, link, banner words, ack block | PLC only | A (every screen) |
| per-equipment blocks | fixed stride per axis/unit | PLC only | S (own screen) |
| editors / diagnostics | values for edit screens | PLC only (edits go through requests) | C (on demand) |
| reserve | gaps for growth inside each block | — | — |

Rules: keep class A small and contiguous; one block per screen where possible; reserve space at block ends, not in
the middle; never finalize production addresses before the panel driver's base/offset convention is verified.

## 4. Ownership and command rules (topic 6)

1. One writer per word (PLC or HMI, never both). The PLC does not echo into HMI-owned words (a heartbeat the PLC
   never writes may keep a panel-written value — define who owns it).
2. Commands are edge/ID based: HMI writes args, then the command ID; the PLC acknowledges with an ack block written
   **payload first, AckId last**; the client trusts payload only together with the AckId it waits for (protects
   against reads served mid-scan — service point of the Modbus server in the scan is UNVERIFIED).
3. STOP is independent: never blocked by a staged request (stop wins, discards the staged request), needs no access
   level, and has a hard-wired / safety path outside the HMI (HMI STOP is not a safety function).
4. Configuration changes only through staged, PLC-validated requests with CANCEL; no direct writes into retained
   configuration; additional Modbus clients read-only unless decided otherwise.
5. Access level must have a defined writer (Cartoner CTN-D-ACC-01: a never-written level variable silently blocks all
   gated commands).

## 5. Polling and budget (topics 7, 8, 11)

Method (reusable): list every tag with address, type, screen and poll class → group into maximal blocks (≤ 125
registers FC03) with gap bridging → transactions per poll per screen → tx/s at the poll interval → bytes with
Modbus TCP ADU (+54 B Ethernet/IP/TCP overhead per frame). Compare per-tag, strict-block and gap-bridged layouts.

| Cartoner result (per panel, 0.5 s poll, CALCULATED) | tx/s | B/s |
|---|---|---|
| per-tag worst case | 432 | ≈ 57 k |
| contiguous blocks | 22 | ≈ 3 k |
| gap-bridged blocks (recommended) | 12 peak, 4–6 normal | < 2 k |

Capacity is limited by the PLC Modbus server's request-service capacity and its scan-time cost (UNVERIFIED,
manufacturer question), not by bandwidth. Event-driven writes; a periodic heartbeat; keep the always-polled set small
so the result is acceptable whether or not the panel polls inactive screens.

## 6. Performance qualification procedure (topic 12) — physical, needs owner authorization

1. Safe non-motion state; isolated switch with mirror (SPAN) port; Wireshark on the mirror port only (passive).
2. Capture `tcp port 502` ≥ 60 s per screen: requests/s, function codes, quantities, response times.
3. PLC scan time and task overrun counters (read-only monitor) with and without the panel.
4. Cable pull 10 s and restore: panel error display, retries, recovery time, PLC link flag.
5. Accept when every screen ≤ 2 × its estimate and scan/task limits hold; otherwise analyse before acceptance.

Host pre-qualification (no hardware): a Modbus TCP mock server around the host ST interpreter plus a scripted panel
client reproduces protocol defects (torn acknowledgement reads, ignored CANCEL, overflow, word-order swap) — see
[REGRESSION-TESTING.md](REGRESSION-TESTING.md).
