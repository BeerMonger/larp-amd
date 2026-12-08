# Development decision log

This append-only log records completed inclusion decisions in cumulative test
branches. Each entry identifies the target item, its project/PR of origin, the
reason, and validation that was performed.

## 2026-12-08 — `dev/cumulative-wave64-facial-perf`

| Target item | Origin | Decision | Rationale | Validation |
|---|---|---|---|---|
| [larp-amd #842](https://github.com/iceboerg00/larp-amd/pull/842) | [LarpCity/larp #183](https://github.com/larpcity/larp/pull/183), ported to larp-amd | Included | Partial active masks on native Wave64 hosts need a zero contribution for absent partner runs. | Windows cross-build passed; the isolated Proton/RADV profile launched pipeline workers. |
| [larp-amd #733](https://github.com/iceboerg00/larp-amd/pull/733) | Native larp-amd PR | Included | Preserves the animation workspace on Wine/RADV and is the focused facial-animation fix. | Release build compiled replacement `0aa7934094794dbf`; the isolated Proton/RADV profile launched. |
| LarpCity #183 integration | [LarpCity/larp #183](https://github.com/larpcity/larp/pull/183), adapted around the larp-amd #842/#733 ports | Included | Carries the remaining accepted runtime coupling: replacement interfaces and selection, Wave64-compatible facial replacement selection, cached-compute deferral, shared shader containers, and frame-interval selection. | Windows-target check and release build passed. |
| [larp-amd #106](https://github.com/iceboerg00/larp-amd/pull/106) | Native larp-amd PR | Included with integration fix | Targets long-session allocation pressure and descriptor-sweep spikes. The stale non-diagnostics `raw` suppression was removed on this base. | Windows cross-check and release build passed; the isolated Faugus profile launched. |
| #106 shadow eviction | larp-amd #106 sub-change | 4.6.1 guard retained | 4.6.1 documents a save-load fault when card-backed shadows are evicted after two seconds under VRAM pressure. | The branch retains the established guard. |
| [larp-amd #97](https://github.com/iceboerg00/larp-amd/pull/97) | Native larp-amd PR | Newer base equivalent retained | 4.6.1 already normalizes placed SRV/UAV padding with default-on `LARP_ZERO_VIEW_PADDING`; #97's older `descriptor/placed.rs` conflicts and would duplicate it. | Source inspection confirmed the base implementation handles both placed SRV and UAV descriptors. |

## Entry template

| Target item | Origin | Decision | Rationale | Validation |
|---|---|---|---|---|
| `project #NNN` | Native PR, or `source project #NNN → target PR` for a port | Included / retained | Short evidence-based reason | Exact validation performed and result |
