# PLC and HMI regression testing techniques (offline)

Status: **DRAFT rev 0.2, 2026-12-07** · Topic 14 (OD-067 CP-R10) · Origin: Cartoner CTN-DEV-2…6 · Python 3.12.10,
`unittest`; full Cartoner regression 420 tests ≈ 25–28 min on the Shop PC. Class: PROVISIONAL (host) — host results
are never reported as native, simulator or hardware qualification.

## Qualification classes (keep separate in every report)

Host simulation · native compilation · XG-SIM execution · native HMI construction · simulated communication ·
physical PLC operation · physical Ethernet performance · physical motion operation.

## Techniques

1. **Host ST interpreter** (Cartoner `tools/stsim`): parses the same `.st` files that are entered natively, strict
   type checks, IEC timers on a host clock, overflow raises, VAR_IN_OUT copy-in/copy-out like XG5000 (NC-017),
   optional profiling. Load only the files a test needs (fast, isolates failures).
2. **Python model + ST cross-check:** an independent Python model of each subsystem; tests compare model and ST.
3. **Verbatim reference equivalence:** before any optimization, copy the current POU verbatim into
   `plc/reference/<ID>_V1`; the test runs old and new side by side and compares every output and global **every
   scan** over representative scenarios (including fault, edit, save, reject paths).
4. **Mutation check:** after a new test passes, deliberately break the behaviour it guards (remove pre-emption,
   swap a condition, drop a latch) and confirm the test fails; revert. Record the mutations in the evidence.
5. **Known defects as `expectedFailure`:** a found defect gets a failing test marked expected-failure until fixed;
   the fix flips it (the count of expected failures is part of the evidence line).
6. **Randomized invariant tests** with a fixed seed (thousands of scans): invariants instead of exact traces.
7. **Native-rule checker** over the generated native package (constructs the compiler rejects: NC-007, NC-009,
   NC-010, NC-012, NC-016, …) as a test, so a host-only construct cannot enter the native build unnoticed.
8. **Protocol mock:** Modbus TCP server around the interpreter, scripted panel client, scan hook to serve requests
   mid-scan → reproduces torn reads and ordering defects without hardware.
9. **Generated artefacts are tested for currency** (regenerate in memory and compare), with LF-normalized hashing
   so CRLF checkouts do not produce false differences.

## Evidence discipline

- Full regression output captured completely (not `tail`) with a header line: what, commit, UTC time, Python
  version, exact command; the `Ran N tests` / `OK` lines quoted in the report.
- Checkpoint commit **before** every long regression (usage-limit resilience); evidence committed after.
- Never accept an agent's "tests pass" without reading the evidence file and re-checking scope (diff stat).
