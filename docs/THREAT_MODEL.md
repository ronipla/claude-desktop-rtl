# Threat Model

## Scope

In scope:

- Windows native launcher.
- PowerShell runtime runner.
- ASAR patcher.
- EXE integrity resource patcher.
- NPM CLI wrapper.
- Experimental macOS NPM runner.

Out of scope:

- Claude Desktop internals beyond the copied files being patched.
- Anthropic account security.
- Windows package manager security.
- Browser/session storage owned by Claude Desktop.
- Production macOS packaging, signing, and notarization.

## Assumptions

- The user intentionally installs and runs this tool.
- The official Claude Desktop app is already installed locally.
- The current Windows user account is trusted.
- The machine is not already compromised by same-user malware.
- The tool is distributed through a trusted GitHub repository or release channel.

## Assets

- User trust in the downloaded EXE/package.
- Local Claude Desktop app integrity.
- Claude user session and account state handled by Claude Desktop.
- `%LOCALAPPDATA%\ClaudeDesktopRTL` runtime files.
- Build artifacts and GitHub release assets.

## Trust Boundaries

| Boundary | Description | Security relevance |
| --- | --- | --- |
| User to downloaded artifact | User runs `ClaudeDesktopRTL.exe` or npm package. | Artifact tampering would lead to code execution. |
| Launcher to `%LOCALAPPDATA%` | EXE extracts scripts to user-writable storage. | Same-user tampering is possible. |
| Runner to official Claude package | Runner reads/copies from `WindowsApps`. | It trusts the installed Claude package. |
| Runner to copied Claude app | Runner modifies copied ASAR and EXE resource. | Integrity must match or Electron refuses to load. |
| Runner to scheduled task | Runner creates a current-user scheduled task. | Task command must stay constrained to copied Claude path. |
| macOS runner to `~/Applications` | Runner copies and patches `Claude.app` under the user's home directory. | Same-user tampering and Gatekeeper behavior must be considered. |

## Entry Points

- `ClaudeDesktopRTL.exe`
- `ClaudeDesktopRTL-Portable.ps1`
- `claude-rtl` NPM CLI
- `macos/claude-desktop-rtl-mac.js`
- Desktop shortcut `Claude Desktop RTL.lnk`
- Build scripts

## Threats And Mitigations

### T1: Malicious or tampered release artifact

Impact: High. Running a tampered EXE or npm package gives arbitrary code execution as the user.

Likelihood: Medium until code signing and release provenance are added.

Existing controls:

- Small source footprint.
- SHA256 hashes documented.
- No runtime network code download.

Recommended controls:

- Authenticode signing.
- GitHub Release checksums.
- Reproducible build notes.
- Separate CI build provenance.

### T2: Same-user tampering of extracted payload

Impact: Medium. Files under `%LOCALAPPDATA%` are writable by the user and therefore by malware running as that user.

Likelihood: Low to medium, depending on endpoint hygiene.

Existing controls:

- Payload is re-extracted by the EXE on run.

Recommended controls:

- Verify embedded payload hashes before execution.
- Prefer running directly from embedded resources in a future version.
- Code-sign scripts or verify signatures.

### T3: Accidental damage to official Claude installation

Impact: Medium. Damaging official app files could break Claude Desktop.

Likelihood: Low.

Existing controls:

- The tool copies Claude to `%LOCALAPPDATA%`.
- It patches only the copied app.
- It does not require admin rights.

Recommended controls:

- Keep this design.
- Never add in-place patching of `WindowsApps`.

### T4: Killing unrelated Claude processes

Impact: Low to medium. A broad process kill could interrupt Claude Code or other tools.

Likelihood: Low.

Existing controls:

- Process filtering is path-scoped to desktop Claude locations.
- Claude Code paths under `.vscode` and `.antigravity` are intentionally avoided.

Recommended controls:

- Keep process filters path-based.
- Add tests for process filtering before release.

### T5: Scheduled task misuse or collision

Impact: Low to medium. A fixed task name could collide with a user-created task of the same name.

Likelihood: Low.

Existing controls:

- The task is created in the current-user context.
- The command points to the copied Claude executable.

Recommended controls:

- Use a namespaced task folder or random suffix.
- Log the task command.
- Offer a direct launch mode.

### T6: Claude update breaks the patch

Impact: Low for security, medium for reliability.

Likelihood: Medium.

Existing controls:

- Source signature detects app updates.
- Patcher fails if expected markers are missing.

Recommended controls:

- Add CI fixtures for new Claude versions where legally possible.
- Add a clear error message when unsupported.

### T7: macOS Gatekeeper or ad-hoc signing failure

Impact: Medium for reliability and user trust.

Likelihood: Medium until real Mac validation and Developer ID signing are added.

Existing controls:

- macOS is documented as experimental.
- The official `Claude.app` is copied, not modified in place.
- The runner logs to `~/Library/Application Support/ClaudeDesktopRTL/ClaudeDesktopRTL.log`.

Recommended controls:

- Test on real Apple Silicon hardware.
- Sign with Apple Developer ID.
- Notarize the `.app`/`.dmg`.
- Publish a separate macOS security review before broad distribution.

## Highest Priority Security Work

1. Code signing for `ClaudeDesktopRTL.exe`.
2. Publish checksums and release provenance.
3. Add embedded payload hash verification.
4. Add clean-room test VM release verification.
5. Add Apple Developer ID signing and notarization before production macOS distribution.
6. Add a security advisory policy in GitHub.
