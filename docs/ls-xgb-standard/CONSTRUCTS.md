# Supported and unsupported ST constructs (XG5000 4.82.1, XEM-DxxxHP, IEC)

Source of every row: native trials recorded in the Cartoner project (RECOVERY-RECORD CTN-DEV-6, evidence under
`evidence/CTN-DEV-6/native/`). Help references: `C:\XG5000\l.eng\XG5000(IEC)Help_eng.pdf`,
`XGI(R)InstructionHelp_eng.chm` (installed with XG5000; not redistributed).

| ID | Finding | Workaround / rule | Class |
|---|---|---|---|
| NC-001 | `DT` is rejected as a type name in the data-type grid | use `DATE_AND_TIME` | NATIVE-COMPILED |
| NC-003 | Global grid clipboard row has 12 fields (a hidden field before Comment; Used/EIP/OPC UA/HMI columns) — pasting with the wrong layout drops comments silently | paste with the 12-field layout; read back and compare after every paste | NATIVE-COMPILED |
| NC-004 | Only **zero-based** arrays are accepted (`ARRAY[0..n]`, 1–3 dimensions); other lower bounds are rejected as text, or silently left empty | declare `[0..n]`, keep 1-based indexing by reserving element 0 | NATIVE-COMPILED |
| NC-005 | Pressing Enter in the tree (e.g. to clear the search) opens Project properties; typed text then renames the project | clear the search with the search icon, never Enter | NATIVE-COMPILED (tool behaviour) |
| NC-006 | A FUNCTION without EN/ENO requires its first input to be BOOL (V0006) | keep "Use EN/ENO" ticked; ST calls without EN compile | NATIVE-COMPILED |
| NC-007 | **FB variables of every kind reject `ARRAY OF <user STRUCT>`** (VAR, VAR_INPUT/OUTPUT/IN_OUT, VAR_EXTERNAL); PROGRAM variables accept it | per-element FBs with plain STRUCT parameters, loops in the program ("option C"); FB-internal tables as struct-of-arrays ("option A") | NATIVE-COMPILED |
| NC-008 | FB `VAR_EXTERNAL_CONSTANT` with empty Initial Value is not resolved (E0153) | put the global's value in Initial Value (Edit › Add EXTERNAL Variable does this) | NATIVE-COMPILED |
| NC-009 | CASE labels must be integer literals (named constants rejected) | literal label + the constant's name in a comment | DOCUMENTED (help "CASE Statement") + NATIVE-COMPILED |
| NC-010 | Every FB input must be assigned in a call | write omitted inputs as `In := inst.In` | DOCUMENTED (help 14.5) + NATIVE-COMPILED |
| NC-011 | Array initializers `[a, b, …]` are not accepted as grid text | *Array Set Item* dialog; paste a value column | NATIVE-COMPILED |
| NC-012 | STRUCT assignment `a := b` rejected (E0184); MOVE covers elementary types/arrays only; 2-D array `:=` rejected (E0265) | field-by-field inline copy (1-D array fields by array assignment); 2-D by nested FOR | NATIVE-COMPILED |
| NC-013 | No `TIME_TO_LINT` | `UDINT_TO_LINT(TIME_TO_UDINT(t))` (TIME unit assumed ms — UNVERIFIED) | NATIVE-COMPILED |
| NC-014 | Index by a structure member (E0165), or an index expression as the whole RHS for a non-INT array (E0196) | copy the index into an INT variable first | NATIVE-COMPILED |
| NC-015 | Names that look like direct variables (`m1`, …) are silently dropped | never use direct-variable-shaped names | NATIVE-COMPILED |
| NC-016 | **No arrays of FB instances** (user, standard such as TON, or vendor FBs) | one instance with Ch-indexed elementary state, or named instances | NATIVE-COMPILED |
| NC-017 | **VAR_IN_OUT is copy-in/copy-out** (not by reference); applies to FUNCTION too | never rely on aliasing; a large VAR_IN_OUT STRUCT costs a full copy in *and* out at every call site; field write order inside the POU does not decide the order in which the actual changes | SIMULATOR-QUALIFIED (monitored 100/100/107) |
| — | Globals must be declared `VAR_EXTERNAL` in each POU that uses them | generate the externals from the source | NATIVE-COMPILED |
| — | An empty PROGRAM blocks Check/Write (E0174) | stub body or remove the program in a copy | NATIVE-COMPILED |
| — | 4.82.1 has no "Compile All" menu; native code is produced by Check Program (size) or Write to XG-SIM | use Check Program with "Check program size" | NATIVE-COMPILED |

Warnings seen and accepted (do not suppress, record): W0318 (deliberate double instance call), W0313 (implicit
UINT→INT shift count).

Added 2026-12-06 (campaign CP2):

| ID | Finding | Workaround / rule | Class |
|---|---|---|---|
| NC-018 | Pasting an FB's `VAR_EXTERNAL` rows into its local grid **overwrites the comment of the matching global** with the row's comment text | paste externals with an empty comment, or re-check global comments after FB entry (grid copy compare) | NATIVE-COMPILED (tool behaviour) |
| NC-019 | An `IF … THEN ELSE END_IF;` with empty branches is rejected (E0014 / E0025) | never generate empty branches; remove the IF | NATIVE-COMPILED |

Added 2026-12-07 (campaign CP5 native rebuild, OD-067):

| ID | Finding | Workaround / rule | Class |
|---|---|---|---|
| NC-012 (ext.) | Whole **array-of-STRUCT** assignment `a := b` (array of user STRUCT) is rejected with E0184, like STRUCT assignment; a host rule checker that only looks for STRUCT variables misses it | element/member copy in a FOR loop; extend the rule checker to array-of-STRUCT operands | NATIVE-COMPILED |
| NC-020 (candidate) | Initial values of **UDT members** are not accepted by the data-type grid; instances start at 0 | never rely on member initial values: initialize explicitly in code at the owner (single writer), respecting retained/validated data | NATIVE-COMPILED (type-editor behaviour, one trial) |
| — | A newly saved project is written into the chosen folder itself; XG5000 does **not** create a project subfolder | create the project folder first, then save into it | NATIVE-COMPILED (tool behaviour) |
| NC-021 | A standard selection function whose data inputs are **all literals** is rejected: `SEL(G := x, IN0 := 0, IN1 := 2)` → E0203 "Cannot input only constants as the parameters of the function" (selector may be a variable; one variable data input is accepted) | `IF x THEN y := 2; ELSE y := 0; END_IF;` (measured), or pass a variable | NATIVE-COMPILED |
