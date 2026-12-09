# Development workflow

This repository uses an upstream-first, cumulative integration workflow.

## Autonomous continuity

Once an agentic investigation is underway, continue toward its stated goal
without pausing for routine status reports, documentation updates, commits, or
individual test results. Treat those as non-blocking work and continue to the
next evidence-based step. Pause only when the user explicitly asks to pause,
when new authority or a material decision is required, or when progress is
genuinely blocked.

## Priority 0: stutter elimination

Work methodically toward removing stutter. Start from an existing upstream
fix, release, benchmark protocol, or documented workaround; reproduce its
scene sequence and measurements before changing it. Treat that solution as a
modifiable starting point, not an immutable constraint: improve it when
testing exposes a concrete gap. Design a new fix only when existing solutions
are unavailable, unsuitable, or demonstrably ineffective.

## Evidence before invention

Prefer the smallest proven solution. Before designing a bespoke fix, search
this repository, its upstreams, and closely related projects for an existing
implementation, PR, release note, or documented workaround. Establish whether
that candidate applies and test it first. Only make a tailored change once the
existing route is unavailable, unsuitable, or demonstrably ineffective; record
that reason with the resulting increment.

Before introducing any code, documentation, or test-profile change:

1. Fetch `origin/main`.
2. Rebase the active `testing` branch onto `origin/main`; keep `main` aligned
   with upstream and reserve it for accepted promotions.
3. If the worktree is not clean, resolve or commit the existing work before
   rebasing; do not bury unrelated changes in the next increment.

Each integration increment must be atomic:

1. Port one upstream PR or make one focused integration change.
2. Build and test the resulting branch in proportion to its risk.
3. Record the source project/PR, decision, acceptance-test status, fork-main
   status, and upstream-PR status in `docs/development/decision-log.md`. For a
   port, name both the originating PR and its larp-amd target.
4. Push only after the rebase, using `git push --force-with-lease` when the
   rebase rewrote published history.

Keep known-good runtime mechanics in `docs/development/test-playbook.md`, not
in the decision log. The decision log records included PRs and equivalent
upstream work; the playbook records profile setup, launch settings, bootstrap
input, and measurement procedure.

`docs/development/faugus-testing-environment.md` is also required whenever a
testing-profile launch contract, runner, prefix, environment variable, or
internal settings change. Keep it limited to reproducible local environment
facts; record PR inclusion and acceptance only in the decision log.

`CHANGELOG.md` is also a required target document. Use an explicit SemVer
`-testing.N` prerelease tag for each local testing snapshot; when an accepted
increment is promoted to `main`, assign the corresponding normal Semantic
Version number and move its user-visible changes into that release. Do not
make a GitHub Release for local tests.

## Acceptance benchmark

The operational details live in
[`docs/development/test-playbook.md`](docs/development/test-playbook.md).

Use the published [PortWatch Lab](https://portwatch-vi.xyz/lab/) reporting
rule as the source of truth for comparable performance acceptance: render at
2560×1440 to a 3840×2160 output, use a Quality-class upscaler, disable frame
generation and driver upscaling, play normally in the world, and collect at
least one minute of PresentMon, CapFrameX, or OCAT frame-time telemetry. Record
average, low, high, VRAM, game RAM, time played, crashes, and an in-world
overlay screenshot. Discard cold-cache runs.

PortWatch publishes no automated route or input trace. Do not describe a local
driver as a PortWatch benchmark or invent one to fill that gap. Use the runner
input script for bootstrap and, only after it is documented here and in the
test playbook, for a fixed local A/B route. Record that scene sequence
separately. Kerosene is diagnostic-only and cannot substitute for normal play.

For unattended testing only, use the runner-native virtual-pad driver via
`LARP_INPUT_SCRIPT`, and remove it from the normal Faugus entry afterwards.
Its `ready press A 4000` bootstrap runs only after the runner has observed and
lifted its pipeline input hold. The playable-boat
trace uses the profile-local control file armed by
`tools/arm-playable-boat-route.sh` with `LARP_INPUT_SCRIPT_RELOAD=1` and
`tools/watch-boat-handoff.sh`. It changes that same virtual-pad state only
after the watcher has saved an actual rendered "you drive" handoff frame. Do
not substitute desktop keyboard injection, window-focus automation, fixed-time
guesses, or repeated gameplay inputs.

Monitor the rendered game window throughout unattended testing. A quiet
Kerosene log, stopped plugin tick line, or merely live process is not evidence
of a freeze. Capture and inspect successive rendered frames; classify a run
as stalled only after no visual progress across samples, or after an actual
exit/crash record.

## Decision log

`docs/development/decision-log.md` is a concise historical record of included
changes. Use this column order: Target item, Origin, Decision, Rationale,
Acceptance test, Fork `main`, Upstream PR.

- Link every Target item and Origin value to the relevant PR. For a port, keep
  the originating PR as the Origin of its larp-amd target; do not create a
  second row solely for that source PR.
- Keep Decision to `Included` or `Newer equivalent retained`.
- Put the brief technical justification in Rationale, not Decision.
- Acceptance test is `Testing` until the exact fork artifact passes acceptance;
  use `Accepted` only once it is in fork `main`.
- Fork `main` is `Yes` only after that promotion; otherwise `No`.
- Upstream PR is a direct link to the submitted PR or `Not submitted`.

Keep runtime test packages and saved-game prefixes separate from the source
branch. A known-good runtime profile is a baseline, not a target for
experimental changes.

## Faugus runtime profiles

Maintain exactly two standing fork runtime profiles, mirroring the repository
lanes:

- `testing` is the one profile for the artifact built from the fork's
  `testing` branch. Rebuild or replace this profile in place for each
  cumulative acceptance run; do not create per-PR or diagnostic profiles.
- `stable` is the one profile for an artifact promoted to the fork's `main`
  branch after acceptance. Do not modify it during testing.

Preserve the save data when rebuilding either profile. Record acceptance and
promotion in the decision log; the profile name is not a separate decision-log
row.

Create an additional runtime profile only when the user explicitly requests a
named control for an A/B comparison. Make it an isolated clone of the stated
artifact and prefix, document its exact source artifact and purpose in the
Faugus environment record, and do not use it as an experimental lane. Remove
or reconcile it after the comparison; all normal work remains in `testing`.
