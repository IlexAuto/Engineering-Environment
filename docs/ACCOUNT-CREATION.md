# Create the Engineering standard account (owner, administrator authentication by the owner)

No password is ever given to the assistant or written into any file.

1. **Settings → Accounts → Other users → Add account.**
2. "I don't have this person's sign-in information" → "Add a user without a Microsoft account".
3. User name **`Engineering`**, password and security questions (owner keeps them).
4. Leave the account type **Standard User** (do **not** use "Change account type → Administrator").
5. Sign out of the current account (or Start → user icon → *Switch user*) and sign in as **Engineering** once
   (first sign-in prepares the profile).
6. In Engineering open PowerShell and run (read-only):
   `powershell -NoProfile -ExecutionPolicy Bypass -File C:\Projects\Engineering-Environment\scripts\Test-EngEnvironment.ps1`
   → the first line must be **PASS — Account is NOT a member of Administrators**.

Reversal: Settings → Accounts → Other users → Engineering → Remove.
