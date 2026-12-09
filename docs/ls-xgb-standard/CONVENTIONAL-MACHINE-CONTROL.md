# Conventional machine-control development standard

Status: **rev 0.4 draft, 2026-12-09** · Origin: owner directives OD-070, OD-071 and CP2 (Cartoner project, CTN-LEAN-1). Part A2 added (twenty principles, universal vs Cartoner-specific).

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

## Part A2 — The twenty engineering principles (owner directive CP2, 2026-12-09)

**Status and how to use this part:**
- These principles are owner-approved; A1–A12 above remain valid.
- Each principle is stated **universally**, for any machine and any PLC.
- **Cartoner-specific values** (addresses, message numbers, program names) are kept apart in the last column. They are *instances* of the principle, not part of it.
- Cartoner values are PROVISIONAL unless the Cartoner repository records them as approved.

| # | Universal principle | Cartoner instance (machine-specific, PROVISIONAL) |
|---|---|---|
| P1 | **Conventional machine-specific architecture.** Programs are organised by machine function and readable by a technician (A1, A2). | 15 ordered scan programs, P_Main … P_HMI_Communication |
| P2 | **Manufacturer-native instructions and motion FBs first** (A3). No custom replacement where the manufacturer provides an instruction. | XBF-PN08B motion FBs; native one-shot, SET coil, word compare |
| P3 | **One program at a time**, each with owner acceptance before the next (A12). | P_Fault_Control is the first production program (CP2) |
| P4 | **Human maintainability without AI** is an acceptance criterion (A1). | technician guide; diagnostic display at the bottom of P_Fault_Control |
| P5 | **Centralised contiguous fault file:** one word block holds, in order, emergency-stop faults, immediate-stop faults, cycle-stop conditions, warnings and machine status. | `%MW1000–1011`: E-stop 1000–1001, immediate 1002–1003, cycle 1004–1006, warning 1007–1008, status 1009–1011 |
| P6 | **Bit position = message number:** `message = word × 16 + bit + 1`, with 0 = no message. One generated master table holds address, symbol, text, category, source, latching and stop action. | message n = `%MW(1000 + (n−1) div 16).((n−1) mod 16)`; table generated by `tools/lean1/fault_cp2.py` |
| P7 | **Common one-shot reset and file regeneration.** At the start of the fault program, one native one-scan pulse clears the whole file. The detection rungs then rewrite it in the same scan, so persistent faults relatch at once. No reset branch on individual fault rungs. | `FC_ResetPulse` from `Hmi_ResetReq` OR `In_ResetPB` |
| P8 | **One simple ladder rung per condition:** a source contact, NO or NC so that the bit is active-high whatever the electrical polarity, and a native SET coil (latched) or an ordinary coil (non-latched). | e.g. NC `EStop_CircuitOK` → (S) `F_EStopPressed` |
| P9 | **Independent stopping-category summations**, by word compare or bitwise OR, never by arithmetic addition. Computed after all detection rungs, so a persistent fault never drops its summation during a reset. | `Sum_EStop`, `Sum_ImmediateStop`, `Sum_CycleStop` (also `Sum_Warning`, `Sum_Status`) |
| P10 | **Master fault summation** = OR of the stopping-category summations only. Warnings and status never set it. | `Sum_MasterFault` |
| P11 | **Warnings and status are non-latched by default.** Exceptions need a written operational reason. Cycle-stop conditions are latched or not, per condition. | operator cycle-stop, downstream not ready, discharge full: non-latched |
| P12 | **Individual fault bits are available to the programs that need them**, for example an axis program reading its own drive-fault bit. Machine-control programs consume the summations, not the raw file. | axis programs read `F_*_AxN`; P_Cycle_Control reads `Sum_*` |
| P13 | **One writer, many readers.** The fault program is the only writer of the file bits and the summations. Other programs supply *source* signals. | sources such as `Ax1_DriveFault`, `Cyc_Running` |
| P14 | **Central horizontal ladder diagnostic display** at the very bottom of the fault program. Named contacts of the existing fault bits are placed side by side on consecutive simple rungs, grouped by category, as many per rung as fit without scrolling. Monitoring only: no control authority, no physical output, no effect on summations. | section 8 of P_Fault_Control; groups MASTER STOP SUMMARY … STATUS SUMMARY |
| P15 | **No parallel branches in monitoring-only display rungs.** Series contacts there are not a functional summation. | — |
| P16 | **Native compilation and memory measurement at every checkpoint** (A10, A11). Simulator capacity is not proof of hardware capacity. | ledger against 384 KiB / 256 KiB / 64 KiB and the 80 % target |
| P17 | **Explicit scan-order qualification.** Program execution order and the resulting one-scan delays are verified natively and documented, never assumed. | tree order observed in XG-SIM (B16) |
| P18 | **A fault reset never restarts the machine.** After a reset the machine stays stopped until a new, deliberate start command. | P_Cycle_Control requires a new START edge |
| P19 | **The safety system is independent.** The standard PLC follows the safety system's state and reports it; it never replaces, bypasses or resets it. | E-stop category messages 1–3 report safety-system inputs only |
| P20 | **Efficient HMI communication with local message storage.** The PLC sends numbers and packed bits in one contiguous read block. Message texts and colours live in the HMI. A communication loss must never leave stale "normal" status displayed as valid (A9). | read block `%MW1000–1015` (PROPOSED); C-more Micro message database |

