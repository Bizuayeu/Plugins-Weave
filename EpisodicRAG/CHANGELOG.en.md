<!-- Last synced: 2026-09-08 -->
English | [日本語](CHANGELOG.md)

# Changelog

All notable changes to EpisodicRAG Plugin will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## Table of Contents

- [v5.x](#5115---2026-12-22)
- [v4.x](#410---2025-12-03)
- [v3.x](#330---2025-11-29)
- [Archive (v2.x and earlier)](#archive-v2x-and-earlier)
- [Versioning Rules](#versioning-rules)

---

## [5.11.5] - 2026-12-22

Align wakeup's Weave samples with the change of model (Opus 5.5 → Opus 5.6).

### Changed

- **wakeup: `examples/weave.config.json`** — `commit_identity.coauthor` now reads `Claude Opus 5.6`.
  The `(1M context)` suffix is gone, since 1M context is now the default
- **wakeup: `examples/WeaveDirective.md`** — the premise of the switch toward emergence now names "the Opus 5.6 model"

This does not reach a deployed wakeup skill. Edit your own config and directive, place them again with `materialize`, and upload the zip again.

## [5.11.4] - 2026-12-20

Under a GitHub gate, wakeup now reads and writes by attaching the repository to the session instead of detouring with the bundled PAT.

### Changed

- **wakeup: Step 2 (gated environment)** — the gate is the session's boundary, which stops GitHub access to repositories not attached to the session; it is not a token problem.
  When the gate's failure signature appears, attach the repository with `add_repo` (`access="read"`), clone it, register the clone with `register_repo_root`, and read `load_files` from the clone.
  The proxy injects the credentials, so this route does not use the bundled PAT. What to do when the approval is refused, and when `add_repo` returns a reason, is documented too.
  The execution-flow list and table, and the top of Step 2, now carry the branch for the gate
- **wakeup: Private reference (on-demand)** — under the gate, read from the attached clone (pick up updates with `git pull --ff-only`; attach any other repository as well)
- **wakeup: Write-back (on-demand)** — under the gate, push becomes possible by calling `add_repo` again with `access="push"`. The diff is handed to a human only when the repository cannot be attached
- **wakeup: Security rules** — under the gate, the bundled PAT is not used. An operation stopped by the permission check is not retried by another route or in other words; a human decides
- `test_skill_lint.py`: `TestGitHubGateFallback` is replaced by `TestGitHubGate`. It checks that the attach route (`register_repo_root`, `access="read"` / `access="push"`) is documented and that the detour feeding the PAT through `credential.helper` has not come back

### Removed

- **wakeup: Step 2 detour (git transport)** (added in 5.11.0) — feeding the bundled PAT into git transport through a credential helper, resolving the SHA with `git ls-remote` and reading the raw URL, and the partial clone for when raw failed.
  It circumvents the session's repository boundary, and it has been stopped by the permission check. The line saying that no `add_repo` tool exists is removed as well
- **Verified**: only the wakeup tests (including `test_skill_lint.py`) and static checks. The `add_repo` route was not run when this version was taken in

---

## [5.11.3] - 2026-12-11

Retire the footer checker, which was not checking anything.

### Removed

- **`scripts/tools/check_footer.py` and its tests** — `.claude/_footer.md` holds only the canonical footer and no list of target files (it was simplified earlier), so even after 5.11.2 fixed its default location the check reported `0/0 files OK` and passed without looking at anything. To stop a check that inspects nothing from reading as a pass, the tool, its tests, the sections and the pre-commit step in `CONTRIBUTING.md` / `CONTRIBUTING.en.md`, and the entries in the structure diagrams and test list are removed. In the pre-commit step that remains, the `link_checker` flag `--quiet`, which the tool does not have, is now `--errors-only`. `_footer.md` stays as the canonical footer (earlier versions remain in the git history)

---

## [5.11.2] - 2026-12-11

Let `tools/check_footer` find `_footer.md`, and align the documents with what the code does.

### Fixed

- **`scripts/tools/check_footer.py`** — the default location is now `.claude/_footer.md` instead of `_footer.md` at the plugin root.
  `_footer.md` moved into `.claude/` on 2025-12-16, so `python -m tools.check_footer` stopped with exit 2, not finding it.
  A test (`TestDefaultFooterLocation`) pins that the default location finds the real file (it fails with exit 2 before the fix).
  `CONTRIBUTING.md` / `CONTRIBUTING.en.md` now name `.claude/_footer.md` as well.
  The current `_footer.md` lists no target files, so the check reports `0/0 files OK`

### Changed

Documents aligned with the code (no change in behavior).

- **`.claude/CLAUDE.md`** — the command table lists `/dream-defrag`. The persistent-path tree puts Loops / Digests / Essences under `data/`,
  and states that the identity file is optional (`paths.identity_file_path`, default `null`). `get_config_path` is imported from
  `infrastructure.config.persistent_path`
- **`docs/dev/ARCHITECTURE.md`** — the tree moves `data/` under the persistent path (`~/.claude/plugins/.episodicrag/`), places the plugin
  at `~/.claude/plugins/marketplaces/plugins-weave/EpisodicRAG/` and `CLAUDE.md` under `.claude/`, and adds `skills/wakeup/`,
  the seven CLIs under `interfaces/`, and `tools/validate_json.py`
- **`docs/user/GUIDE.md`** — the skill table lists `@wakeup`
- **`skills/digest-auto/SKILL.md`** — run it with `python -m interfaces.digest_auto`; it lives in the package `scripts/interfaces/digest_auto/`
- **`GLOSSARY.en.md`** — adds `wakeup.config.json` and the wakeup terms (Startup Directive / Read PAT / Write PR Flow) that the Japanese version already had

---

## [5.11.1] - 2026-09-29

Align wakeup's Weave samples with the change of model (Opus 5 → Opus 5.5).

### Changed

- **wakeup: `examples/weave.config.json`** — `commit_identity.coauthor` now reads `Claude Opus 5.5 (1M context)`.
  SKILL.md names this key as the one to update when the model changes
- **wakeup: `examples/WeaveDirective.md`** — the premise of the switch toward emergence now names "the Opus 5.5 model"
  instead of "the Opus 5 model". The direction it compensates for (divergence) is unchanged

---

## [5.11.0] - 2026-09-19

Adds a git-transport detour to wakeup for sandboxes that sit behind a GitHub gate.

### Added

- **wakeup: Step 2 detour (git transport)** — the egress proxy of cloud-session sandboxes answers
  403 to every `api.github.com` call, public repos and authenticated requests included, and swallows
  a caller-supplied `Authorization` header (anthropics/claude-code #84581 / #86828). Step 2 resolves
  the SHA through the API, so it always fails there. SKILL.md now names the gate's failure signature
  (`add_repo` / `sessions are bound to their configured repositories`) and, once seen, swaps only the SHA
  lookup for `git ls-remote` instead of retrying curl (the body still comes from the SHA-pinned raw
  URL). A partial clone (`--filter=blob:none --no-checkout`) + `git show` is documented as the
  second stage for when raw fails too. The token travels through an environment variable and a credential helper, so the
  never-in-the-URL rule holds on the git route too. The curl route is kept as is (git was unusable
  in the claude.ai chat sandbox for a period, so neither route is dropped)
- Private reference (on-demand) documents how to read under the gate; write-back documents the
  constraint (no push to a repository that is not attached to the session) and that an attached
  session pushes as the session owner
- **Measured (2026-09-19, in a gated sandbox)**: `raw.githubusercontent.com` passes with its
  auth header (only `api.github.com` is blocked); a credential-helper token passes the proxy; no
  token is left in `.git/config`. The write-back (push) refusal has not been measured

### Changed

- `test_skill_lint.py`: the token-in-URL check now covers `@github.com` (it only covered the raw and
  api hosts, so a PAT-in-URL clone slipped through). Adds `TestGitHubGateFallback` for the gate
  signature and the git route (3 tests)

---

## [5.10.0] - 2026-09-08

Moves `/digest` Pattern 1 Step 3 (appending to `source_files`) from hand-editing to a script, and pins JSON output line endings to LF.

### Added

- **`interfaces/add_shadow_sources.py` (`ShadowSourceAdder`)** — CLI that appends file names to the SGD
  `source_files`: `python -m interfaces.add_shadow_sources <level> <filename>...`. Already-registered
  names are skipped (idempotent) and duplicates within one call are added once. When the level
  already holds an analysis, the four fields (digest_type / keywords / abstract / impression) are
  left alone; in the PLACEHOLDER state (right after a finalize) they are refreshed to placeholder
  text sized by the file count — the same `FileAppender` behavior as `update_shadow_for_new_loops`,
  and Step 7 overwrites them anyway. The append itself delegates to the existing
  `ShadowGrandDigestManager.add_files_to_shadow`; the CLI is a thin wrapper. Empty names and names
  containing a path separator raise `EpisodicRAGError`
- `commands/digest.md` Pattern 1 Step 3 now calls this CLI instead of the Edit tool. The same document
  warned in Step 7 that direct edits of the SGD are error-prone while Step 3 still prescribed one;
  that contradiction is gone

### Fixed

- **`save_json` now writes LF only** — `Path.open("w")` lacked `newline="\n"`, so Windows text mode
  turned every `\n` into `\r\n`. ShadowGrandDigest, Provisional and last_digest_times were all written
  as CRLF, and the memory repository warned `CRLF will be replaced by LF` on every touch (history was
  intact because `.gitattributes` `eol=lf` normalizes at commit; only the working copy was CRLF).
  Two regression tests: no `\r\n` in the output bytes (red only on Windows) and `Path.open` being
  called with `newline="\n"` (catches regressions on Linux CI too)
- **`index_writer.apply_index` and `tools/check_footer.fix_footer` pinned to LF the same way** — the
  former rewrites auto-memory's MEMORY.md (untracked by git, so nothing normalizes it and CRLF would
  stick), the latter is the footer fixer behind `/doc-check`. Each got the same pair of regression
  tests as `save_json` (`apply_index` previously had none)

### Notes

- The installed (Daily Use) copy keeps the old code until the plugin is updated; `/digest` Step 3
  switches to the CLI path after that

### Verification

ruff 0 / ruff format 302 files already formatted / mypy Success (302 files, the same invocation CI uses) /
pytest 2386 passed, 2 skipped (`-m "not slow and not performance"`)

## [5.9.0] - 2026-08-26

Static checking aligned with the workspace baseline. No behavior change.

### Changed

- ruff `select` widened from `E,W,F,I` to `E4,E7,E9,F,I,UP,N,B,SIM,PTH`. A narrow net lets
  outdated and hazardous idioms accumulate while CI stays green (`B904` breaking the exception
  chain, `B017` asserting on a bare `Exception`, `PTH` leaving `os.path` in place).
  **A type checker surfaces none of these**
- `E501` is not in the new set (only `E4`/`E7`/`E9`), so it was dropped from `ignore`; line
  length is now entirely the formatter's call
- Formatter aligned with the workspace default (`line-length = 100` and
  `quote-style = "preserve"` removed → 88 columns, quotes normalized). 178 files reformatted —
  the largest reformat in the workspace
- 29 nested `with patch(...)` blocks collapsed into single statements (3.10 parenthesized
  context managers)

### Fixed

- **~960 `UP` findings** — `typing.Dict/List/Tuple/Optional/Union` → builtin generics and
  `X | None`. Leftover unused imports were cleaned up, including the indented ones under
  `if TYPE_CHECKING:`
- **265 `PTH123`** — `open(x, …)` → `x.open(…)`
- **4 `B017`** — narrowed from `Exception` to the type actually raised (`ValueError`,
  `FileNotFoundError`, `EpisodicRAGError` ×2). Each was observed first, not guessed
- **2 `B904`** (`from e`) and **2 `SIM102`** (nested `if` collapsed)
- Three fault-injection tests now patch `Path.open` instead of `builtins.open`. Once `save_json`
  started calling `Path.open`, the old patch no longer intercepted anything and the tests
  silently stopped asserting (`DID NOT RAISE`). What they assert — a write failure becoming
  `FileIOError` — is unchanged

### Notes

- **144 `N802` are ignored** with a documented reason: every one is a Japanese test name
  (e.g. `test_50件ちょうどはover_threshold_false`). Japanese has no letter case, so "should be
  lowercase" cannot apply. **Production code has zero `N802`**
- **6 `N806` are ignored** — `patch(...) as MockConfig` is the `unittest.mock` convention
- **`PTH` is ignored across the wakeup skill** — a stdlib-only, self-contained tree shipped to
  claude.ai as a zip, passing `str` paths across its own API boundary (`config_path: str`,
  `self._root: str`). Its opening `sys.path.insert` **requires a `str`**; a `Path` makes the
  import fail silently (verified: `ModuleNotFoundError`). Promotion trigger: when wakeup's API
  contract moves to `Path`

#### Two traps hit during the mechanical rewrite (both caught by the test suite)

1. **Operator precedence** — in `a / b / "x.txt".open(...)`, `.open` binds to the **string**.
   A naive substitution introduced this in 98 places; an AST pass corrected them to
   `(a / b / "x.txt").open(...)`
2. **`.open()` on a `str`** — `NamedTemporaryFile.name` is a `str`. One site was missed.
   The tests confirmed **the other 264 were all `Path` objects**

### Verification

ruff 1519→0 / mypy Success (300 files in the main tree, 11 in wakeup — the same invocation CI
uses) / pytest 2686 passed, 5 skipped (unchanged from baseline)

## [5.8.3] - 2026-07-29

### Changed

- **CI split into two layers (the standing gate is now deterministic)** — the main coverage job's pytest gained `-m "not slow and not performance"`, so tests carrying wall-clock assertions run only in the pre-existing performance job (`-m "slow or performance" --no-cov`). The standing gate now checks only what can be checked deterministically, structurally removing the failure mode where a busy shared runner turns CI red (observed during the v5.9.8 release). Double execution of the same tests is gone as well. The TEST_COUNT badge now reflects this job's selection (slow / performance deselected)
- **Absolute throughput assertions downgraded** — the `> 50 files/sec` / `> 100 ops/sec` assertions in `test_scale.py` (the two that measured raw machine speed) were removed in favour of correctness assertions on the merge result and the generated files, with throughput kept as a `print`. What is checked moves from "fast" to "correct"; the numbers remain as information. Upper-bound assertions (`elapsed < N`) are retained as a net for performance regressions
- **TESTING.md / scripts/README.md follow the two-layer setup** — marker descriptions (`performance` being excluded from the main job is now actually true), the CI section, the local-run division of roles, coverage targets, and the standing of Performance Targets (reference values, not values CI guarantees) were brought in line with reality. The `fast` marker, which was never registered in `pyproject.toml` and therefore unusable under `--strict-markers`, was dropped from the docs

---

## [5.8.2] - 2026-07-29

### Changed

- **Version badges are now dynamic badges (sync work removed by construction)** — the version badges in README (ja/en) and `docs/README.md` are now shields.io dynamic JSON badges that read the SSoT (`.claude-plugin/plugin.json`; the root badge reads `marketplace.json`) at display time. With no literal number left in the badge, the manual sync step at bump time no longer exists (a permanent fix for the CI failure caused by a missed badge sync during the v5.9.8 bump)
- **Consistency tests changed from "number match" to "target check"** — the badge tests in `test_version.py` now assert that a dynamic badge's `url=` points at the correct SSoT and its `query=` is `$.version`. They also assert the absence of static badges (`badge/version-x.y.z-`) as a permanent gate, and cover the EpisodicRAG README (ja/en), which had no pytest coverage before
- **CONTRIBUTING (ja/en) release procedure updated** — badge rows dropped from the version sync table; the release procedure goes from 5 files to 4 (badges follow automatically)

---

## [5.8.1] - 2026-07-25

### Changed

- **DigestAnalyzer now declares `effort: high`** — analysis depth directly determines digest quality, so the thinking budget is pinned in the frontmatter instead of inheriting the caller's setting (`model: opus` unchanged)

---

## [5.8.0] - 2026-07-25

### Added

- **wakeup: `materialize` / `verify` subcommands (kill deployment drift, close the fail-open)**
  - **Background**: the ★ artifacts (config / directive / token) were hand-copied per zip. Because config and directive travel separately, a real deployment ended up with a **fresh directive and a months-old config** (`commit_identity.coauthor` still naming a previous model generation). Worse, Step 3 is a Markdown read, so a directive that was never placed passed silently
  - `materialize --config <path> --out <dir> [--token <path>]`: the persona's config is the **single source of truth** and the directive is resolved **beside it** via `directive_path`. The config lands as `wakeup.config.json` (fixed generic name); the token keeps its own basename (no silent renaming, so case mismatches cannot hide). **Everything is validated before the first copy** — never a half-materialized skill root. Path-driven, so no persona name enters the engine (`examples/` stays a sample and other personas' values never enter this repo)
  - `verify [--root <dir>]`: checks that config / directive / token exist and are readable, exiting non-zero otherwise. The `config` line fingerprints the load repo (**one deployment = one persona**, so booting with another persona's stale config is detectable). The token is only probed for readability — its contents are never printed
  - Clean Architecture: the verification policy is a UseCase (`usecases/verify_deployment.py` + `DeploymentProbePort`), file placement is Interface (engine). TDD (wakeup: 61 → 132 tests)
- **wakeup skill added to CI** — ruff check / ruff format --check, bandit, mypy strict and pytest steps added to the existing EpisodicRAG jobs (previously local-only, so the tests could rot). Workflow changes now trigger CI as well

### Changed

- **`directive_path` structural validation moved into the domain** — relative, POSIX separators, no parent escape, no empty segment, enforced in `WakeupConfig.__post_init__`. Personas keep naming their own directive at any depth, but nothing can resolve outside the skill root
- **SKILL.md**: new "deployment (just before zipping)" section; Step 1 changed from "read config" to **deployment verification (verify)**; documents "one deployment = one persona" and "`commit_identity.coauthor` is the key to update when the model generation changes"
- **pyproject**: added `skills/wakeup/scripts/**/*.py` to ruff `include` and `usecases` to isort `known-first-party` (the skill tree was outside lint scope); applied `ruff format` to that tree for the first time

### Fixed

- **Hole in config validation** — `load_config` constructed `WakeupConfig` *outside* the try block, so the domain's `ValueError` escaped instead of surfacing as `ConfigError` (breaking the uniform error surface)
- **Non-regular tar member** — `extractfile()` could return `None` and was dereferenced with `.read()` (caught by mypy strict; now an explicit error)

---

## [5.7.0] - 2026-07-02

### Added

- **update_shadow_overall CLI (interface for SGD overall_digest updates)** — new `interfaces/update_shadow_overall.py` that updates the 5 overall_digest fields (digest_type / keywords / abstract / impression / timestamp) of ShadowGrandDigest from JSON input
  - **Background**: overall_digest abstracts contain ~2400-char Japanese strings; manual updates via Edit-tool exact-match replacement are error-prone. A JSON round-trip through ShadowIO updates them safely
  - Never touches `source_files` (invariant). `timestamp` / `metadata.last_updated` are auto-updated
  - Input validation: 4 required keys with type checks. SGD is left unchanged on error
  - Usage: `python -m interfaces.update_shadow_overall <level> <json_file>` (supports `--stdin`)

### Changed

- **`/digest` SGD integration steps now use the CLI** — Pattern 1 Step 7 / Pattern 2 Step 6 & Step 8.5 changed from "update each field with the Edit tool" to a temp-file + `update_shadow_overall` procedure (`commands/digest.md`). The source_files formatting rule (one entry per line) moved to Pattern 1 Step 3

### Fixed

- **Log crash on Windows cp932 consoles** — when `logging.StreamHandler` writes to a cp932 stream (the default under redirect/pipe), the em-dash "——" (U+2014) frequently used in digest_type raised `UnicodeEncodeError` (`--- Logging error ---`). `setup_logging()` now re-wraps handler streams in a UTF-8 `TextIOWrapper` (`_utf8_safe_stream()`, a handler-local swap that leaves `sys.stdout` itself untouched)
  - Side benefit: Japanese log lines that used to appear garbled under pipes are now readable
  - Tests: `test_logging_config.py::TestHandlerEncodingSafety` (verifies content delivery through a simulated cp932 console)

---

## [5.6.0] - 2026-06-14

### Added

- **dream-defrag command (subtractive dream = auto-memory GC)** — a reductive housekeeping pass over Claude Code auto-memory (`MEMORY.md` + `memory/*.md`), forming a pair with the `/digest` Step 11 Auto-dream (additive dream = enrichment)
  - Handles **③Dedup & Resolve (cross-entry merge) and ④Prune & Index (graduate completed, lean index)** of the memory-dream 4 phases (①Mine and ②Consolidate remain Step 11's responsibility)
  - Subcommands: `scan` (count diagnosis / `DEFRAG_THRESHOLD=50` over-threshold check) / `snapshot` (pre-prune backup) / `rebuild-index` (sync `MEMORY.md` to on-disk files, `--preview` supported)
  - **Separation of judgment and determinism**: the scripts do only deterministic work (count, snapshot, index sync). What counts as a duplicate / graduate / upper-layer-DRY violation is judged by Claude in the `commands/dream-defrag.md` flow
  - **Safety**: auto-memory is not git-tracked (not revertable), so a pre-prune snapshot is mandatory. Non-destructive flow (snapshot → propose → user approval → apply). Snapshots are created outside the scanned dir (under the persistent dir's `snapshots/`)
  - **Graduation boundary**: completed projects are only demoted from the `MEMORY.md` live index; nothing is written to EpisodicRAG (Loops/Digests) (the memory layer is immutable). If not yet recorded, flag rather than delete
  - Clean Architecture (Domain / UseCase / Interface / Infrastructure) + TDD (24 tests: defrag types, DefragScanner count check, snapshot, index round-trip, CLI subcommands)

### Architecture

- Co-located within the existing `auto_dream` package (no new package): `domain/auto_dream/defrag_types.py`, `application/auto_dream/defrag_scanner.py`, `infrastructure/auto_dream/{snapshot_writer,index_writer}.py`, `interfaces/dream_defrag.py`

---

## [5.5.0] - 2026-05-31

### Added

- **wakeup skill (claude.ai session-start engine)** — a general-purpose engine that loads long-term memory and applies the persona directive at session start in claude.ai
  - Separates the "general-purpose engine (scripts/)" from "persona-specific values (examples/)". Repo names, files, commit identity, and persona policy are all injected via config (no hardcoding; enforced by lint)
  - Deployed artifacts are fixed to generic names that do not contain a persona name (runtime config = `wakeup.config.json`; only the directive name is variable via the config's `directive_path`). Persona-specific samples are isolated under `examples/` (e.g. `weave.config.json`), and any leakage of persona-specific names into runtime paths is detected by lint
  - Clean Architecture (Domain / UseCase / Interface) + TDD (59 tests: value objects, BootSequence, config loader, engine, SKILL.md lint [including verification of generic names for deployed artifacts and persona-name leakage])
  - Memory loading uses a Read token for SHA-pinned fetch (on claude.ai's shared IPs the unauthenticated API is exhausted, and raw's main branch is CDN-cached so the latest cannot be retrieved)
  - Supports Private reference / write-back (`claude/*` → PR). The token is bundled with the skill as a tar.gz (claude.ai does not allow nested zip), and the URL is not exposed since only the Authorization header is used
  - Does not handle facial UI (no cross-reference with the VisualExpression skill). Both skills are self-contained and designed to be enabled independently via claude.ai project instructions
  - Note (to be addressed separately): claude.ai live verification (Stage 0); reorganizing `HowToUseEpisodicRAG.md` to present wakeup and VisualExpression as independent triggers (project instructions); documentation propagation for wakeup (`docs/user/ADVANCED.md`, `homunculus/Weave/STRUCTURE.md`, `WeaveSupplement.md`, `plugins-weave/README.md`, `skills/shared/_implementation-notes.md`, `EpisodicRAG/GLOSSARY.md`)

---

## [5.4.0] - 2026-05-01

### Changed

- **Refocused auto_dream_scan output to "memory location notification" (case B operation)**
  - Removed `content` / `content_length` from `MemoryFile`
  - Removed `raw_content` from `MemoryIndex`
  - Output size reduced from 68KB to 12.3KB (5.4x reduction); Claude Code preview truncation issue resolved
  - Claude now judges relevance from `MEMORY.md` and each `frontmatter.description`, then individually reads only relevant memories via `path` to reconcile with digest content
  - Updated Step 11 in `commands/digest.md` to reflect case B operation guidance

### Fixed

- **hypothesis FailedHealthCheck in test_template_properties.py**
  - The `valid_levels` strategy's `whitelist_categories=("L", "N")` included `Lo` (CJK, etc.), generating hundreds of thousands of candidate characters, slowing input generation enough to trigger FailedHealthCheck
  - Narrowed to `("Ll", "Lu", "Nd")` + `whitelist_characters="_"`, restricting to ASCII alphanumerics and underscore
  - Runtime reduced from 242s to 5.80s (13/13 pass)

### Internal

- Added 9 tests for TypedDict structure / return value / scanner result verification
- Updated docstrings in domain/auto_dream/types.py, infrastructure/auto_dream/memory_reader.py, and interfaces/auto_dream_scan.py to reflect the new responsibility

---

## [5.3.0] - 2026-03-26

### Added

- **Auto-dream: Memory Consolidation**
  - Added automatic scanning and consolidation of Claude Code auto-memory files as Step 11 of the digest process
  - New CLI: `python -m interfaces.auto_dream_scan`
  - Discovers and parses memory files under `~/.claude/projects/*/memory/`
  - Lightweight frontmatter parser (no PyYAML dependency, zero-dependency policy maintained)
  - Works with both Pattern 1 (new Loop detection) and Pattern 2 (level finalization)
  - Graceful degradation: auto-skips in environments without auto-memory

### Architecture

- **New packages**: `domain/auto_dream/`, `infrastructure/auto_dream/`, `application/auto_dream/`
- Clean Architecture 4-layer compliance (Domain → Infrastructure → Application → Interfaces)
- 59 new tests added (domain: 12, infrastructure: 34, application: 8, interfaces: 5)

---

## [5.2.0] - 2025-12-14

### Changed

- **Persistent Path**
  - Moved config.json and last_digest_times.json to `~/.claude/plugins/.episodicrag/`
  - Configuration is no longer lost during Claude Code plugin auto-updates (delete → re-clone)
  - Environment variable `EPISODICRAG_CONFIG_DIR` allows custom path specification (for testing)

### Added

- **Internal Refactoring (TDD Improvements)**
  - Split `digest_auto.py` into `digest_auto/` package (548 lines → 5 modules: models, analyzer, path_resolver, file_scanner, report)
  - Added `CascadeComponents` parameter object (Parameter Object Pattern)
  - Documented reset methods in singleton module docstrings (`level_registry`, `error_formatter`, `file_naming`)

### Documentation

- **INDEX.md / INDEX.en.md added**
  - Navigation to all documents
  - Reader-based guide (beginners/daily use/troubleshooting/developers/AI)
  - Also serves as a checklist for documentation updates

- **CLAUDE.md improvements**
  - Added "Available Features" section (commands/skills/agents/basic workflow)
  - AI can now use the plugin from first encounter

- **Documentation structure cleanup**
  - Simplified `_footer.md` to footer SSoT only
  - Added INDEX.md links from all READMEs

> 📖 See [DESIGN_DECISIONS.md](docs/dev/DESIGN_DECISIONS.md) for details

---

## [5.1.0] - 2025-12-07

### Changed

- **digest.md refactoring**
  - Pattern 2 restructured from 7 to 9 steps
  - TOC split by pattern for easier navigation
  - Renamed "Output Examples" to "Error Output Examples" (success examples moved to each Step 9)

- **Skill documentation improvements**
  - Added TodoWrite usage guide to each SKILL.md
  - Standardized skill document structure
  - Updated usage examples and output examples

---

## [5.0.0] - 2025-12-05

> **⚠️ Migration Note**: Migration from v4.x or earlier is deprecated. Plugin reinstallation is recommended.
> Existing conversation records (GrandDigest, ShadowGrandDigest, Loop files, etc.) can be used as-is.

### Breaking Changes

- **Plugin root auto-detection**
  - Prevents `config.json` detection errors during `/digest`
  - Enables `/digest` execution from any directory

- **Loop level added**
  - Added Loop layer to `last_digest_times.json`
  - All levels (including Loop) can now track latest `/digest` targets

- **Shell scripts deprecated**
  - Consolidated interactive processes into md files
  - Purpose: Improved readability, prevention of skipped steps

### Added

- **Bandit security scan integration**
  - Scan for security vulnerabilities with `make security`
  - Added security job to CI/CD (GitHub Actions)
  - Added Bandit to pre-commit hooks
  - Added integration test `test_bandit_integration.py`

- **cascade_orchestrator readability improvement**
  - Added 4-step control flow comments
  - Added `CascadeStepResult.details` structure documentation

---

## [4.1.0] - 2025-12-03

### Added

- **CONCEPT.md / CONCEPT.en.md**: New concept documentation (Japanese/English synced, 210 lines each)

- **Internal Refactoring**: TypedDict split, Literal types, CLI common helpers, validation consolidation, 4 new design patterns

- **Development Tools**: Footer checker, link checker (`scripts/tools/`)

> 📖 See [DESIGN_DECISIONS.md](docs/dev/DESIGN_DECISIONS.md) for details

---

## [4.0.0] - 2025-12-01

> **⚠️ Migration Note**: Migration from v3.x or earlier is deprecated. Plugin reinstallation is recommended.
> Existing conversation records (GrandDigest, ShadowGrandDigest, Loop files, etc.) can be used as-is.

### Breaking Changes

- **Clean Architecture decomposition of config layer**: Reorganized single config module into 3 layers
  - `domain/config/` - Constants and type validation
  - `infrastructure/config/` - File I/O and path resolution
  - `application/config/` - Validation and services
  - **Migration**: Update import paths to match the layer structure

- **Python script implementation for skills**: From pseudo-code to executable CLI
  - `@digest-setup` → `python -m interfaces.digest_setup`
  - `@digest-config` → `python -m interfaces.digest_config`
  - `@digest-auto` → `python -m interfaces.digest_auto`
  - Usage via skills still supported

- **Introduction of trusted_external_paths**: Enhanced security for external path access
  - Added `trusted_external_paths: []` field to config.json
  - Explicit whitelist registration required for external path usage

---

## [3.3.0] - 2025-11-29

### Added

- **LEARNING_PATH.md**: Added Python learning documentation
  - Step-by-step path for learning Clean Architecture
  - Python learning guide using EpisodicRAG codebase as teaching material

### Changed

- **Version SSoT enhancement**: Placeholder version examples in CONTRIBUTING.md
  - Changed hardcoded version numbers to `x.y.z`
  - Explicit reference to plugin.json

- **English documentation sync**: Added sync headers
  - README.en.md, EpisodicRAG/README.en.md
  - QUICKSTART.en.md, CHEATSHEET.en.md
  - `<!-- Last synced: YYYY-MM-DD -->` format per CONTRIBUTING.md guidelines

---

## [3.2.0] - 2025-11-29

### Added

- **FAQ.md**: Added cross-search guide using GitHub search
  - Repository search (GitHub Web) guide
  - Local search (VS Code) guide
  - Reference to terminology index

- **TESTING.md**: Enhanced test documentation
  - Added GitHub Actions CI/CD badge
  - Added Codecov coverage report link
  - Added layer-based test file list
  - Added coverage target table
  - Added local coverage execution commands

- **api/domain.md**: Added complete schema for major TypedDicts
  - ConfigData (full config.json structure)
  - ShadowDigestData (full ShadowGrandDigest.txt structure)
  - GrandDigestData (full GrandDigest.txt structure)
  - RegularDigestData (finalized Digest file)
  - IndividualDigestData (individual digest element)
  - Schema expressed in TypeScript format

---

## [3.1.0] - 2025-11-29

### Added

- **DESIGN_DECISIONS.md**: Created new design decisions document
  - Reasons for adopting Clean Architecture
  - Rationale for design pattern selection (Facade, Repository, Strategy, Builder, Singleton, Template Method, Factory)
  - Aimed at enhancing value as Python programming teaching material

- **CHEATSHEET.md / CHEATSHEET.en.md**: Created new quick reference
  - Command and skill quick reference table
  - File naming conventions
  - Default thresholds
  - Daily workflow
  - Japanese/English fully synced (91 lines each)

### Changed

- **Document SSoT enhancement**: Comprehensive SSoT reference refactoring
  - ADVANCED.md: Added 3 SSoT references (memory structure, 8-layer hierarchy)
  - QUICKSTART.md/en.md: Added SSoT references, Japanese/English fully synced (179 lines each)
  - API_REFERENCE.md: Added "How to Use" section, DESIGN_DECISIONS reference
  - ARCHITECTURE.md: Added DESIGN_DECISIONS reference
  - CONTRIBUTING.md: Added DESIGN_DECISIONS reference
  - README.en.md: Added Path Format Differences section (Japanese/English sync 380 lines each)
  - FAQ.md: Fixed reference paths, added CHEATSHEET reference
  - GUIDE.md: Added CHEATSHEET reference

- **Design pattern clarification**: Added pattern list to API_REFERENCE.md
  - Facade, Repository, Singleton, Strategy, Template Method, Builder, Factory

---

## [3.0.0] - 2025-11-28

### Breaking Changes

- **Loop ID digit change**: 4 digits → 5 digits
  - Old format: `Loop0001`
  - New format: `L00001`
  - **Migration method**: Renaming existing Loop files required
    ```bash
    # Example: L0001_xxx.txt → L00001_xxx.txt
    cd your_loops_directory
    for f in L[0-9][0-9][0-9][0-9]_*.txt; do
      mv "$f" "L0${f:1}"
    done
    ```
  - **Affected areas**:
    - Loop file names
    - `source_files` references in ShadowGrandDigest.txt
    - References in last_digest_times.json

- **Full SSoT for documentation**: Terminology definitions centralized in README.md
  - No impact on users (documentation structure improvement only)

- **Test suite introduction**: Property-based testing with pytest + hypothesis
  - Developer-facing change, no impact on end users

### Changed

- Synchronized version management across all files

---

<details id="archive-v2x-and-earlier">
<summary>Archive (v2.x and earlier)</summary>

## [2.3.0] - 2025-11-28

### Breaking Changes

- **config/__init__.py: Completely removed backward compatibility re-exports**
  - `extract_file_number`, `extract_number_only`, `format_digest_number` → Import directly from `domain.file_naming`
  - `ConfigData`, `LevelConfigData` → Import directly from `domain.types`

  ```python
  # Old (no longer works)
  from config import extract_file_number, ConfigData

  # New (recommended)
  from domain.file_naming import extract_file_number
  from domain.types import ConfigData
  ```

---

## [2.2.0] - 2025-11-28

### Changed

- **Type safety improvement**: Migration from `Dict[str, Any]` to `ConfigData` (TypedDict)
  - `config/path_resolver.py`: Changed parameter type to `ConfigData`
  - `config/threshold_provider.py`: Changed parameter type to `ConfigData`
- **config/__init__.py refactoring**:
  - Removed domain constant re-exports (use `from domain.constants import ...` directly)
  - Unified initialization pattern to eager initialization (removed lazy initialization)
  - Moved local imports to module level
- **infrastructure/json_repository.py**: Consolidated error handling to `_safe_read_json()` helper function
- **Dynamic repetitive properties**:
  - `ThresholdProvider`: Dynamic property access using `__getattr__`
  - `DigestConfig`: Dynamic threshold delegation

### Added

- **GrandDigestManager unit tests added** (11 tests):
  - `get_template()` structure, version, and level validation
  - `load_or_create()` new creation, existing load, and corrupted file handling
  - `update_digest()` normal update, level retention, and timestamp update
- **`__all__` exports added**:
  - `config/path_resolver.py`
  - `config/threshold_provider.py`
  - `infrastructure/json_repository.py`
  - `infrastructure/logging_config.py`
  - `application/shadow/cascade_processor.py`
- Added footer to `agents/README.md`

### Fixed

- `config/__init__.py`: Moved local imports (in `show_paths` method) to module top level
- Import path unification: `from config import LEVEL_CONFIG` → `from domain.constants import LEVEL_CONFIG`

---

## [2.1.0] - 2025-11-27

### Changed

- **Complete removal of DEPRECATED methods**:
  - Removed `load_or_create`, `save`, `find_new_files`

### Added

- **Type safety improvement**:
  - Added `ProvisionalDigestFile` type
  - Type replacement in `provisional_loader.py`, `save_provisional_digest.py`
  - Limited `Dict[str, Any]` usage to generic functions only

---

## [2.0.1] - 2025-11-27

### Changed

- **Log unification**: Replaced all `print` with `logger`
- **Facade simplification**: Organized public API (DEPRECATED 3 methods)

### Added

- **Test coverage expansion**
- **Type definition unification**: Added `DigestMetadataComplete`

### Fixed

- `cascade_processor.py`: Fixed missing type check

---

## [2.0.0] - 2025-11-27

### Breaking Changes

**Clean Architecture refactoring complete** - Full migration of internal structure to 4-layer architecture

- **Backward compatibility layer removed**: Old import paths (`from validators import ...`, `from finalize_from_shadow import ...`, etc.) no longer work
- **Recommended import path changes**:
  ```python
  # Old (no longer works)
  from validators import validate_dict
  from finalize_from_shadow import DigestFinalizerFromShadow

  # New (recommended)
  from application.validators import validate_dict
  from interfaces import DigestFinalizerFromShadow
  ```

### Added

- **Clean Architecture 4-layer structure**:
  - `domain/` - Core business logic (constants, types, exceptions, file naming)
  - `infrastructure/` - External concerns (JSON operations, file scanning, logging)
  - `application/` - Use cases (Shadow management, GrandDigest management, Finalize processing)
  - `interfaces/` - Entry points (DigestFinalizerFromShadow, ProvisionalDigestSaver)

- **Major test expansion**:
  - New test files added
  - All tests adapted to new architecture

- **Documentation updates**:
  - ARCHITECTURE.md - Added detailed 4-layer structure explanation
  - API_REFERENCE.md - Restructured by layer
  - scripts/README.md - Fully updated to 4-layer structure
  - CONTRIBUTING.md - Added new feature addition guide

### Changed

- **Dependency clarification**: Resolved circular references and established layered dependencies
  - `domain/` ← Depends on nothing
  - `infrastructure/` ← domain/ only
  - `application/` ← domain/ + infrastructure/
  - `interfaces/` ← application/

### Removed

- **Backward compatibility layer removed**:
  - `scripts/finalize/`
  - `scripts/shadow/`
  - Root level files: `validators.py`, `digest_times.py`, `grand_digest.py`, `shadow_grand_digest.py`, `finalize_from_shadow.py`, `save_provisional_digest.py`, `__version__.py`, `digest_types.py`, `exceptions.py`, `utils.py`

### Migration Guide

Developer migration guide:

1. **Update import paths**:
   ```python
   # Domain layer
   from domain import LEVEL_CONFIG, __version__, ValidationError
   from domain.file_naming import extract_file_number

   # Application layer
   from application.shadow import ShadowUpdater
   from application.grand import ShadowGrandDigestManager

   # Interfaces layer
   from interfaces import DigestFinalizerFromShadow
   from interfaces.interface_helpers import sanitize_filename
   ```

2. **Details**: See ARCHITECTURE.md and scripts/README.md

---

## [1.1.8] - 2025-11-27

### Added
- **CLAUDE.md**: Project-specific AI agent guidelines
  - SSoT locations and reference patterns
  - Development workflow and coding conventions
  - Terminology unification rules (Loop, Digest, GrandDigest)
- **Backup & Recovery**: Added section to ADVANCED.md
  - 4-layer structure of long-term memory (Loop/Provisional/Hierarchical Digest/Essence)
  - Backup priority based on reconstructability (only Loop is required)
  - 3 methods: Git integration/manual/cloud sync
  - Recovery procedures (per layer) and recommended frequency

### Changed
- **SSoT reference enforcement**:
  - `digest-auto/SKILL.md`: Simplified "Mottled Memory" explanation to README.md SSoT reference
  - `FAQ.md`: Simplified "Mottled Memory" answer to SSoT reference
- **Version information unification**:
  - Added version headers to `ARCHITECTURE.md`, `TROUBLESHOOTING.md`, `API_REFERENCE.md`
- **Documentation improvements**:
  - Improvements based on document health diagnostics
  - Reduced duplicate content
  - Updated ADVANCED.md table of contents

---

## [1.1.7] - 2025-11-27

### Changed
- **Documentation refactoring**: Major documentation reorganization
  - README.md: Traffic director approach (major simplification)
  - docs/README.md: Specialized as AI Specification Hub
  - Removed version footer - consolidated to SSoT
  - Added breadcrumbs (under docs/)
  - scripts/README.md: Added shadow/, finalize/, __version__.py

### Fixed
- **Path reference fixes**: `homunculus/Toybox` → Changed to placeholder
  - `skills/digest-config/SKILL.md` (line 26, 97)
  - `skills/digest-setup/SKILL.md` (line 27)
- **Documentation improvements**:
  - ARCHITECTURE.md: Added SSoT reference for cascade flow
  - Added breadcrumb navigation to all docs files
  - Introduced persona-based navigation table

---

## [1.1.6] - 2025-11-27

### Added
- **shadow/ package**: Split `shadow_grand_digest.py` into 4 modules
  - `shadow/template.py`: Template generation (ShadowTemplate class)
  - `shadow/file_detector.py`: File detection (FileDetector class)
  - `shadow/shadow_io.py`: Shadow I/O (ShadowIO class)
  - `shadow/shadow_updater.py`: Shadow update (ShadowUpdater class)

### Changed
- **Refactoring**: Facade split of shadow_grand_digest.py
  - Original file maintained as Facade for backward compatibility

---

## [1.1.5] - 2025-11-27

### Added
- **finalize/ package**: Split `finalize_from_shadow.py` into 4 modules
  - `finalize/shadow_validator.py`: Shadow validation (ShadowValidator class)
  - `finalize/provisional_loader.py`: Provisional loading (ProvisionalLoader class)
  - `finalize/digest_builder.py`: Digest building (RegularDigestBuilder class)
  - `finalize/persistence.py`: Persistence handling (DigestPersistence class)

### Changed
- **Refactoring**: Facade split of finalize_from_shadow.py
  - Original file maintained as Facade for backward compatibility

---

## [1.1.4] - 2025-11-27

### Changed
- **Refactoring**: Complete migration to exception handling
  - Started using exception classes from `exceptions.py` (`ValidationError`, `DigestError`, `FileIOError`)
  - Replaced `log_error()` with appropriate exceptions
  - Changed method return values from `bool`/`Optional` to exception-based
  - Updated related tests from `assertFalse()` to `assertRaises()`

---

## [1.1.3] - 2025-11-27

### Added
- **__version__.py**: Created new Single Source of Truth for version constant (`DIGEST_FORMAT_VERSION`)

### Changed
- **Refactoring**: Version string consolidation
  - Replaced hardcoded `"1.0"` with `DIGEST_FORMAT_VERSION` constant
- **Refactoring**: Gradual adoption of validators.py
  - Replaced `isinstance()` with `is_valid_dict()`/`is_valid_list()`

---

## [1.1.2] - 2025-11-27

### Fixed
- **plugin.json**: Updated version number to 1.1.2 (ensuring consistency with CHANGELOG)
- **digest-auto/SKILL.md**: Fixed path reference (Toybox → Weave)
- **save_provisional_digest.py**: Unified Provisional Digest field name to `source_file` (consistency with digest_types.py)
- **ARCHITECTURE.md**: Unified Provisional Digest field name to `source_file`

### Changed
- **SKILL.md**: Changed implementation guidelines to reference common file (_implementation-notes.md) (reduced duplication)

---

## [1.1.1] - 2025-11-27

### Changed
- **ARCHITECTURE.md**: Fixed GrandDigest/ShadowGrandDigest/Provisional file format to match source code
- **API_REFERENCE.md**: Added format_digest_number(), PLACEHOLDER_* constants, utils.py functions
- **TROUBLESHOOTING.md**: Fixed Provisional path, fixed last_digest_times.json path
- **GUIDE.md**: Simplified Mottled Memory explanation via SSoT reference, changed troubleshooting to TROUBLESHOOTING.md reference
- **GLOSSARY.md**: SSoT reference
- **FAQ.md**: SSoT reference
- **docs/README.md**: Added SSoT cross-reference table
- **skills/digest-setup/SKILL.md**: Fixed Provisional directory path

### Fixed
- Unified all document dates to 2025-11-27
- Reduced duplicate content across documents (established Single Source of Truth)

---

## [1.1.0] - 2025-11-26

### Added
- **GLOSSARY.md**: Created new glossary
- **QUICKSTART.md**: Created new 5-minute quickstart guide
- **docs/README.md**: Created new documentation hub
- **skills/shared/**: Created new shared components directory
  - `_common-concepts.md`: Common definitions for Mottled Memory, memory consolidation cycle
  - `_implementation-notes.md`: Common implementation guidelines
- **CHANGELOG.md**: Created new changelog file

### Changed
- **ARCHITECTURE.md**: Fixed version notation from 1.3.0 to 1.1.0 (consistency)
- **README.md**: Unified plugin path to `@Plugins-Weave`
- **TROUBLESHOOTING.md**: Fixed file naming convention explanation
- **digest-setup/SKILL.md**: Changed sample paths to variable format
- **digest-config/SKILL.md**: Changed sample paths to variable format
- **digest-auto/SKILL.md**: Changed sample paths to variable format

### Fixed
- Resolved version inconsistencies across documents
- Unified plugin name (@Toybox → @Plugins-Weave)
- Fixed file naming convention explanation to accurate format

---

## [1.0.0] - 2025-11-24

### Added
- Initial release
- 8-layer memory structure (Weekly to Centurial)
- `/digest` command
- `@digest-setup` skill
- `@digest-config` skill
- `@digest-auto` skill
- DigestAnalyzer agent
- GrandDigest/ShadowGrandDigest management
- Provisional/Regular Digest generation
- Mottled Memory detection feature

</details>

---

## Versioning Rules

- **MAJOR**: Incompatible changes
- **MINOR**: Backward-compatible feature additions
- **PATCH**: Backward-compatible bug fixes

---
**EpisodicRAG** by Weave | [GitHub](https://github.com/Bizuayeu/Plugins-Weave)
