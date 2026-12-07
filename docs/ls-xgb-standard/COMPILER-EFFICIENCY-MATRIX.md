# Compiler-efficiency matrix (XG5000 4.82.1, XEM-DxxxHP)

Metric: **Check Program with "Check program size (Cannot online-edit)"**, execution-code bytes against "Max. 384 KB"
(≈ 1.7 × the write-to-XG-SIM summary figure). Method: 20 identical statements in a test program of a disposable
measurement copy, difference to the baseline body ÷ 20. Class of every row: **NATIVE-COMPILED** (Cartoner
evidence `evidence/CTN-DEV-6/native/xg5000-mem-opt/cal-*-messages.txt`, 2026-12-06). Values are bytes of
execution code; they are project-independent increments, not absolute sizes.

## Unit costs

| Construct | B / statement | Note |
|---|---|---|
| `dA := dB + dC;` (DINT) | 59 | |
| `lA := lB + lC;` (LINT) | 75 | LINT ≈ +25–35 % over DINT |
| `dA := dB * dC / 1000;` | 112 | |
| `lA := lB * lC / 1000000;` | 153 | |
| `lA := DINT_TO_LINT(dB);` | 55 | |
| non-indexed STRUCT field (global or local) | 49–55 | same as a scalar |
| `x[3].f` (constant index) | 49 | |
| `x[i].f` (**variable index**) | **165** | +≈ 115 per access |
| `a[i]` elementary array, variable index | 135 | |
| `a[i] := a[i] + 1;` | 209 | |
| `x[i].f := x[i].f + 1;` | **269** | |
| `wA := wA OR 16#0001;` (WORD) | 49 | |
| `bA := bB AND NOT bC;` (**BOOL**) | **162** | 3 × WORD logic |
| `bA := dA > dB;` | 67 | |
| `IF bA THEN dA := 1; END_IF;` | 140 | |
| `IF dA > dB THEN dA := 1; END_IF;` | 207 | |
| `CASE` | ≈ 205 per branch | |
| `FOR i := 1 TO 8 DO dA := dA + 1; END_FOR;` | 408 | loop body compiled once |
| `LIMIT(0, dB, 5)` | 70 | |
| user FUNCTION call, one scalar | 187 | |
| FB call, STRUCT array elements, constant index | ≈ 2 040 per call | |
| same call, **variable index** | **≈ 10 436 per call** | element-wise copy of every STRUCT parameter |
| inline copy of a 26-field STRUCT (1-D array fields by array assignment) | 1 992 | |
| call of a copy helper (VAR_IN_OUT Dst, VAR_INPUT Src, same STRUCT) | **3 423 per call** | |
| comments | 0 | ≈ 0.39 B upload per character |

## Efficient patterns (adopt)

| ID | Rule | Class |
|---|---|---|
| R1 | Avoid repeated `x[i].f`: copy the needed fields once into locals/instance data per call | NATIVE-COMPILED (unit costs) |
| R2 | Never pass `x[i]` elements to large STRUCT parameters; pass the scalars used, return the scalars written | NATIVE-COMPILED |
| R3 | WORD masks instead of BOOL arrays / BOOL expressions in hot code | NATIVE-COMPILED |
| R4 | Remove every POU that nothing calls from the production project — every entered POU is compiled | NATIVE-COMPILED (deletion inventory) |
| R5 | Count call sites: STRUCT parameters cost at every call site, the body once | NATIVE-COMPILED |
| R7 | Retained banks that an FB owns: access them directly (`VAR_EXTERNAL`, plain STRUCT) instead of VAR_IN_OUT — removes the per-call copy-in/copy-out and makes the write order the source order | PROVISIONAL (analysis + host tests; native measurement pending) |

## Anti-patterns (rejected)

| ID | Pattern | Why | Class |
|---|---|---|---|
| R6 | Shared STRUCT copy helper (FUNCTION or FB with STRUCT parameters) to "save code" | measured 3 423 B per call vs 1 992 B inline — larger at every call site | **REJECTED** (measured X1–X6) |
| — | `STRUCT := STRUCT` | rejected by the compiler (E0184) | REJECTED |
| — | Arrays of FB instances | rejected (NC-016) | REJECTED |
| — | `ARRAY OF STRUCT` in FB variables | rejected (NC-007) | REJECTED |
| — | Large VAR_IN_OUT STRUCT on a frequently called FB | full copy in + out per call (NC-017): code size and scan time | REJECTED for hot paths |

## Not yet measured (open)

64-bit vs 32-bit division/modulo in isolation, REAL arithmetic, MOD on negative operands (NC: MOD truncates —
CLAUDE.md), nested IF vs CASE for state machines with many states, early exits, string handling, vendor motion
FB instance cost. Measure before adopting a rule.

## Additional measured costs (2026-12-06, CP2 decomposition)

| Construct | Cost | Class |
|---|---|---|
| FUNCTION call passing a large STRUCT by value (881 leaves: 28 1-D array members + two 17×17 DINT members) | ≈ 2.25–2.29 KB per call site | NATIVE-COMPILED |
| inline field-by-field copy of the same STRUCT (1-D members by array assignment, 2-D members by nested FOR) | ≈ 4.4 KB per copy block | NATIVE-COMPILED |

Consequence: code size scales with the number of copy / call **sites**, not with executions. With large STRUCTs,
minimise sites: compute checksums over one staging variable (one call site), and keep the number of distinct
source/destination pairs small. Note: `IF k = 1 THEN <copy A> ELSE <copy B>` is still two copy sites — sharing one
site needs the variables to be elements of one array, which NC-007 forbids inside FBs.

## Application-scale benchmarks (2026-12-07, topic 2, OD-067 CP-R10)

| Item | Execution code | Class |
|---|---|---|
| Numeric message arbiter: 17 constants + class FUNCTION (CASE) + FB (16-slot loop, TON, bit tests) + one call | +14 616 B (3.7 % of 384 KB) | NATIVE-COMPILED (BENCH_MSG) |
| Same + FUNCTION returning STRING via CASE over 55 IDs + one call | +18 992 B more (texts truncated to 31 characters) | NATIVE-COMPILED → PLC strings REJECTED |
| Cartoner application, functions + 30 FBs | 383 928 B (97.6 %) | NATIVE-COMPILED |
| + fast-task program, without main program and six blocked FBs | 414 116 B (105.3 %) | NATIVE-COMPILED |

Lesson: a 4-axis supervisory application with full HMI editing, retained transactions and diagnostics exceeds the
XEM-DP32HP 384 KB execution-code check in a straightforward implementation; plan the memory budget from the first
native measurement, use the patterns above from the start, and keep vendor motion functions for real-time motion.
