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
gh auth login
.\Publish-GitHub.ps1
```

## NPM Publish

From `npm-package/claude-desktop-rtl`:

```powershell
npm publish --access public
```

Or use the manual GitHub Actions workflow after adding the `NPM_TOKEN` repository secret:

```powershell
gh workflow run npm-publish.yml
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

The repository includes an experimental NPM-based macOS runner. It is not a production macOS distribution yet.

Production macOS distribution still requires:

- `.app` bundle wrapper.
- `.dmg` or `.pkg` installer.
- Apple Developer ID signing.
- Notarization.
- Quarantine handling.

Do not promote macOS from experimental to supported before testing it on real Mac hardware.
