# Native C-more Micro development and automation techniques

Status: **DRAFT rev 0.2, 2026-12-07** · Topic 13 (OD-067 CP-R10) · Software: C-more Micro programming software
(EA1-PGM) 4.51, panel type EA3-T4CL, Windows 11 · Origin: Cartoner CP8 and banner checks N1–N7 (evidence
`evidence/CTN-DEV-6/campaign-cmore-banner/`). Class: native HMI construction / simulator only; no panel hardware.

## Facts observed in the software (4.51)

| Topic | Observation |
|---|---|
| Lookup Text | Back Color: 128-colour palette + gradients (newer than the 2016 help text); Message Align 3×3; Scroll Text checkbox; no text colour/size on the object (per message in the Message Database); visibility option (tag, = <> < > <= >=, value) |
| Message Database | ≤ 255 messages, numbers 1…255 (0 not allowed); per message text colour (palette), size 4x6 … 32x64, beep; ≤ 128 characters (help). Import/export **Excel .xls only** (JET); columns MsgID, TextForeColor, TextForeBlink, TextBackColor, TextBackBlink, TextSize, Log, Sound, SoundFile, SoundRepeat, String1..9; colours as palette indexes |
| Shared objects | Top Layer is only a per-screen on/off switch; **Background Screen** adds all objects of one screen to another (help CMM015/CMM131; not yet tested natively) |
| Bitmaps | Multi-State Bitmap ≤ 17 images; Dynamic Bitmap 2 states |
| Limits | ≤ 64 dynamic objects per screen (4" and larger); static objects (static text, static bitmap, shapes) 255 |
| Simulator | models no PLC: tag values typed into its tag list; never shows the communication-error line; all tags 0 at start |
| Communication status | no system tag for communication state (help CMM238); errors shown natively at the top of the screen (CMM252) |
| Tag Cross Reference | Tool menu; exportable per screen (used to count dynamic objects) |

## Automation lessons (desktop automation with PowerShell + Win32)

- Work only on a **copy** of the project; hash every project file before and after (size, mtime, SHA-256); the
  editor keeps **no file lock**, so identify the open project only by the window title and check it before every save.
- Closing a project with no unsaved changes gives no prompt; if a save prompt appears unexpectedly: Cancel and stop.
- Colour palette cells accept a click only after the mouse has hovered ≈ 1 s (tooltip shown); a direct click closes
  the palette without selecting — verify colours in a screenshot after every pick.
- Copy/paste of an object lands +10,+10 design units away; move back by drag and verify the union rectangle.
- Verify deletions by a canvas diff (before/after screenshot), not by the absence of an error.
- Record every step in a running log with a recovery note before long actions (usage-limit resilience).
- Generated tag-database CSVs are kept with CRLF line endings, as the software's own exports have (`eol=crlf` in
  Git); whether import accepts LF was not tested.
