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
- **Where you paste decides what happens.** Pasting while a row-number cell is selected **replaces that row and the
  rows below it** (a "duplicate variable" dialog appears only for equal names). To append, select the number cell of
  the first **empty** row (scroll with Down in a non-editing column first). Pasting a full row while a cell in the
  Variable column is selected gives "larger than the number of whole column". The grid re-sorts by itself, so always
  verify by a complete read-back, never by row position.
- Variable Kind can be changed in place: click the cell, open its combo (VAR, VAR_CONSTANT, VAR_EXTERNAL,
  VAR_EXTERNAL_CONSTANT in a program grid) and pick the entry.
- Typing into a Type cell: the editable combo does not select its old text on Ctrl+A; a bad type gives the message
  "Incorrect format of a type." and the old value stays. Prefer a one-row paste.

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
- **No arrays of FB instances**, for any FB type (user FB, standard `TON`, vendor FB): `ARRAY[0..1] OF TON` gives
  "Incorrect format of a type." while `ARRAY[0..1] OF INT` in the same cell is accepted. Use named instances
  (one call each) or one instance with an index input and per-index state in elementary arrays.
- What *is* accepted: passing an element of a program-level `ARRAY OF <STRUCT>` to an FB `VAR_IN_OUT` or STRUCT
  `VAR_INPUT` (`fb(Cfg := gCfg[i], Src := gSrc[k])`), and programs declaring such arrays as `VAR` or `VAR_EXTERNAL`.
- **`VAR_IN_OUT` is copy-in/copy-out** (XEM, 4.82.1). Test: global `g.Speed := 100`, call `fb(X := g)` whose body does
  `X.Speed := X.Speed + 7; seen := g.Speed;` → `seen = 100` during the call, `g.Speed = 107` after it. The instance holds
  a full copy (FB grid *Address* column: the VAR_IN_OUT occupies the whole STRUCT size). Consequences:
  - instance memory grows by the full size of every VAR_IN_OUT actual, so a whole array passed by VAR_IN_OUT costs its full size;
  - each call copies the data twice;
  - the copy-back overwrites the whole actual, so data written by another task during the call is lost.
  Pass read-only data as `VAR_INPUT`, and keep one writer task per VAR_IN_OUT actual.
- The FB local grid's *Address* column shows the **instance offsets** (`8.0`, `28.0`, …): the first variable starts
  at 8, an 8-byte instance header. Useful for checking a size model.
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
- **Measuring memory by difference:** make a *Save As* measurement copy, change one thing, Check, Write to XG-SIM,
  read the three summary lines; the difference to the previous write is the cost of that change. Observed on XEM:
  - every entered POU is compiled whether or not it is called;
  - one FB call site with 16 parameters (four STRUCT parameters) cost about 5.9 KB of execution code;
  - 4 000 comment characters cost 0 B of execution code and about 1.5 KB of upload area;
  - an FB instance costs the size of its variables plus full VAR_IN_OUT copies.
  Leave *Inhibit Program Upload* unticked unless its use has been approved; it is not needed for measurement.
- XG-SIM monitoring: after the write the simulator goes to RUN, and the open ST body shows live values in a second
  pane (`name = value`), which makes a quick behavioural test readable from a screenshot.
- End Simulator can take several seconds; check the status bar shows *Offline* before the next start.

## 7a. Programs and large constant arrays

- Add Item › **Program…** is greyed unless the tree selection is *Scan Program* (or inside it). Dialog: name
  (723,222), Language list LD, SFC, ST, IL(IEC) → ST is the third entry (563,362), OK (805,668). New programs go
  under *Scan Program*; expanded, a program shows *Local Variables* and *Program*.
- The program local grid shows ≈ 13 rows: row k (1-based) is at y = 193 + 22.5·(k−1); Initial Value column x ≈ 1045.
  Double-click that cell for *Array Set Item* (same dialog as for FBs).
- *Array Set Item* with 193 elements: paste the whole value column at the first Initial Value cell (one value per
  line). Ctrl+A copies only the current cell, so read back with Shift+Down (n−1) and Ctrl+C. 64-bit values up to
  ±1.1·10¹⁸ survived save/close/reopen exactly.

## 7b. Measuring program size and native code cost (XG5000 4.82.1, XEM)

