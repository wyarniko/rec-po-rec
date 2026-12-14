# Reč po reč Agent Guide

## Project Snapshot

- Product: Reč po reč, a free offline Serbian vocabulary trainer for Russian speakers.
- Stack: Flutter + Dart, Material 3. Android only, Android 8 (API 26) and newer.
- App package: `rec_po_rec`.
- The repository is expected to become public. Never put the owner's personal data (name, e-mail, device identifiers, local absolute paths) into files, commit messages or issues.

Product decisions live in `docs/adr/`; the domain glossary is `CONTEXT.md`. Use glossary terms in code, tests and specs.

## Repository Layout

```text
lib/
  app/                 App bootstrap
  core/                Theme and shared primitives
test/
  unit/                Logic tests
  widget/              Widget tests
integration_test/      End-to-end flows (Android emulator only)
  perf/                Frame-timing tests (physical phone only)
test_driver/           Host-side driver for `make perf`
tool/
  ci/                  Quality gate script
  lints/               Local analyzer plugin (recporec_lints)
docs/
  adr/                 Accepted decisions
  agents/              Instructions for agent skills
```

`build/` and `.dart_tool/` are generated. `docs/research/` is local-only and ignored by git.

## Standard Commands

Run from the repo root.

```bash
flutter pub get          # install dependencies
make format              # dart format lib test integration_test test_driver tool
make lint                # dart analyze --fatal-infos, twice (see below)
make metrics             # DCM rules and metric thresholds (needs the dcm CLI)
make test-unit           # flutter test test
make test-integration    # flutter test on an Android emulator
make build               # flutter build apk --debug
make check               # format + lint + test-unit + test-integration + build
make perf                # frame timing on a physical phone, profile mode
make deploy              # release APK onto the connected phone

# Run a single test file
flutter test test/path/to/test_file.dart
```

`tool/ci/check_quality.sh` runs the same steps as `make check`.

## How To Verify A Change

1. `make format` — no files should change after it.
2. `make lint` — must print `No issues found!` twice. Infos are fatal.
3. `make test-unit` — run the narrowest relevant test first, then the suite.
4. `make test-integration` — needs a running emulator (`DEVICE=emulator-5554` by default).
5. `make build`.
6. `make metrics` when you touched non-trivial logic.

A change is not done until `make check` passes. Report failures with their output; do not weaken a rule to get a green run.

## Linting

- `analysis_options.yaml` includes `very_good_analysis` with `strict-casts`, `strict-inference` and `strict-raw-types`.
- `make lint` runs the analyzer twice on purpose: analyzer plugins only report when files are named one by one, so the second run passes every file under `lib/` explicitly.
- Local plugin: `tool/lints` (`recporec_lints`). Current rule: `no_hardcoded_colors`.
  - It forbids `Color(...)`, `Color.fromARGB(...)` and `Color.fromRGBO(...)` outside `app_theme.dart` and tests.
  - Take colors from `Theme.of(context).colorScheme` or a token defined in `lib/core/theme/app_theme.dart`.
  - Exceptions must be rare and explicit: `// ignore: no_hardcoded_colors` with a reason.
- DCM (`dcm` section of `analysis_options.yaml`) limits complexity: cyclomatic 5, cognitive 8, nesting 3, parameters 4, 30 source lines per function. Split a function rather than raising a limit.
- Dart 3.13 style applies: `dart fix --apply` resolves most style infos (for example constructors are declared as `const new(...)`).

## Testing Guidance

- `test/unit/` — pure logic. `test/widget/` — widget behaviour.
- `integration_test/` — flows on an Android emulator. `make test-integration` refuses any other device.
- `integration_test/perf/` — frame-timing tests for the speed budget in ADR 0001. They run only through `make perf` on a physical phone: emulators neither use high refresh rates nor reflect real GPU timing.
- Test external behaviour, not implementation details.
- `adb` is not on `PATH` on the owner's machine; the Makefile falls back to `~/Library/Android/sdk/platform-tools/adb`.

## Coding Guidelines

- Keep files named after their first class (`prefer-match-file-name`).
- No hardcoded colors in widgets; extend the theme instead.
- Surfaces follow ADR 0005 (Liquid Glass): glass (`GlassSurface`, `GlassIconButton`) only for controls that float above content, never glass on glass; content sits on `Panel` or `CardSurface`. Blur only where content moves under the glass.
- Do not edit generated files by hand.
- Serbian text is never invented by an agent: it comes from the dictionary sources described in ADR 0001.

## Agent skills

### Issue tracker

Before publishing, fetching, or updating specs and tickets, read `docs/agents/issue-tracker.md`. This project uses local Markdown in `.scratch/`.

### Triage labels

Before assigning a triage status, read `docs/agents/triage-labels.md`. This project uses the five default status names.

### Domain docs

Before exploring domain concepts or writing requirements, read `docs/agents/domain.md`. The layout is single-context: root `CONTEXT.md` and `docs/adr/`.
