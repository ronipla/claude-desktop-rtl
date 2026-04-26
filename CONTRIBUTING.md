# Contributing

## Development

Use Windows for the current MVP.

Build:

```powershell
.\Build-ClaudeDesktopRTL-All.ps1
```

Run tests manually using `docs/TESTING.md`.

## Security-sensitive changes

Changes to these files require careful review:

- `ClaudeDesktopRTL-Portable.ps1`
- `Patch-Claude-Asar-RTL.ps1`
- `Patch-Claude-Exe-AsarIntegrity.ps1`
- `ClaudeDesktopRTLLauncher.asm`
- `ClaudeDesktopRTLLauncher.rc`

Before merging:

- Confirm official Claude Desktop is not modified.
- Confirm runtime writes stay under `%LOCALAPPDATA%\ClaudeDesktopRTL`.
- Confirm no secrets are logged.
- Confirm process killing remains path-scoped.
- Confirm the E2E flow passes.
