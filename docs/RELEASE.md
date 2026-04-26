# Release Process

## Build

```powershell
.\Build-ClaudeDesktopRTL-All.ps1
```

Expected outputs:

```text
dist/ClaudeDesktopRTL.exe
dist/claude-desktop-rtl-0.1.0.tgz
```

## Verify

```powershell
Get-FileHash .\dist\ClaudeDesktopRTL.exe -Algorithm SHA256
Get-FileHash .\dist\claude-desktop-rtl-0.1.0.tgz -Algorithm SHA256
```

Run the E2E checklist in `docs/TESTING.md`.

## GitHub Release

After GitHub authentication is configured:

```powershell
gh repo create ronipla/claude-desktop-rtl --public --source . --remote origin --push
gh release create v0.1.0 .\dist\ClaudeDesktopRTL.exe .\dist\claude-desktop-rtl-0.1.0.tgz --title "Claude Desktop RTL v0.1.0" --notes-file .\docs\RELEASE_NOTES_v0.1.0.md
```

## NPM Publish

From `npm-package/claude-desktop-rtl`:

```powershell
npm publish --access public
```

Before publishing, verify package contents:

```powershell
npm pack --dry-run
```

## MSI

MSI is not part of this MVP. Recommended future path:

- WiX Toolset.
- Per-user install by default.
- Signed MSI and signed EXE.
- GitHub Actions release build.

## macOS

macOS requires a separate implementation:

- `.app` bundle wrapper.
- `.dmg` or `.pkg` installer.
- Apple Developer ID signing.
- Notarization.
- Quarantine handling.

Do not reuse the Windows patcher without a separate macOS security review.
