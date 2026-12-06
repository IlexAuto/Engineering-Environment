# XG5000 desktop automation — reusable techniques (offline engineering only)

Recorded 2026-12-06 on the reference PC (XG5000 4.82.1, XGB IEC / XEM-DxxxHP, Windows 11, standard user
`Engineering`, unelevated). First use: Cartoner Motion Control CTN-DEV-6 (reference implementation:
`Cartoner-Motion-Control/tools/gui/*.ps1`, helper module `GuiAuto.psm1`).

Everything below is **observed tool behaviour**, not LS Electric documentation. Treat it as `UNVERIFIED` for
other XG5000 versions and re-qualify on a disposable project first.

## 1. Boundaries (always)

- Offline only. Before every scripted session check that no PLC link exists (no PLC Ethernet link, no LS/USB
  PLC device); the helper `Test-NoPlcLink` does this and every script aborts if it fails.
- The helper refuses to click menu items whose text matches online/transfer/download/write-to-PLC patterns.
  **Write** (toolbar) is used only while XG-SIM is running and connected, and only to the simulator.
- Exclusive mouse/keyboard time must be agreed with the owner; no other user may be signed in to the console.
- Never install anything for automation; PowerShell 5.1 + .NET UI Automation + Win32 calls are sufficient.

## 2. Window and coordinates

- XG5000 runs unelevated, so UI Automation and `SendInput`/`SendKeys` reach it (an elevated XG5000 blocks
  them, UIPI).
- Enforce one reference geometry before every script (`Set-WindowRect`: 25,30 → 1440×734 via `MoveWindow`,
  verify via `AutomationElement.FromHandle`, retry with maximize/restore). All recorded coordinates assume it.
- Find the window by process or `*XG5000*`. The title shows the **project name**, which is a property and can
  differ from the file name (see 7).
- PowerShell 5.1: variable names are case-insensitive (`$h` overwrites `$H`) — use distinct names.

## 3. Grids: learn the clipboard layout by copying, then paste rows

- Variable and data-type grids accept tab-separated rows pasted with Ctrl+V; a row with more fields than the
  grid has raises "Cannot paste: larger than the number of whole column" and nothing changes.
- **The visible columns are not the clipboard layout.** Copy the grid (click a cell, Ctrl+A, Ctrl+C) and count
  the tab fields. Observed:

  | Grid | Clipboard fields |
  |---|---|
  | Global Variable | Kind, Variable, Type, Address, Initial, Retain, Used, EIP, OPC UA, HMI, *(hidden)*, Comment — 12 |
  | Program local variables | Kind, Variable, Type, Address, Initial, Retain, 4 flags, Comment — 11 |
  | Function local variables | Kind, Variable, Type, Used, Comment — 5 (row 1 = `VAR_RETURN`) |
  | Function-block local variables (ST) | Kind, Variable, Type, Trigger, Address *(auto-filled)*, Initial, Retain, Used, Comment — 9 (fresh grid empty) |

- A long paste (60+ rows) is still being processed when Ctrl+V returns: wait about 60 ms per row and
  retry the read-back before declaring a mismatch.
- Make entry scripts **resumable**: if the target grid/editor already holds exactly the expected content,
  skip the paste instead of failing, so an interrupted run can be repeated safely.

