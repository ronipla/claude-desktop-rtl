# Claude Desktop RTL v0.1.0

Initial Windows MVP.

## Included

- Native Windows launcher.
- Runtime RTL/BiDi ASAR patch for copied Claude Desktop app.
- Electron ASAR integrity resource update for the copied executable.
- Automatic rebuild when the official Claude Desktop app changes.
- Desktop shortcut creation.
- NPM CLI package tarball.
- English and Hebrew documentation.
- Security notes and threat model.

## Artifacts

```text
ClaudeDesktopRTL.exe
SHA256: B60C47129F1573B3F3BC6D2324B75F908EFF38051239A77920D8C2B6C5B9130C

claude-desktop-rtl-0.1.0.tgz
SHA256: 785AAD9090E51DDADF039BC4E919E512E9D977B7956F821B8253EA2CA5C90721
```

## Known Limitations

- Windows only.
- Unsigned executable.
- No MSI yet.
- No macOS build yet.
- The patch may need updates when Claude Desktop changes its internal ASAR layout.
