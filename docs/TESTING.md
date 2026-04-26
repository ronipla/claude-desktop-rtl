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

## NPM Package Smoke Test Performed

The tarball was listed and the CLI metadata commands were executed from a clean Windows scheduled task context.

```powershell
node .\npm-package\claude-desktop-rtl\bin\claude-desktop-rtl.js --version
node .\npm-package\claude-desktop-rtl\bin\claude-desktop-rtl.js --help
tar -tf .\dist\claude-desktop-rtl-0.1.0.tgz
```

Verified:

- CLI version output is `0.1.0`.
- CLI help output renders successfully.
- Tarball structure matches npm package layout: `package/...`.
- The tarball includes `package/lib/patch-asar.js`.
- The tarball includes `package/macos/claude-desktop-rtl-mac.js`.

## JavaScript Syntax Check Performed

The Node-based files were checked from a clean Windows scheduled task context:

```powershell
node --check npm-package\claude-desktop-rtl\bin\claude-desktop-rtl.js
node --check npm-package\claude-desktop-rtl\lib\patch-asar.js
node --check npm-package\claude-desktop-rtl\macos\claude-desktop-rtl-mac.js
```

Verified:

- CLI wrapper syntax is valid.
- Shared ASAR patcher syntax is valid.
- Experimental macOS runner syntax is valid.

## Known Test Gaps

- `npm install -g` was not completed in the Codex environment because Node/npm failed due to a local crypto/provider runtime issue.
- SmartScreen behavior was not tested because the EXE is unsigned.
- MSI installation was not tested because MSI/WiX tooling is not part of this MVP.
- macOS was not tested because this environment is Windows-only. The NPM package includes an experimental macOS runner, but it still needs validation on a real Mac.

## macOS Validation Needed

Run on a real Mac:

```bash
npx claude-desktop-rtl status
npx claude-desktop-rtl install
npx claude-desktop-rtl run
```

Verify:

- `~/Applications/Claude Desktop RTL.app` is created.
- `~/Library/Application Support/ClaudeDesktopRTL/ClaudeDesktopRTL.log` is created.
- The copied `Contents/Resources/app.asar` contains `unicode-bidi:plaintext`.
- The copied app launches without Gatekeeper blocking.
- Mixed Hebrew/English Claude messages render right-aligned.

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
