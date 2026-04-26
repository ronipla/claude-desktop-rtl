#!/usr/bin/env node
"use strict";

const { spawnSync } = require("node:child_process");
const path = require("node:path");

const commands = new Set(["run", "install", "status", "reset"]);
const aliases = {
  start: "run",
  launch: "run",
  setup: "install",
  info: "status",
  clean: "reset"
};

function printHelp() {
  console.log(`Claude Desktop RTL

Usage:
  claude-rtl run       Install/update the injected copy and launch Claude
  claude-rtl install   Install/update the injected copy and desktop shortcut
  claude-rtl status    Show install status
  claude-rtl reset     Remove the injected copy so it will be rebuilt next run

Aliases:
  claude-desktop-rtl <command>
`);
}

function commandFromArg(arg) {
  if (!arg || arg === "--help" || arg === "-h" || arg === "help") {
    return null;
  }
  if (arg === "--version" || arg === "-v") {
    const pkg = require("../package.json");
    console.log(pkg.version);
    process.exit(0);
  }
  return aliases[arg] || arg;
}

const command = commandFromArg(process.argv[2]);
if (!command) {
  printHelp();
  process.exit(0);
}

if (!commands.has(command)) {
  console.error(`Unknown command: ${process.argv[2]}`);
  printHelp();
  process.exit(2);
}

if (process.platform !== "win32") {
  console.error("Claude Desktop RTL NPM MVP currently supports Windows only. macOS packaging is a separate build target.");
  process.exit(1);
}

const script = path.resolve(__dirname, "..", "windows", "ClaudeDesktopRTL-Portable.ps1");
const ps = process.env.ComSpec ? "powershell.exe" : "powershell";
const result = spawnSync(ps, [
  "-NoProfile",
  "-ExecutionPolicy",
  "Bypass",
  "-File",
  script,
  "-Mode",
  command
], {
  stdio: "inherit",
  windowsHide: false
});

if (result.error) {
  console.error(result.error.message);
  process.exit(1);
}

process.exit(result.status ?? 0);
