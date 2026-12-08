# Development decision log

This log records decisions in cumulative test branches. Each entry identifies
the upstream change, the integration decision, the reason, and the expected
validation. It is not a claim that a change is ready for upstream merge.

## 2026-12-08 — `dev/cumulative-wave64-facial-perf`

| Item | Decision | Rationale | Validation |
|---|---|---|---|
| #842 | Include | Partial active masks on native Wave64 hosts need a zero contribution for absent partner runs. | Built and launched under Proton/RADV; retain the established Wave64 scene coverage. |
| #733 | Include | Preserves the animation workspace on Wine/RADV and is the focused facial-animation fix. | Build compiles replacement `0aa7934094794dbf`; exercise dialogue/cutscenes. |
| #106 | Include with 4.6.1 integration | Targets long-session allocation pressure and descriptor-sweep spikes. Remove the stale non-diagnostics `raw` suppression on this base. | Compare sustained frame time and memory behavior against the baseline. |
| #106 shadow eviction | Retain 4.6.1 guard | 4.6.1 documents a save-load fault when card-backed shadows are evicted after two seconds under VRAM pressure. | Do not enable this behavior in the cumulative branch. Revisit only as a separately isolated experiment. |
| #97 | Retain newer base equivalent | 4.6.1 already normalizes placed SRV/UAV padding with default-on `LARP_ZERO_VIEW_PADDING`; #97's older `descriptor/placed.rs` conflicts and would duplicate it. | Confirm normal settings keep `LARP_ZERO_VIEW_PADDING` enabled. |
| #832 + #101 | Defer as one stutter-focused test increment | #832 targets copy/tiled-geometry stalls; #101 targets first-use/revisit PSO hitches. Their shared outcome is frame pacing. | Add after the current acceptance pass; compare warm-cache traversal and restart/revisit runs. |

## Entry template

| Item | Decision | Rationale | Validation |
|---|---|---|---|
| `#NNN` | Include / defer / reject | Short evidence-based reason | Exact test and result |
