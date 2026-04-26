# Claude Desktop RTL

Run Claude Desktop on Windows with an injected RTL/BiDi rendering fix for Hebrew mixed with English.

This package does not modify the official Claude Desktop installation. It creates a patched copy under:

```text
%LOCALAPPDATA%\ClaudeDesktopRTL\Claude-Injected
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

The current MVP supports Windows. macOS needs a separate `.app`/`.dmg` build because Gatekeeper, code signing, and app bundle integrity are different from Windows.
