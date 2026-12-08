# Development workflow

This repository uses an upstream-first, cumulative integration workflow.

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

Each increment must be atomic:

1. Port one upstream PR or make one focused integration change.
2. Build and test the resulting branch in proportion to its risk.
3. Record the source project/PR, decision, acceptance-test status, fork-main
   status, and upstream-PR status in `docs/development/decision-log.md`. For a
   port, name both the originating PR and its larp-amd target.
4. Push only after the rebase, using `git push --force-with-lease` when the
   rebase rewrote published history.

## Acceptance benchmark

Use larp-amd [issue #51](https://github.com/iceboerg00/larp-amd/issues/51) as
the public reference protocol: Series S preset with ray tracing on, warm cache,
the 180-second world-entry-to-boat scenario, median FPS, hitches at
≥100/250/500 ms, and worst frame. The issue does not publish its automated
input trace. Reproduce the same scene sequence and duration with the smallest
documented local driver needed to pass the start gate; do not add scene-skips
or free-driving input. Record that driver with each result. Discard cold-cache
runs. Kerosene is diagnostic-only; do not substitute an ad-hoc Kerosene route
for this protocol.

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

Maintain exactly two fork runtime profiles, mirroring the repository lanes:

- `testing` is the one profile for the artifact built from the fork's
  `testing` branch. Rebuild or replace this profile in place for each
  cumulative acceptance run; do not create per-PR or diagnostic profiles.
- `stable` is the one profile for an artifact promoted to the fork's `main`
  branch after acceptance. Do not modify it during testing.

Preserve the save data when rebuilding either profile. Record acceptance and
promotion in the decision log; the profile name is not a separate decision-log
row.
