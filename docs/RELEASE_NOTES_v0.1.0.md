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
SHA256: A22FC1CADD415D33D6DEFEB354E44E08CA302FDC89A222484450818CA0370040

claude-desktop-rtl-0.1.0.tgz
SHA256: A2B9F7564312F62E4367BDA5704FE93920EAC969BB99420A091B244F235F35E9
```

## Known Limitations

- Windows EXE is verified. macOS NPM runner is experimental and not yet verified on real Mac hardware.
- Unsigned executable.
- No MSI yet.
- No signed/notarized macOS `.app`/`.dmg` yet.
- The patch may need updates when Claude Desktop changes its internal ASAR layout.
