# Testing

## Manual E2E Test Performed

The final Windows artifact was tested end-to-end on Windows.

Steps:

```powershell
.\ClaudeDesktopRTL-Portable.ps1 -Mode reset
.\dist\ClaudeDesktopRTL.exe
```

Verified:

- The executable returned exit code `0`.
- `%LOCALAPPDATA%\ClaudeDesktopRTL\Claude-Injected\Claude.exe` exists.
- `%LOCALAPPDATA%\ClaudeDesktopRTL\Claude-Injected\resources\app.asar` exists.
- The patched ASAR contains the marker `unicode-bidi:plaintext`.
- The desktop shortcut `Claude Desktop RTL.lnk` exists.
- Claude processes are running from `%LOCALAPPDATA%\ClaudeDesktopRTL\Claude-Injected\Claude.exe`.
- A desktop screenshot confirmed Claude Desktop was open after launch.

## NPM Package Test Performed

The tarball was extracted and the embedded runner was executed in status mode.

```powershell
tar -xzf .\dist\claude-desktop-rtl-0.1.0.tgz -C .\dist\npm-e2e-extract
.\dist\npm-e2e-extract\package\windows\ClaudeDesktopRTL-Portable.ps1 -Mode status
```

Verified:

- Tarball structure matches npm package layout: `package/...`.
- The embedded PowerShell runner can locate the official Claude app.
- The existing injected copy is detected.

## Known Test Gaps

- `npm install -g` was not completed in the Codex environment because Node/npm failed due to a local crypto/provider runtime issue.
- SmartScreen behavior was not tested because the EXE is unsigned.
- MSI installation was not tested because MSI/WiX tooling is not part of this MVP.
- macOS was not tested because this implementation is Windows-specific.

## Recommended Release Checklist

- Rebuild with `.\Build-ClaudeDesktopRTL-All.ps1`.
- Run the manual E2E test above.
- Verify hashes:

```powershell
Get-FileHash .\dist\ClaudeDesktopRTL.exe -Algorithm SHA256
Get-FileHash .\dist\claude-desktop-rtl-0.1.0.tgz -Algorithm SHA256
```

- Test on a clean Windows user profile.
- Test after updating Claude Desktop.
- Publish artifacts as GitHub Release assets.
