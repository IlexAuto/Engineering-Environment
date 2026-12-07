# Numeric operator messages and the universal colour-coded status banner

Status: **DRAFT rev 0.2, 2026-12-07** · Origin: Cartoner CTN-DEV-6 (CTN-HMI-MSG-1, OD-067 CP-R3/R4) · Topics (CP-R10):
9 numeric operator message architecture, 10 universal colour-coded HMI message banners. Software: XG5000 4.82.1,
C-more Micro programming software 4.51 (EA3-T4CL), Python 3.12.10.

## 1. Architecture (reusable)

- The PLC publishes **numbers only**: a 16-bit message ID, an HMI message number, a class and a sequence counter, in
  one contiguous block, written ID → number → class → sequence (sequence last, +1 on every change).
- Texts, colours and sizes live in the HMI message database; one **master registry** (CSV) is the single source;
  a generator emits the PLC constants and the HMI message data and rejects the registry on any rule violation
  (unique IDs/numbers, class ranges, formulas, colours per class, text length/charset, complete per-axis sets).
- ID ranges: 0 unavailable, 1–999 normal, 1000–1999 warning, 2000–2999 fault, 3000+ reserved. Alarm IDs are
  arithmetic: base + slot × 10 + axis, so the PLC needs **no lookup table**; the HMI number is arithmetic too
  (panel lookup objects accept only 1…255).
- Arbitration in the PLC (one FB): faults (class ≥ operational) have absolute priority and alone are shown, cycled
  with a dwell (≈ 2 s); a newly active fault pre-empts in the same scan; a cleared fault is skipped at once;
  acknowledgement is **not an input**; without faults, warnings alternate with the normal status; no valid state →
  ID 0 / neutral grey (never green). State kept in the PLC, so screen changes do not restart the cycle.
- Cross-check tests: every class per alarm slot equals the PLC's class function; per-axis slots equal those the PLC
  maps with an axis; every machine state has a status message; every output (ID, number, class) the FB can produce
  exists in the registry (randomized test over thousands of scans); mutation check that removing pre-emption,
  showing warnings with faults, or dropping the axis latch fails the tests.

## 2. Evidence

| Item | Result | Class |
|---|---|---|
| Arbiter FB (16 alarm slots, TON dwell, bit-mask per-axis test, no strings, no ARRAY OF STRUCT) compiles verbatim | 0 errors / 0 warnings | NATIVE-COMPILED (benchmark project) |
| Native cost of the numeric arbiter (constants + class function + FB + one call) | +14 616 B execution code (3.7 % of 384 KB) | NATIVE-COMPILED |
| Additional cost of PLC strings (CASE over 55 IDs returning STRING) | +18 992 B more; 31 of 55 texts truncated to the 31-character STRING limit | NATIVE-COMPILED → **REJECTED** for PLC strings |
| Arbiter behaviour (pre-emption, cycling, alternation, latch, seq) | 20 host tests, mutation-checked | PROVISIONAL |
| Banner rendering on the panel (candidate A′ below) | fault/warning/normal shown on six screens, stable across screen changes | NATIVE HMI construction + simulator (no PLC) |

## 3. Banner on C-more Micro (candidate A′, simulator-verified)

Four Lookup Text objects stacked on the same full-width area at the top of every screen, all on the message-number
tag; Back Color red / yellow / green / grey; visibility `class = 3 / 2 / 1 / 0`; Frame None; Scroll Text on. Text
colour and size come from each message (fault text white, others black; 16x16 fits a 29 px banner). Four dynamic
objects per screen.

Known limits (OPEN for every project using this pattern):
- **Communication loss:** the panel keeps the last tag values; C-more Micro has no communication-status tag and
  visibility depends on one tag, so a green banner can stay green. Only the panel's native error line indicates the
  loss — verify on the real panel whether it covers the banner; otherwise record the residual risk with the owner.
- Class outside 0…3 shows nothing; a number without a message shows an empty bar → the PLC must only produce
  registry values (guaranteed by the generator + tests); an optional fifth object for class > 3.
- Scrolling is slow (simulator ≈ 1.5 characters/s at 16x16): keep banner texts short.
- Full screens: the banner needs a full-width top row; plan it in the screen template from the start.
