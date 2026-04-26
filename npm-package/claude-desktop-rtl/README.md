# Claude Desktop RTL

Run Claude Desktop with an injected RTL/BiDi rendering fix for Hebrew mixed with English.

This package does not modify the official Claude Desktop installation.

On Windows it creates a patched copy under:

```text
%LOCALAPPDATA%\ClaudeDesktopRTL\Claude-Injected
```

On macOS it uses an experimental runner that copies `Claude.app` to:

```text
~/Applications/Claude Desktop RTL.app
```

## Usage

```bash
npx claude-desktop-rtl run
```

Or install globally:

```bash
npm install -g claude-desktop-rtl
claude-rtl run
```

## Commands

```bash
claude-rtl run       Install/update and launch Claude Desktop RTL
claude-rtl install   Install/update and create the desktop shortcut
claude-rtl status    Show current install status
claude-rtl reset     Remove the injected copy so it is rebuilt next run
```

## Notes

Windows is the verified path. macOS support is experimental until tested on real Mac hardware.

A production macOS release should use a signed and notarized `.app`/`.dmg` because Gatekeeper, code signing, and app bundle integrity are different from Windows.
