# Claude Desktop RTL v0.1.0

Initial Windows MVP.

## Included

- Native Windows launcher.
- Runtime RTL/BiDi ASAR patch for copied Claude Desktop app.
- Electron ASAR integrity resource update for the copied executable.
- Automatic rebuild when the official Claude Desktop app changes.
- Desktop shortcut creation.
- NPM CLI package tarball.
- Experimental macOS NPM runner.
- English and Hebrew documentation.
- Security notes and threat model.

## Artifacts

```text
ClaudeDesktopRTL.exe
SHA256: F17A52740B1C313382484A61220BA25D73EA6C2DACD5DC1A23F999E0BFCB0BF9

claude-desktop-rtl-0.1.0.tgz
SHA256: 54EB58C00FDB70FC27242F043A5D961E5D83BB87F712F98026B1A5962C87E2F1
```

## Known Limitations

- Windows EXE is verified. macOS NPM runner is experimental and not yet verified on real Mac hardware.
- Unsigned executable.
- No MSI yet.
- No signed/notarized macOS `.app`/`.dmg` yet.
- The patch may need updates when Claude Desktop changes its internal ASAR layout.