**Source:** owner directive CP2 (Cartoner repository `docs/lean1/cp2/OWNER-DIRECTIVE-CP2-2026-12-09.txt`, section CP2-11, and requirements CP2-A…W in `docs/lean1/CTN-LEAN1-CP2-CAMPAIGN.md`).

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

| B22 | `%MWn.b` = `%MX(16n+b)`, bit 0 = LSB: writing the word sets the named BOOLs as expected | SIMULATOR-QUALIFIED (XG-SIM) | Cartoner evidence/CTN-LEAN-1/cp2-native-q Q0 |
| B23 | One-scan pulse: LD positive-transition contact `-|P|-` → coil, one pulse per request even when held (60 B per rung; `-(P)-` coil 72 B) | SIMULATOR-QUALIFIED | cp2-native-q Q1 |
| B24 | Contiguous word clear: `ARY_FLL(DATA 0, SRC array, INDX 0, LEN n)` (88 B); `GROUP_FILL` not offered for XEM. Help availability lines do not list XEM, yet it compiles and runs in XG-SIM | SIMULATOR-QUALIFIED | cp2-native-q Q2 |
| B25 | Clear-then-SET in the same scan: persistent conditions relatch and the later word-compare summation never drops (13 695 resets) | SIMULATOR-QUALIFIED | cp2-native-q Q6/Q7 |
| B26 | Category summation: `OR` (WORD, 2–8 inputs) → `NE(x,0)` to a variable, 64 B for two words | SIMULATOR-QUALIFIED | cp2-native-q Q8 |
| B27 | LD contact-only rung refused (`L0000`). Harmless termination: ordinary coil on one shared automatic BOOL, no duplicate-coil warning (the duplicate check covers direct %M/%I/%Q only) | NATIVE-COMPILED | cp2-native-q Q10b/c |
| B28 | Online LD monitoring shows each contact's own state even when an earlier series contact is off | SIMULATOR-QUALIFIED | cp2-native-q Q10a |
| B29 | Display width: about 7 contacts with 20-character names per rung at 100 % on a maximized 1920×1080 window | OBSERVED | cp2-native-q Q10d |
| B30 | STOP→RUN re-initialises the M area when "M area retain" is unticked (XG-SIM); cold/warm reset not testable in XG-SIM | SIMULATOR-QUALIFIED (partial) | cp2-native-q Q11 |
