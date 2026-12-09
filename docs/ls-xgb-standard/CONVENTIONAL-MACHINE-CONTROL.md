# Conventional machine-control development standard

Status: **rev 0.3 draft, 2026-12-08** · Origin: owner directives OD-070 and OD-071 (Cartoner project, CTN-LEAN-1).

This file has two parts that must not be mixed:

- **Part A — Owner-approved design principles.** These are decisions of the machine owner. They apply to every project that adopts this standard, whatever PLC is used.
- **Part B — LS XGB hardware-specific findings.** These are techniques measured or observed on LS Electric XGB IEC CPUs (XEM-DxxxHP project type, XG5000 4.82.1). Each one carries its evidence class from [README.md](README.md). **A finding is not a proven standard until it is HARDWARE-QUALIFIED.**

---

## Part A — Owner-approved design principles

### A1. Human maintainability is a design requirement

The machine must be maintainable by qualified controls engineers and maintenance technicians **without AI assistance**. A design that meets every functional requirement but cannot be followed online by a technician does not meet the requirements.

Test for every design: for the standard troubleshooting questions ("why will the machine not start", "why did it stop", "why will this axis not move", "why is this output off"), a technician must reach the answer by monitoring named signals in one or two places.

### A2. Machine-oriented program organization

The program is organised by **machine function**, not by software layer:

- one central main program (or the native equivalent) shows the execution of the whole machine at a glance;
- one program per machine function (fault control, cycle control, each physical axis, coordinated motion, HMI communication, PLS, glue, and so on);
- program names state the machine function, for example `P_Axis_1_Flights`.

Separate programs do not automatically mean separate scheduled tasks. Additional tasks are used **only** when measured timing requirements justify them.

### A3. Preference for manufacturer-supplied instructions and blocks

Order of preference:

1. manufacturer-supplied instructions;
2. manufacturer-supplied function blocks (for example the motion-module function blocks);
3. conventional ladder or simple ST logic;
4. small reusable functions, where justified;
5. custom function blocks, only where justified.

### A4. Custom function blocks need a written justification

A custom function block is created only when it removes real duplication of non-trivial logic or encapsulates state that would otherwise be error-prone. The justification is written in the block header. Not acceptable as justification:

- "abstraction", "standardization" or "future flexibility" on their own;
- general-purpose application frameworks;
- hypothetical future functionality.

Standardize **recognizable programming patterns** (the same rung layout for every axis enable, the same latch/reset pattern for every fault), not software layers.

### A5. Central machine fault classification

One program owns machine fault classification, latching, reset conditions and machine-level stop requests. Stopping categories:

- emergency stop;
- immediate stop;
- cycle stop.

Warnings and normal machine status are separate, non-stopping categories. A fault reset never starts the machine. The standard PLC never replaces an independent safety function.

### A6. Packed, direct-addressed fault and status words

Faults, warnings and status are kept in one contiguous word file:

- each condition is an individually named bit at a direct memory address (where the PLC supports and qualifies it);
- a category is "active" when any of its words is non-zero, decided by simple word comparisons;
- each bit has exactly one writer;
- raw conditions and latched indications are separated where latching is required;
- the file is not duplicated without need.

The operator message number follows directly from the bit position, for example `MessageNumber = WordIndex × 16 + BitIndex + 1`, with 0 reserved for "no message". A master register (a documentation asset, not a runtime structure) lists for every bit:

- relative and absolute address, bit position, message number, symbolic name;
- operator text, category, source program;
- latching requirement, reset condition, required stopping response.

Message texts and display attributes are stored in the HMI, never as strings in the PLC.

### A7. Individual axis program ownership

Each physical axis has its own recognizable program, using native motion function blocks where appropriate. That program owns:

- enable and disable, axis fault detection and reset, overload monitoring;
- position reference and homing, jogging;
- camming and gearing;
- individual axis status and native motion command execution.

**Each axis has exactly one motion-command owner.**

### A8. Coordinated motion separation

One program owns the virtual master, coordinated start and stop, forward-only synchronization, electronic camming and resynchronization. It coordinates the axis programs through simple, clearly identified commands and status bits. It does not command axes directly.

### A9. Central HMI communication

One program owns the operator command interface, machine status publication, message selection and communication management. Machine-function programs own their own functions and outputs.

A loss of communication must be indicated **locally at the HMI**. An indication that depends on the PLC (backlight, PLC-driven screen change) is not sufficient. No stale "normal" status may remain displayed as valid after communication loss.

### A10. Incremental native compilation

Every program is compiled natively in the target tool as soon as it exists. Host simulation and estimates support the work but never replace a native compile.

### A11. Cumulative resource accounting

A resource ledger records, after every program:

- executable, upload and variable memory (MEASURED), cumulative and per program;
- the remaining margin to the engineering target (≤ 80 %) and to the hardware ceiling.

The verified hardware capacity is a hard ceiling, not an operating target. Projections are labelled as projections and never presented as measured or guaranteed.

### A12. Owner acceptance at program checkpoints

One production program at a time:

1. Define functional requirements.
2. Propose conventional PLC logic.
3. Obtain owner design acceptance.
4. Implement the native program.
5. Compile and measure resources.
6. Perform applicable functional testing.
7. Review human maintainability.
8. Obtain owner acceptance.
9. Proceed to the next program.

Approval of one program is not approval of the next. Research, documentation, isolated qualification experiments and independent review may run ahead of implementation.

---

