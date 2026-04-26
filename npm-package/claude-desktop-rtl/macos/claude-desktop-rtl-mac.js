#!/usr/bin/env node
"use strict";

const fs = require("node:fs");
const os = require("node:os");
const path = require("node:path");
const { spawnSync } = require("node:child_process");
const { patchAsar } = require("../lib/patch-asar");

const commands = new Set(["run", "install", "status", "reset"]);

function run(command, args, options = {}) {
  const result = spawnSync(command, args, {
    stdio: options.stdio || "inherit",
    encoding: "utf8",
    ...options
  });
  if (result.error) {
    throw result.error;
  }
  if (options.allowFailure) {
    return result;
  }
  if (result.status !== 0) {
    throw new Error(`${command} ${args.join(" ")} failed with exit code ${result.status}`);
  }
  return result;
}

function copyApp(source, destination) {
  fs.rmSync(destination, { recursive: true, force: true });
  fs.mkdirSync(path.dirname(destination), { recursive: true });
  run("cp", ["-R", source, destination]);
}

function findClaudeApp() {
  const explicit = process.env.CLAUDE_DESKTOP_APP;
  const candidates = [
    explicit,
    "/Applications/Claude.app",
    path.join(os.homedir(), "Applications", "Claude.app"),
    "/Applications/Claude Desktop.app",
    path.join(os.homedir(), "Applications", "Claude Desktop.app")
  ].filter(Boolean);

  for (const candidate of candidates) {
    const asar = path.join(candidate, "Contents", "Resources", "app.asar");
    if (fs.existsSync(asar)) {
      return candidate;
    }
  }

  throw new Error("Claude.app was not found. Install Claude Desktop first, or set CLAUDE_DESKTOP_APP=/path/to/Claude.app.");
}

function appSignature(sourceApp) {
  const asar = path.join(sourceApp, "Contents", "Resources", "app.asar");
  const mainExecutableDir = path.join(sourceApp, "Contents", "MacOS");
  const asarStat = fs.statSync(asar);
  let executablePart = "no-macos-executable";

  if (fs.existsSync(mainExecutableDir)) {
    const executables = fs.readdirSync(mainExecutableDir).sort();
    if (executables[0]) {
      const executablePath = path.join(mainExecutableDir, executables[0]);
      const executableStat = fs.statSync(executablePath);
      executablePart = `${executables[0]}|${executableStat.size}|${executableStat.mtimeMs}`;
    }
  }

  return `${sourceApp}|${asarStat.size}|${asarStat.mtimeMs}|${executablePart}`;
}

function signAdHoc(appPath) {
  run("xattr", ["-dr", "com.apple.quarantine", appPath], { allowFailure: true });
  run("codesign", ["--force", "--deep", "--sign", "-", appPath]);
}

function paths() {
  const root = path.join(os.homedir(), "Library", "Application Support", "ClaudeDesktopRTL");
  const appsDir = path.join(os.homedir(), "Applications");
  const injectedApp = path.join(appsDir, "Claude Desktop RTL.app");
  return {
    root,
    appsDir,
    injectedApp,
    marker: path.join(root, "source.marker"),
    log: path.join(root, "ClaudeDesktopRTL.log"),
    asar: path.join(injectedApp, "Contents", "Resources", "app.asar")
  };
}

function log(file, message) {
  fs.mkdirSync(path.dirname(file), { recursive: true });
  fs.appendFileSync(file, `${new Date().toISOString()} ${message}\n`);
}

function status() {
  const p = paths();
  let official = null;
  try {
    official = findClaudeApp();
  } catch {
    official = null;
  }
  console.log(JSON.stringify({
    platform: "darwin",
    root: p.root,
    officialClaudeApp: official,
    injectedApp: p.injectedApp,
    injectedExists: fs.existsSync(p.injectedApp),
    asarExists: fs.existsSync(p.asar),
    log: p.log,
    tested: false,
    note: "macOS support is experimental until validated on a real Mac."
  }, null, 2));
}

function main() {
  const mode = process.argv[2] || "run";
  if (!commands.has(mode)) {
    throw new Error(`Unknown macOS command: ${mode}`);
  }

  const p = paths();
  fs.mkdirSync(p.root, { recursive: true });
  fs.mkdirSync(p.appsDir, { recursive: true });
  log(p.log, `Starting mode=${mode}`);

  if (mode === "status") {
    status();
    return;
  }

  if (mode === "reset") {
    fs.rmSync(p.injectedApp, { recursive: true, force: true });
    fs.rmSync(p.marker, { force: true });
    log(p.log, "Reset completed");
    console.log(`Reset completed: ${p.root}`);
    return;
  }

  const source = findClaudeApp();
  const signature = appSignature(source);
  const existingSignature = fs.existsSync(p.marker) ? fs.readFileSync(p.marker, "utf8") : null;
  const needsCopy = !fs.existsSync(p.injectedApp) || existingSignature !== signature;

  if (needsCopy) {
    log(p.log, `Copying from ${source}`);
    copyApp(source, p.injectedApp);
    fs.writeFileSync(p.marker, signature);
  }

  log(p.log, "Patching ASAR");
  const result = patchAsar(p.asar, path.join(p.root, "app.asar.pre-rtl-bak"));
  log(p.log, `mainView.js SHA256: ${result.mainViewSha256}`);

  log(p.log, "Ad-hoc signing copied app");
  signAdHoc(p.injectedApp);

  if (mode === "install") {
    console.log(`Installed Claude Desktop RTL at ${p.injectedApp}`);
    log(p.log, "Install completed");
  } else {
    run("open", ["-n", p.injectedApp]);
    log(p.log, "Launched");
  }
}

try {
  main();
} catch (error) {
  console.error(error.stack || error.message);
  process.exit(1);
}
