# macOS Support

macOS support is experimental and has not been validated on a real Mac yet.

The intended user flow is:

```bash
npx claude-desktop-rtl run
```

## What The macOS Runner Tries To Do

The NPM runner:

1. Finds `Claude.app`.
2. Copies it to `~/Applications/Claude Desktop RTL.app`.
3. Patches `Contents/Resources/app.asar` inside the copy.
4. Re-signs the copied app with an ad-hoc signature:

```bash
codesign --force --deep --sign - "$HOME/Applications/Claude Desktop RTL.app"
```

5. Removes quarantine metadata if present.
6. Launches the copied app with `open -n`.

The official Claude app is not modified.

## Override Claude App Location

If Claude is not in `/Applications/Claude.app`, set:

```bash
export CLAUDE_DESKTOP_APP="/path/to/Claude.app"
npx claude-desktop-rtl run
```

## Expected macOS Friction

- Gatekeeper may complain because this is not Developer ID signed.
- Ad-hoc signing may not be enough on all systems.
- Claude may change its ASAR layout.
- This needs real Mac testing before being promoted from experimental to supported.

## Validation Checklist On A Real Mac

```bash
npx claude-desktop-rtl status
npx claude-desktop-rtl install
npx claude-desktop-rtl run
```

Then verify:

- `~/Applications/Claude Desktop RTL.app` exists.
- `~/Library/Application Support/ClaudeDesktopRTL/ClaudeDesktopRTL.log` exists.
- `Contents/Resources/app.asar` contains `unicode-bidi:plaintext`.
- The copied app launches.
- Mixed Hebrew/English messages are right-aligned.

## Future Proper macOS Distribution

For public non-technical users, the right macOS package is:

- `.app` wrapper.
- `.dmg` installer.
- Apple Developer ID signing.
- Notarization.
- Separate E2E testing on Apple Silicon and Intel if supported.
