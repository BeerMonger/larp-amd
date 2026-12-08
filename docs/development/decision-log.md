# Development decision log

This log records decisions in cumulative test branches. Each entry identifies
the target item, its project/PR of origin, the integration decision, the
reason, and the expected validation. It is not a claim that a change is ready
for upstream merge.

## 2026-12-08 — `dev/cumulative-wave64-facial-perf`

| Target item | Origin | Decision | Rationale | Validation |
|---|---|---|---|---|
| [larp-amd #842](https://github.com/iceboerg00/larp-amd/pull/842) | [LarpCity/larp #183](https://github.com/larpcity/larp/pull/183), ported to larp-amd | Include | Partial active masks on native Wave64 hosts need a zero contribution for absent partner runs. | Built and launched under Proton/RADV; retain the established Wave64 scene coverage. |
| [larp-amd #733](https://github.com/iceboerg00/larp-amd/pull/733) | Native larp-amd PR | Include | Preserves the animation workspace on Wine/RADV and is the focused facial-animation fix. | Build compiles replacement `0aa7934094794dbf`; exercise dialogue/cutscenes. |
| [larp-amd #106](https://github.com/iceboerg00/larp-amd/pull/106) | Native larp-amd PR | Include with 4.6.1 integration | Targets long-session allocation pressure and descriptor-sweep spikes. Remove the stale non-diagnostics `raw` suppression on this base. | Compare sustained frame time and memory behavior against the baseline. |
| #106 shadow eviction | larp-amd #106 sub-change | Retain 4.6.1 guard | 4.6.1 documents a save-load fault when card-backed shadows are evicted after two seconds under VRAM pressure. | Do not enable this behavior in the cumulative branch. Revisit only as a separately isolated experiment. |
| [larp-amd #97](https://github.com/iceboerg00/larp-amd/pull/97) | Native larp-amd PR | Retain newer base equivalent | 4.6.1 already normalizes placed SRV/UAV padding with default-on `LARP_ZERO_VIEW_PADDING`; #97's older `descriptor/placed.rs` conflicts and would duplicate it. | Confirm normal settings keep `LARP_ZERO_VIEW_PADDING` enabled. |
| [larp-amd #832](https://github.com/iceboerg00/larp-amd/pull/832) + [#101](https://github.com/iceboerg00/larp-amd/pull/101) | Native larp-amd PRs | Defer as one stutter-focused test increment | #832 targets copy/tiled-geometry stalls; #101 targets first-use/revisit PSO hitches. Their shared outcome is frame pacing. | Add after the current acceptance pass; compare warm-cache traversal and restart/revisit runs. |

## Entry template

| Target item | Origin | Decision | Rationale | Validation |
|---|---|---|---|---|
| `project #NNN` | Native PR, or `source project #NNN → target PR` for a port | Include / defer / reject | Short evidence-based reason | Exact test and result |