- **Binding metric:** Check Program with *Check program size (Cannot online-edit)* ticked (an XG5000-wide setting)
  reports `Execution codes: N Bytes are used. (x %, Max. 384 KB)`, plus `Upload programs` (Max. 256 KB) and
  `Auto allocated variables` (Max. 64 KB). This is about 1.7× the figure in the write-to-XG-SIM summary
  (Max. 1024 KB), so plan against the size check. If the dialog asks *"Program upload is required in advance to
  do [Online Edit]…"*, answer Yes (Enter).
- The results go to the *Check Program* message pane, a `SysListView32`. A reader that looks only at panes larger
  than about 20 px finds nothing if that pane is collapsed to zero height: drag the splitter up (View › Message
  Window, Alt+2) before an automated run.
- **Method:** use a disposable measurement project. Put N copies of one statement in a test program and compare
  against a baseline: (exec(N) − exec(0)) / N = bytes per statement. For a per-POU inventory, delete one POU at a
  time and measure the difference. Comments cost 0 B of execution code.
- Measured costs (bytes of execution code per statement; project-independent values):
  - DINT add 59, LINT add 75, DINT mul/div 112, LINT mul/div 153; LIMIT 70; WORD OR 49, BOOL AND NOT 162.
  - Field of a non-indexed STRUCT (global or local) ≈ 49–55; `x[3].f` (constant index) 49; `x[i].f` (variable index) 165.
  - Read-modify-write of `x[i].f` 269; IF with a compare ≈ 207; CASE ≈ 205 per branch; FOR with a 1-statement body ≈ 408.
  - User function call with one scalar ≈ 187.
  - FB call passing STRUCT array elements: ≈ 2.0 KB with constant indices, **10.4 KB with variable indices**.
  - STRUCT assignment `a := b` is rejected (E0184); 1-D array assignment is accepted.
- **Large STRUCT parameters are copied element by element at every call site, for FUNCTIONs as well as FBs.**
  - VAR_IN_OUT is accepted in a FUNCTION.
  - Calling a helper that copies a 26-field STRUCT (VAR_IN_OUT Dst, VAR_INPUT Src, many fields 1-D arrays) costs
    **≈ 3 423 B per call**. The same copy written inline costs 1 992 B. A shared copy routine therefore makes the
    program *larger*.
  - The STRUCT parameters add no auto-variable memory.
  - Fewer source lines do not mean less native code; measure before refactoring for size.
- Every POU entered in the project is compiled even if nothing calls it: remove unused POUs from production projects.

## 7c. Dialog and focus lessons (2026-12-06)

- **Focus theft:** VS Code (or any other window) can take the foreground while a background GUI script runs. One
  Delete key reached the VS Code explorer. Before every click and key, check that the foreground window title
  matches `*XG5000*` (or the expected dialog) and abort otherwise.
- In a modal XG5000 dialog, re-activating the *main* window makes the dialog inactive, and keys then go nowhere. For
  standard controls inside dialogs, use Win32 messages:
  - combo box: `CB_SETCURSEL`, then `WM_COMMAND`/`CBN_SELCHANGE` to the parent;
  - button: `BM_CLICK`.

  Find the control handles with UI Automation by AutomationId (Language combo 1628, OK 1).
- Yes/No message boxes: `n` = No, Enter = Yes. Esc does not close them.
- Before confirming a delete, check the dialog text (`#32770` "XG5000", "Delete … 'NAME'?").
- Expanded tree nodes shift keyboard Down counts. The *Project tree search* box (filter by name) is a reliable way to
  reach a POU; clear it afterwards.
- The column positions of a local-variable grid depend on the pane width. Paste at the *Variable Kind* column of
  the first empty row; pasting elsewhere gives "Cannot paste: larger than the number of whole column".

## 8. Checklist for a new automated entry step

1. Disposable project or fresh backup; `Test-NoPlcLink`; reference geometry.
1a. **Guard every paste with the active document:** read the MDI child title (`WM_MDIGETACTIVE` on the
   `MDIClient`, e.g. `P_Main[Program]`, `X[Local Variables]`) immediately before Ctrl+V and abort if it is not the
   intended document (`Get-XgActiveDoc` / `Assert-XgActiveDoc` in GuiAuto.psm1). A tab click that hit the wrong tab
   once made a paste overwrite another POU; the only recovery was to close without saving.
2. Do one item by hand with screenshots; record coordinates and the clipboard layout (copy first).
3. Script it with guards: the target grid/editor must be empty (or hold only expected rows) before paste;
   read back after paste; abort on any difference.
4. Check Program after small groups; save after each item; close, hash and back up regularly.
