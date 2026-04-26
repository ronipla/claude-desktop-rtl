# Claude Desktop RTL

Claude Desktop RTL is a Windows MVP that launches Claude Desktop with an injected RTL/BiDi rendering fix for Hebrew mixed with English.

It is not an Anthropic product and is not affiliated with Anthropic. It does not ship Claude Desktop or modify the official installation in `C:\Program Files\WindowsApps`.

## What It Does

- Finds the locally installed Claude Desktop package.
- Copies the app folder to `%LOCALAPPDATA%\ClaudeDesktopRTL\Claude-Injected`.
- Patches the copied `resources\app.asar` to force RTL alignment for message text.
- Updates Electron ASAR integrity metadata inside the copied `Claude.exe`.
- Launches the copied Claude Desktop app.
- Creates a desktop shortcut named `Claude Desktop RTL`.
- Rebuilds the injected copy automatically when the official Claude Desktop app changes.

## Download / Run

Use the Windows executable:

```powershell
.\dist\ClaudeDesktopRTL.exe
```

The current MVP artifact is:

```text
dist/ClaudeDesktopRTL.exe
SHA256: B60C47129F1573B3F3BC6D2324B75F908EFF38051239A77920D8C2B6C5B9130C
```

Windows may show a SmartScreen warning because the executable is not code-signed yet.

## NPM Usage

Local tarball:

```powershell
npm install -g .\dist\claude-desktop-rtl-0.1.0.tgz
claude-rtl run
```

After publishing to npm:

```powershell
npx claude-desktop-rtl run
```

Available commands:

```powershell
claude-rtl run
claude-rtl install
claude-rtl status
claude-rtl reset
```

## Build

Requirements:

- Windows.
- Claude Desktop installed from the Microsoft Store/package.
- Visual Studio Build Tools 2019 with `ml64.exe`, `link.exe`, and Windows SDK `rc.exe`.
- PowerShell 7 is preferred. Windows PowerShell is used as a fallback.
- 7-Zip/tar is only needed for the npm tarball build path.

Build all artifacts:

```powershell
.\Build-ClaudeDesktopRTL-All.ps1
```

Build only the native EXE:

```powershell
.\Build-ClaudeDesktopRTL-NativeLauncher.ps1
```

Build only the NPM package tarball:

```powershell
.\Build-ClaudeDesktopRTL-Npm.ps1
```

## How It Works

The native launcher embeds the PowerShell patching scripts and icon as Windows resources. On run, it extracts those files to:

```text
%LOCALAPPDATA%\ClaudeDesktopRTL\Payload
```

Then it runs `ClaudeDesktopRTL-Portable.ps1`, which:

1. Locates the official Claude Desktop install path from the Windows AppModel package registry.
2. Copies the official app folder into `%LOCALAPPDATA%\ClaudeDesktopRTL\Claude-Injected`.
3. Patches the copied `resources\app.asar`.
4. Updates the copied `Claude.exe` Electron ASAR integrity resource.
5. Creates/updates the desktop shortcut.
6. Launches the copied Claude app through a current-user scheduled task.

The official Claude Desktop installation is not changed.

## Documentation

- Hebrew README: [README.he.md](README.he.md)
- Architecture: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)
- Testing: [docs/TESTING.md](docs/TESTING.md)
- Security: [docs/SECURITY.md](docs/SECURITY.md)
- Threat model: [docs/THREAT_MODEL.md](docs/THREAT_MODEL.md)
- Release process: [docs/RELEASE.md](docs/RELEASE.md)

## Current Limitations

- Windows MVP only.
- The executable is not code-signed yet.
- MSI is not built yet.
- macOS requires a separate `.app`/`.dmg` implementation because Gatekeeper, signing, app bundle layout, and quarantine behavior are different.
- The patch is tied to Claude Desktop's current Electron/ASAR layout and may need updates when Claude changes its internal build.
