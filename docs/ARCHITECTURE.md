# Architecture

## Components

- `dist/ClaudeDesktopRTL.exe`: Native Windows launcher built from `ClaudeDesktopRTLLauncher.asm` and `ClaudeDesktopRTLLauncher.rc`.
- `ClaudeDesktopRTL-Portable.ps1`: Runtime orchestrator. Finds Claude, copies it, patches it, creates a shortcut, and launches it.
- `Patch-Claude-Asar-RTL.ps1`: Binary-safe ASAR patcher. Replaces the existing Electron `insertCSS` payload and updates the affected ASAR file integrity hash.
- `Patch-Claude-Exe-AsarIntegrity.ps1`: Updates the copied `Claude.exe` `Integrity/ElectronAsar` Windows resource to match the patched ASAR header hash.
- `npm-package/claude-desktop-rtl`: NPM CLI wrapper. It dispatches to the Windows PowerShell runner on Windows and to the experimental JavaScript macOS runner on macOS.
- `npm-package/claude-desktop-rtl/lib/patch-asar.js`: Shared JavaScript ASAR patcher used by the macOS runner.
- `npm-package/claude-desktop-rtl/macos/claude-desktop-rtl-mac.js`: Experimental macOS runner that copies, patches, ad-hoc signs, and launches a per-user Claude app copy.

## Windows Runtime Flow

```text
User
  |
  v
ClaudeDesktopRTL.exe
  |
  v
extract embedded payload to %LOCALAPPDATA%\ClaudeDesktopRTL\Payload
  |
  v
ClaudeDesktopRTL-Portable.ps1
  |
  +--> find official Claude Desktop package
  +--> copy official app to %LOCALAPPDATA%\ClaudeDesktopRTL\Claude-Injected
  +--> patch copied resources\app.asar
  +--> update copied Claude.exe integrity resource
  +--> create/update desktop shortcut
  +--> launch copied Claude.exe
```

## Files Written At Runtime

```text
%LOCALAPPDATA%\ClaudeDesktopRTL\
  Payload\
  Claude-Injected\
  ClaudeDesktopRTL.cmd
  ClaudeDesktopRTL.ico
  ClaudeDesktopRTL.log
  app.asar.pre-rtl-bak
  source.marker
```

## Update Detection

`ClaudeDesktopRTL-Portable.ps1` computes a source signature from the official Claude app path, `app.asar` length/timestamp, and `Claude.exe` length/timestamp. If that signature changes, the injected copy is rebuilt.

## Why Copy Instead Of Patching In Place

The official Claude Desktop app lives under `C:\Program Files\WindowsApps`, which is protected by Windows package permissions. Patching the official app in place would require elevated permissions and would increase the risk of damaging the real install.

This project instead patches only a per-user copy under `%LOCALAPPDATA%`.

## Launch Strategy

The runner launches the copied app through a current-user scheduled task. This avoids inherited process-environment/network issues observed when launching Electron directly from constrained automation shells.

The scheduled task name is:

```text
ClaudeDesktopRTL
```

It is deleted and recreated on each run.

## macOS Experimental Runtime Flow

```text
User
  |
  v
npx claude-desktop-rtl run
  |
  v
npm-package/claude-desktop-rtl/bin/claude-desktop-rtl.js
  |
  v
macos/claude-desktop-rtl-mac.js
  |
  +--> find Claude.app
  +--> copy official app to ~/Applications/Claude Desktop RTL.app
  +--> patch copied Contents/Resources/app.asar
  +--> remove quarantine metadata where possible
  +--> ad-hoc sign copied app
  +--> launch copied app with open -n
```

macOS support is intentionally implemented through NPM first because it avoids shipping a half-finished `.dmg`. A production macOS release should become a signed and notarized `.app`/`.dmg`.
