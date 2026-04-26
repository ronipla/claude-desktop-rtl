# Distribution Strategy

## Recommended Channels

### 1. GitHub Release

This is the current primary channel.

Users download:

```text
ClaudeDesktopRTL.exe
```

The release also includes:

```text
claude-desktop-rtl-0.1.0.tgz
CHECKSUMS.txt
```

### 2. NPM

NPM is best for developers and technical users:

```bash
npx claude-desktop-rtl run
```

NPM is also the first practical cross-platform route because the macOS runner can ship as JavaScript without building a `.dmg` immediately.

### 3. WinGet

WinGet is the best Windows channel after the EXE is signed:

```powershell
winget install ronipla.ClaudeDesktopRTL
```

Do not submit to WinGet before signing unless you accept SmartScreen/enterprise friction.

### 4. Signed Installer / MSI

For workplace use, this should be the main Windows target:

- Authenticode signed EXE.
- Per-user MSI.
- Clear publisher identity.
- Admin documentation.

## Why Not Only NPM?

NPM is simple for developers but poor for regular Windows users. Most users do not have Node installed and will not trust a terminal-based install path.

## Why Not Only EXE?

An unsigned EXE is simple but triggers SmartScreen/EDR warnings. It is acceptable for MVP testing but not ideal for workplace adoption.

## Next Hardening Steps

1. Sign `ClaudeDesktopRTL.exe`.
2. Publish NPM with provenance.
3. Add WinGet manifest after signing.
4. Build MSI.
5. Build signed/notarized macOS `.dmg`.
