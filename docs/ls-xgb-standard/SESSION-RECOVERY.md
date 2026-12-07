# Interrupted-session recovery procedure (AI-assisted engineering)

Status: **DRAFT rev 0.2, 2026-12-07** · Topic 15 (OD-067 CP-R10, CP-R12) · Origin: Cartoner campaign 2026-12-06/07,
where four parallel agents stopped on a usage limit (HTTP 429) after ≈ 30 min. Class: procedure, applied once
successfully (CP-R0, no work lost).

## Prevention

1. Checkpoint ledger in the repository: checkpoint table, running agents (worktree, branch, scope), exact next
   operation. Update it before starting anything long.
2. Commit to the work branch **before** every long operation (full regression, native build stage, desktop
   session); push when authorized.
3. At most **two** agents at a time; at most **one** desktop agent (GUI automation is not shareable).
4. Agents work in their own git worktrees; desktop agents keep a running log (step done → next step) and a recovery
   note in their evidence folder.
5. Native projects: snapshots per stage; protected projects hashed before/after each session.

## Recovery (do not blindly repeat desktop actions)

1. Confirm no hardware link (network adapter state, vendor USB devices, no simulator process).
2. Repositories: branch, HEAD = remote, `git status`, untracked files; worktrees `git worktree list` and their
   uncommitted changes — preserve them (commit to the package branch or copy) before anything else.
3. Desktop: which applications are open, with which project (window title); compare the saved file's hash with the
   last recorded one; make a recovery copy of any changed native project before touching it; do not press anything
   that saves.
4. Read each agent's log/transcript: last confirmed step. Resume the same agent (keeps its context) rather than
   starting a new one; tell it the verified state.
5. Record a recovery entry in the ledger: interruption time and cause, verified state per item, work lost (or
   none), lessons. Do not claim automatic continuation after a limit reset unless it was verified.
6. Re-verify protected hashes at the next checkpoint close.
