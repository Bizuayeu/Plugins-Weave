// Version-sync guard: src/content.js's EXPORTER_VERSION is what each Loop header
// prints as `Exporter: Fuhito v...`, and it must equal manifest.json "version".
// The two drifted twice (v0.1.1, v0.2.2) because nothing compared them.
// content.js is an IIFE that touches window, so it is read as text, not required.
"use strict";

const test = require("node:test");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");

const ROOT = path.join(__dirname, "..");

test("EXPORTER_VERSION in src/content.js equals manifest.json version", () => {
  const manifest = JSON.parse(fs.readFileSync(path.join(ROOT, "manifest.json"), "utf8"));
  const source = fs.readFileSync(path.join(ROOT, "src", "content.js"), "utf8");
  const match = source.match(/const EXPORTER_VERSION = "([^"]+)";/);
  assert.ok(match, "EXPORTER_VERSION declaration not found in src/content.js");
  assert.equal(match[1], manifest.version);
});
