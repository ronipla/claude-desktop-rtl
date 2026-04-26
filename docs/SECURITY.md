# Security

## Security Posture

Claude Desktop RTL is a local desktop utility. It does not run a server, does not expose an HTTP API, and does not intentionally collect or transmit user data.

The main security-sensitive behavior is local code execution:

- The EXE extracts embedded scripts.
- The scripts copy and patch a local Electron app.
- The copied app is launched as the current user.

## What The Tool Does Not Do

- It does not modify the official Claude Desktop installation.
- It does not require administrator rights.
- It does not install a service.
- It does not add a startup entry.
- It does not open inbound network ports.
- It does not read Claude conversation contents.
- It does not collect tokens, cookies, or credentials.
- It does not bundle Anthropic/Claude binaries.

## Files And Permissions

All runtime writes are under:

```text
%LOCALAPPDATA%\ClaudeDesktopRTL
```

This is per-user writable storage. That is intentional: the tool should not need admin rights. The tradeoff is that local malware running as the same user could tamper with those files.

## Current Risks

### Unsigned EXE

The executable is not code-signed. Windows SmartScreen may warn users, and users cannot cryptographically verify publisher identity.

Mitigation:

- Publish SHA256 hashes.
- Add Authenticode code signing before broad distribution.
- Prefer GitHub Releases with checksums.

### Embedded PowerShell

The native launcher extracts and runs PowerShell scripts with `ExecutionPolicy Bypass`. This is common for local tooling but must be treated as code execution.

Mitigation:

- Keep scripts small and auditable.
- Sign scripts or verify embedded resource hashes in a future version.
- Avoid downloading code at runtime.

### Scheduled Task

The tool creates a current-user scheduled task named `ClaudeDesktopRTL` to launch the copied Claude app.

Mitigation:

- The task is recreated each run.
- It runs only the copied `Claude.exe` path.
- Future versions should consider a randomized task name or direct launch fallback where possible.

### Patch Fragility

Claude Desktop can change its internal ASAR layout. A future update may make the fixed patch marker invalid.

Mitigation:

- The patcher fails closed if markers are not found.
- The runner rebuilds when the official app changes.
- Release testing should include the latest Claude Desktop version.

### Experimental macOS Runner

The macOS path copies `Claude.app` to `~/Applications/Claude Desktop RTL.app`, patches the copied ASAR, removes quarantine metadata where possible, and ad-hoc signs the copied app.

Mitigation:

- Keep macOS marked experimental until tested on real Mac hardware.
- Do not claim enterprise readiness without Apple Developer ID signing and notarization.
- Prefer a signed and notarized `.dmg` before recommending workplace installation.
- Keep the design copy-based; do not patch the official `Claude.app` in place.

## Reporting Security Issues

Open a private security advisory on GitHub if available, or contact the maintainer privately before publishing exploit details.

Please include:

- Windows version.
- Claude Desktop version.
- Claude Desktop RTL version/hash.
- Reproduction steps.
- Expected and actual behavior.
