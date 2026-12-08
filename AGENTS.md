# Development workflow

This repository uses an upstream-first, cumulative integration workflow.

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

Keep runtime test packages and saved-game prefixes separate from the source
branch. A known-good runtime profile is a baseline, not a target for
experimental changes.