- Flags are `1`/`0` (Retain = `1`; `Yes` is ignored silently).
- **Overwrite vs insert:** the status bar shows *Insert*/*Overwrite*; the Insert key toggles it. To repair one
  column (e.g. comments), switch to Overwrite, select the column's first cell and paste a single column in the
  grid's current row order (take the order from a fresh copy — the grid re-sorts after reopen).
- **Read-back is the verification:** copy the grid again after paste and after save/close/reopen and compare
  every field against the source (`xg5000_roundtrip.py --grid`). Two copies that are byte-identical before and
  after reopen are strong evidence of a faithful round trip.

## 4. Type system findings (XEM, IEC)

- Arrays must be **zero-based**: `ARRAY[0..n] OF T` (1–3 dimensions) is accepted as text in type and
  variable grids; any other lower bound is rejected ("Incorrect format of a type" or an empty red cell).
  Convert sources rather than flatten: keep indices, reserve low elements, pad 1-D initializers.
- `DT` is rejected; use `DATE_AND_TIME`.
- Functions: with *Use EN/ENO* unticked, XG5000 requires the first input to be BOOL (V0006). Keep EN/ENO
  ticked; ST calls without EN (positional or formal) compile.
- Globals used in a POU must be declared `VAR_EXTERNAL` in that POU's local table.
- **Function blocks cannot hold arrays of a user STRUCT** (any variable kind, including `VAR_EXTERNAL`
  to a global of that type): the type cell stays empty, the FB *Select Array* dialog offers elementary
  types only, and *Edit › Add EXTERNAL Variable* reports "not registered as a global variable". A plain
  STRUCT and arrays of elementary types are fine; **PROGRAM** local grids accept arrays of STRUCT.
  Check designs for this before entry (it is a layout decision, not an entry trick).
- **External constants in FBs need their value:** a `VAR_EXTERNAL_CONSTANT` row with an empty Initial
  Value is not resolved in the body (E0153 "variable name is incorrectly set"). *Add EXTERNAL Variable*
  fills the global's value into Initial Value; when pasting, copy the value from the global list.
- **CASE labels must be integer literals or subranges** (XGI help "CASE Statement"); a named constant
  gives E0093. Write `3: (* NAME *)`. The selector must be INT.
- **FB calls must assign every input** (XGI help "Function and Function Block": only outputs may be
  omitted); otherwise E0163. Pass an unchanged input as `In := inst.In`. Calling one instance twice in a
  body gives warning W0318 only.
- FB `VAR_INPUT` initial values are accepted in the grid (despite the help text) and read back.
- The offline help is installed with XG5000 (`l.eng\XG5000(IEC)Help_eng.pdf`; the XGI instruction help
  `.chm` holds the ST language reference). `pdftotext` (Git for Windows) and `hh.exe -decompile` read
  them without installing anything.

## 5. Project tree navigation

- The tree is an owner-drawn `BCGPGridCtrl`: UI Automation sees no tree items. Use the keyboard:
  click any node to focus, **Home** = root, **Down/Up**, **Right/Left** = expand/collapse, **Enter** = open.
- Collapse branches above the target to make counts deterministic; new POUs are appended (creation order,
  collapsed) under *User Function/Function Block*; the k-th is Down×(k+1) below the folder.
- **End** is not reliable (it skipped a collapsed last node).
- Expanded POUs shift every count below them. Before counting, collapse the target with numpad
  **Subtract** (idempotent; selection stays) and expand it with numpad **Add**; avoid **Right** (on an
  already expanded node it moves into the child). Collapse each POU again after editing it.
- Add Item › Function/Function Block is greyed unless the tree selection is inside the PLC: select the
  *User Function/Function Block* folder first. In the FB dialog the Language list is LD, SFC, ST, IL — a
  different position from the function list (LD, ST, IL); a wrong pick creates an SFC block.
- Delete a POU: select it (collapsed), **Del**, confirm the dialog that names it — read the name first.
- The tree search box: clear it with Ctrl+A, Del and **click the search icon**. Do **not** press Enter — if focus
  returns to the tree, Enter opens *Project properties* on the selected root and the next typed text renames
  the project.
- Prefer the main menu (fixed positions) to context menus (positions depend on where they open):
  Project › Add Item › Function… / Function Block… / Data Type… work regardless of tree selection.

## 6. Exports useful for verification

- Project › Save Variable Names to File: CSV, rows `Type,Scope,Variable,Address,DataType,Property,Comment`.
  Struct/array variables appear **only as leaf rows** (`a.b[0]`, `lib[8].Crc`, 2-D `m[16,16]`); array-element
  rows carry no comment; `"` is written `$Q`; Property = AR (constant) / A (auto) / blank (direct I/O) —
  **Retain is not shown** (use the grid copy).
- The open `.xgwx` is locked; close the project before hashing or copying it.

## 7. Compile and simulate

- 4.82.1 has no "Compile All" menu. *Check Program* (toolbar) opens an options dialog (Check Range: All
  Programs) → OK; messages are in the *Check Program* list (`SysListView32`, readable cross-process).
- Native code is generated by **Write** to XG-SIM (Tools › Start Simulator; status "L, SIMULATOR, OK"); the
  message list reports execution-code bytes.
- An **empty program blocks the write** (E0174). To simulate part of a project, *Save As* a copy (it is saved in
  a new folder named after the project, next to the original folder) and delete the empty program there.
- Start Simulator launches `SimCore.exe` (no window); XG5000 then connects by itself. On a large project the
  first attempt can fail ("Failed connecting to the PLC" in the *Communication* tab, status bar still showing
  the serial link). Stopping the idle `SimCore` process and choosing Start Simulator again connected; status
  `STOP · L, SIMULATOR, OK`, and XG5000 opened *Write to PLC* by itself. After "Writing completed" the simulator
  went to RUN by itself and monitoring was active in the open program. Tools › **End Simulator** returns to Offline.
- Check that the PC has no serial port and no PLC link before starting: the connection type can still read
  RS-232C, and the Connection Settings list offers no "Simulator" entry.
- The write summary gives memory use against the CPU limits (execution code, upload program, auto-allocated
  variables). Record it for every build, because the upload area can fill up long before execution code does.

## 7a. Programs and large constant arrays

- Add Item › **Program…** is greyed unless the tree selection is *Scan Program* (or inside it). Dialog: name
  (723,222), Language list LD, SFC, ST, IL(IEC) → ST is the third entry (563,362), OK (805,668). New programs go
  under *Scan Program*; expanded, a program shows *Local Variables* and *Program*.
- The program local grid shows ≈ 13 rows: row k (1-based) is at y = 193 + 22.5·(k−1); Initial Value column x ≈ 1045.
  Double-click that cell for *Array Set Item* (same dialog as for FBs).
- *Array Set Item* with 193 elements: paste the whole value column at the first Initial Value cell (one value per
  line). Ctrl+A copies only the current cell, so read back with Shift+Down (n−1) and Ctrl+C. 64-bit values up to
  ±1.1·10¹⁸ survived save/close/reopen exactly.

## 8. Checklist for a new automated entry step

1. Disposable project or fresh backup; `Test-NoPlcLink`; reference geometry.
2. Do one item by hand with screenshots; record coordinates and the clipboard layout (copy first).
3. Script it with guards: the target grid/editor must be empty (or hold only expected rows) before paste;
   read back after paste; abort on any difference.
4. Check Program after small groups; save after each item; close, hash and back up regularly.
