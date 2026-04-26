"use strict";

const crypto = require("node:crypto");
const fs = require("node:fs");

const markerStart = "n.webFrame.insertCSS(`";
const markerEnd = "`,{cssOrigin:\"author\"});";

const rtlCss = "main :is(article,[role=article],[class*=prose],[data-testid*=message],p,li,h1,h2,h3){direction:rtl!important;text-align:right!important;unicode-bidi:plaintext!important}main :is(pre,code,textarea,input,[contenteditable]){direction:ltr!important;text-align:left!important;unicode-bidi:isolate!important}";

function findBuffer(haystack, needle, from = 0) {
  return haystack.indexOf(needle, from);
}

function patchAsar(target, backupPath) {
  if (!fs.existsSync(target)) {
    throw new Error(`Target not found: ${target}`);
  }

  const bytes = fs.readFileSync(target);
  const startBytes = Buffer.from(markerStart, "utf8");
  const endBytes = Buffer.from(markerEnd, "utf8");

  const start = findBuffer(bytes, startBytes);
  if (start < 0) {
    throw new Error(`Could not find insertCSS marker in ${target}`);
  }

  const cssStart = start + startBytes.length;
  const end = findBuffer(bytes, endBytes, cssStart);
  if (end < 0) {
    throw new Error(`Could not find insertCSS end marker in ${target}`);
  }

  const oldLength = end - cssStart;
  const rtlBytes = Buffer.from(rtlCss, "utf8");
  if (rtlBytes.length > oldLength) {
    throw new Error(`RTL CSS is too long (${rtlBytes.length}) for fixed patch slot (${oldLength}).`);
  }

  const replacement = Buffer.alloc(oldLength, 0x20);
  rtlBytes.copy(replacement, 0);

  if (!backupPath) {
    backupPath = `${target}.pre-rtl-bak`;
  }
  if (!fs.existsSync(backupPath)) {
    fs.copyFileSync(target, backupPath);
  }

  replacement.copy(bytes, cssStart);

  const headerSize = bytes.readUInt32LE(12);
  const headerStart = 16;
  const headerEnd = headerStart + headerSize;
  const headerText = bytes.toString("utf8", headerStart, headerEnd);
  const headerJson = JSON.parse(headerText);
  const entry = headerJson.files[".vite"].files.build.files["mainView.js"];

  const oldHash = String(entry.integrity.hash);
  const dataStart = 8 + bytes.readUInt32LE(4);
  const fileStart = dataStart + Number(entry.offset);
  const fileSize = Number(entry.size);
  const newHash = crypto.createHash("sha256").update(bytes.subarray(fileStart, fileStart + fileSize)).digest("hex");

  const oldHashBytes = Buffer.from(oldHash, "utf8");
  const newHashBytes = Buffer.from(newHash, "utf8");
  if (newHashBytes.length !== 64 || oldHashBytes.length !== 64) {
    throw new Error("Unexpected SHA256 hash length in ASAR header.");
  }

  let replaceAt = headerStart;
  let replaced = 0;
  while (replaceAt >= 0 && replaceAt < headerEnd) {
    replaceAt = bytes.indexOf(oldHashBytes, replaceAt);
    if (replaceAt < 0 || replaceAt >= headerEnd) {
      break;
    }
    newHashBytes.copy(bytes, replaceAt);
    replaceAt += 64;
    replaced++;
  }

  if (replaced < 1) {
    throw new Error(`Could not replace ASAR integrity hash ${oldHash} in header.`);
  }

  fs.writeFileSync(target, bytes);

  return {
    target,
    backupPath,
    mainViewSha256: newHash
  };
}

module.exports = {
  patchAsar,
  rtlCss
};