## Part B — LS XGB hardware-specific findings (not yet standards)

Evidence classes as in [README.md](README.md). Nothing below is HARDWARE-QUALIFIED.

| # | Finding | Class | Evidence (Cartoner repository) |
|---|---|---|---|
| B1 | Named BOOLs can be declared at direct bit addresses (`%MX1600`, `%MW101.0`) in the global variable grid; 0 B of execution code. Bit numbering within the word not yet verified | NATIVE-COMPILED (compile only) | evidence/CTN-DEV-7/lean-s2/RESULTS.md, check C4 |
| B2 | 2-D whole-array assignment is refused (E0265); 1-D whole-array assignment is accepted and 6–9 × cheaper than an element loop | NATIVE-COMPILED / REJECTED | evidence/CTN-DEV-7/mo08-native, nx-experiments |
| B3 | A FUNCTION with an `ARRAY[0..15] OF WORD` input is accepted | NATIVE-COMPILED | lean-s2 check C2 |
| B4 | One FB type used for 4 identical units (FB_Sync ×4, 4 888 B) is 2.1 × smaller than the same logic written out 4 times (10 396 B); each extra instance of an axis FB costs ≈ 0.9 KB | NATIVE-COMPILED | lean-s2 variants S4a/S4b, A1/A4 |
| B5 | Writing a loop that only assigns constants out per axis made the code larger (+1 192 B), contrary to the general "unrolled is smaller" result for indexed STRUCT access | NATIVE-COMPILED | mo08-native S2 |
| B6 | Read-only STRUCT parameters as VAR_INPUT instead of VAR_IN_OUT save the copy-back (measured −2 968 B over 5 FB types) | NATIVE-COMPILED | mo08-native S3/S4 |
| B7 | Interlock rungs in LD compile to 0.46 × the execution code of the same logic in ST, but cost about 4 × the upload memory | NATIVE-COMPILED | evidence/CTN-DEV-7/lean-s1 |
| B8 | XPM motion function blocks (SRD, SVON, SVOFF, INC, STP, RST, SSSD, IST, ECON) compile without the XBF-PN08B in the I/O configuration; pin order and types not yet verified | NATIVE-COMPILED (compile only) | lean-s2 step 0 |
| B9 | An FB type that is declared but never called still costs its full code size | NATIVE-COMPILED | lean-s2 |

| B10 | Scan programs are listed under "Scan Program" and reordered with Move Up / Move Down; LS documents that they execute in tree order. Run-time order not yet observed | DOCUMENTED (SRC-011 p.3-39) + tool behaviour observed | evidence/CTN-LEAN-1/cp0-native |
| B11 | A PROGRAM cannot call another PROGRAM. LD has SBRT / CALL / RET, and a CALL to an SBRT in another program compiles on XEM (documented only for XGI; run-time behaviour unobserved). ST cannot hold SBRT | NATIVE-COMPILED (compile only) | cp0-native |
| B12 | `%MXn` and `%MW(n div 16).(n mod 16)` are the same bit for XG5000: a second variable on the same bit is refused; a WORD declared over its own named bits is accepted without warning | NATIVE-COMPILED (editor/compile) | cp0-native 2e |
| B13 | An ST program must contain at least one statement (empty or comment-only: E0174); `;` alone is accepted (12 B). An LD program needs at least one rung with a coil | NATIVE-COMPILED | cp0-native 2a |
| B14 | No native equivalent of a "file bit compare / first set bit" instruction was found for XEM. ENCO returns the highest set bit and flags an error on input 0 | DOCUMENTED (instruction manual V3.8, SRC-018) | docs/lean1/CTN-LEAN1-NATIVE-RESEARCH.md §3 |
| B15 | The C-more Micro shows a communication-error line on its own, but has no tag, timer or event that lets a screen react to the loss locally | DOCUMENTED (EA3-USER-M p.8-8; help) — physical check pending | docs/lean1/CTN-LEAN1-HMI-COMMLOSS.md |

| B16 | Scan programs execute in project-tree order (sequence counter 12 → 21 after Move Down) | SIMULATOR-QUALIFIED (XG-SIM; not XEM) | evidence/CTN-LEAN-1/bitsearch-native §5 |
| B17 | Bit search over a 12-word file, full behaviour (from-position, cycling): word loop + ENCO on the isolated lowest bit 2 960 B; plain ST bit loop 3 720 B; as FUNCTION 3 988 B + 252 B per call; as FB 4 516 B + 260 B per instance; ARY_CMP_NE + ENCO (first active only) 4 952 B. Category test on direct words: 616 B for five compares | NATIVE-COMPILED | bitsearch-native §2 |
| B18 | Generic `DECO` refused (E0166/E0202); `DECO_WORD` accepted. `ENCO` and `ARY_CMP_NE` accepted for XEM-DxxxHP; `SHR` accepts a variable count | NATIVE-COMPILED | bitsearch-native §3 |
| B19 | Comments count against upload memory: 15 placeholder programs with header comments = 13 528 B upload, 180 B exec | NATIVE-COMPILED | evidence/CTN-LEAN-1/cp1-native |
| B20 | Variables with a direct address (AT) do not count in "Auto allocated variables" | NATIVE-COMPILED | bitsearch-native BS0u |
| B21 | After "Write to PLC" to XG-SIM, XG5000 switches the simulator to RUN and starts monitoring by itself; verify the simulator identity before every write | observed (procedure lesson) | bitsearch-native §5 |
