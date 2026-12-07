# P-TASK-01 — task ownership and cross-task data exchange (XGB IEC, fixed-cycle + scan program)

Status: **DRAFT rev 0.2, 2026-12-07, PROVISIONAL** (host static analysis + host workload counts; nothing measured on a
CPU) · Origin: Cartoner CTN-DEV-6 CP6 (`docs/CTN-TIMING-1.md`, `tools/cp6_task_workload.py`). Registered facts used:
XEM CPU manual SRC-005 V2.6 — task types, priorities and pre-emption (p.1-13/1-14), fixed-cycle detection delay
≤ 1 ms (p.1-8), basic instruction 40 ns/step (p.3-8), direct I/O ≈ 1–2 ms on an expansion module (p.2-17).

## Rules

1. **One writer per global** (task and POU named in an ownership matrix). Two writers only by explicit design
   (e.g. a re-arm flag set by one task, cleared by the other) and documented.
2. **Fast task = minimal, bounded work:** fixed loop bounds, no transactions, no CRC over large data, no HMI work.
   Count statements/FB calls/copies per call on the host from the first prototype and track the growth (Cartoner:
   +46 % between design and implementation went unnoticed until CP6).
3. **Main program is free-running** unless a cyclic task is configured: filters and timeouts counted "in scans" have
   no fixed time base — use timers or scan-time-independent logic.
4. **Exchange by size class:**
   - single ≤ 32-bit word written with one store: plain global (atomicity of a 32-bit store under pre-emption is
     UNVERIFIED for XGB — keep consequences diagnostic-only or self-correcting until verified);
   - 64-bit values and multi-field records: **seqlock** (writer: seq odd → data → seq even; reader: read seq, copy,
     re-read seq, retry/keep last on mismatch) or a generation word; never whole-STRUCT copy-back of shared data;
   - the higher-priority task may write without a lock only if the lower-priority task never pre-empts it
     (true for fixed-cycle over scan program per SRC-005 p.1-14) — document this as a condition.
5. **Functions called from both tasks:** re-entrancy under pre-emption is UNVERIFIED on XG5000; keep such functions
   pure (no static state) and list them.
6. **Peaks belong in the main program and must be spread:** CRCs over large retained data, configuration saves and
   applies are split over several scans (the scan watchdog default/range is UNVERIFIED — design for a margin).
7. **Prepare on change, not every scan:** derived tables, display strips and validity checks recomputed only when
   their inputs change (sequence/CRC of the source) — Cartoner full-I/O scan ≈ 23 400 statements, mostly
   unchanged recomputation.

## Planning formula (coefficients UNVERIFIED until calibrated on the CPU)

    t_call = N_stmt·a + N_FB·b + N_FUN·c + N_loop·d + N_copy·e + Σ t_native
    U_fast = t_fast,mean / T_fast            T_scan ≈ t_main / (1 − U_fast) + t_END + t_comm

Calibrate a…e with a calibration POU on the physical CPU (owner-authorized, read-only monitoring, person on site).
Proposed pass criteria: fast task ≤ 70 % of its period; no overrun over 10 min; peak scan ≤ 50 % of the watchdog.
XG-SIM timing is not evidence (help SRC-011 p.16-44).
