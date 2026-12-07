# P-RET-01 — Dual-bank retained configuration transaction

Class: **PROVISIONAL** — verified by software fault injection on a host ST interpreter with NC-017 semantics
(Cartoner `tests/offline/test_ci_config_integrity.py`, 2026-12-06); native compilation pending; **no physical
power-loss qualification** (retained-write atomicity is undocumented: treat it as non-atomic and unordered within
a scan).

## Problem

A configuration held in two retained banks must survive an interruption at any instant, and the bank that is
committed must be exactly the content that passed validation. Two defects seen in practice:

1. *Validate one copy, write another* — validation on a request edge, but the write copies the live working
   buffer some scans later, after an operator or another routine has changed it.
2. *Single-scan whole-bank write* with the validity marker written early; with VAR_IN_OUT copy-out (NC-017) the
   in-POU order of field writes does not decide the order in retained memory anyway. Also: choosing the target
   bank by generation alone lets an *invalid* bank with a stale high generation displace the only valid bank.

## Pattern

```
Bank layout: Magic, Schema, Generation, <content…>, Crc (Crc LAST in the CRC order and in the copy order)

On the request edge (only when idle):
    snapshot := working        (private: FB instance data, or a staging global with a single gated writer)
    stamp Magic/Schema/Generation (= newest VALID generation + 1)
    valCrc := CRC(snapshot);  validate(snapshot)  -> reject (error) if invalid
    snapshot.Magic := 0;  snapshot.Crc := 0
    target := the bank that is NOT the newest valid bank
One step per call:
    S1 target.Magic := 0; target.Crc := 0
    S2 target.<content, Generation> := snapshot     (markers still 0)
    S3 target.Magic := MAGIC
    S4 target.Crc := valCrc                         (LAST)
    S5 read back: Magic/Schema ok AND CRC(target) = valCrc AND target.Generation = expected
       -> success: switch the active bank; else error, previous bank stays active
Requests arriving during S1..S5: refused and reported (never queued silently, never overwrite the snapshot).
Load: select the valid bank (Magic, Schema, CRC) with the highest generation; none valid -> no configuration
      (never substitute defaults).
```

Why each step is in its own call: under copy-in/copy-out the whole bank is written back at the end of each call;
with one change per call, an interruption leaves the target either invalid (Magic 0 or CRC mismatch) or complete,
and the other bank untouched. Rewriting unchanged words during a copy-out is harmless under the conservative model.

## Memory notes (measured unit costs, see the matrix)

- Write the validated CRC at S4 instead of recomputing it: a CRC FUNCTION with a STRUCT parameter costs a full
  element-wise parameter copy per call site (≈ 3.4 KB for 26 fields).
- Do not re-copy the working buffer at S2 (≈ 2 KB per 26-field copy) — write the snapshot.
- Share one CRC call site per bank between load, target selection and read-back.
- Prefer direct access to the retained banks (R7) over VAR_IN_OUT where the owning FB is unique.

## Verification checklist (software)

Mutation of the working buffer before every step and on every call; interruption after every step, with and
without a torn target; requests during the transaction; read-back failure; invalid content; corrupt CRC, wrong
schema/version, wrong magic, invalid content in a bank; both banks invalid; both valid with equal generation; an
invalid bank with a stale maximal generation; repeated saves; restart recovery. Run the suite against the old
implementation to show that it detects the defects.

## Hardware qualification still required

Power interruption at each step on the physical CPU, including during the retained copy-out, and behaviour of
retained data after download / cold restart. Until then, classify as PROVISIONAL.
