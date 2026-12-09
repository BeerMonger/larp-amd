# Development decision log

This historical log records completed inclusion decisions in cumulative test
branches, their acceptance result, whether they reached fork `main`, and their
upstream PR state.

## 2026-12-08 — `testing`

| Target item | Origin | Decision | Rationale | Acceptance test | Fork `main` | Upstream PR |
|---|---|---|---|---|---|---|
| [larp-amd #842](https://github.com/iceboerg00/larp-amd/pull/842) | [LarpCity/larp #183](https://github.com/larpcity/larp/pull/183) | Included | Ports the Wave64 partial-active-mask fix and required cached-compute coupling. | Testing | No | Open [#842](https://github.com/iceboerg00/larp-amd/pull/842) |
| [larp-amd #832](https://github.com/iceboerg00/larp-amd/pull/832) | [larp-amd #832](https://github.com/iceboerg00/larp-amd/pull/832) | Included | Reduces graphics/copy-queue and streamed-geometry fence stalls; retains #842 test compatibility. | Testing | No | Open [#832](https://github.com/iceboerg00/larp-amd/pull/832) |
| [fork testing commit `a059e2c`](https://github.com/BeerMonger/larp-amd/commit/a059e2c) | [LarpCity/larp #4258](https://github.com/larpcity/larp/pull/4258) | Included | Parallelizes texture detiling and avoids submit-thread head-of-line backlog stalls during streaming bursts. | Testing | No | Not submitted |
| [fork telemetry port](https://github.com/BeerMonger/larp-amd/tree/testing/crates/larp-gpu/src/frametimes.rs) | [larp-amd #248](https://github.com/iceboerg00/larp-amd/pull/248) | Included | Retains only the per-present CSV recorder and summarizer; excludes #248's heap-dedup and priority changes to keep performance A/Bs attributable. | Testing | No | Not submitted |
| [larp-amd #733](https://github.com/iceboerg00/larp-amd/pull/733) | [larp-amd #733](https://github.com/iceboerg00/larp-amd/pull/733) | Included | Preserves facial-animation workspace values on Wine/RADV. | Testing | No | Open [#733](https://github.com/iceboerg00/larp-amd/pull/733) |
| [larp-amd #106](https://github.com/iceboerg00/larp-amd/pull/106) | [larp-amd #106](https://github.com/iceboerg00/larp-amd/pull/106) | Included | Integrates allocation and descriptor fixes while retaining 4.6.1's shadow-eviction guard. | Testing | No | Open [#106](https://github.com/iceboerg00/larp-amd/pull/106) |
| [larp-amd #97](https://github.com/iceboerg00/larp-amd/pull/97) | [larp-amd #97](https://github.com/iceboerg00/larp-amd/pull/97) | Newer equivalent retained | 4.6.1 already normalizes placed SRV/UAV padding. | Accepted | Yes | Open [#97](https://github.com/iceboerg00/larp-amd/pull/97) |
| [larp-amd #571](https://github.com/iceboerg00/larp-amd/pull/571) | [LarpCity/larp #1549](https://github.com/larpcity/larp/pull/1549) | Included | Bounds DirectStorage head-of-line bypasses; its local fixture now models buffered reads. | Testing | No | Open [#571](https://github.com/iceboerg00/larp-amd/pull/571) |
| [larp-amd #375](https://github.com/iceboerg00/larp-amd/pull/375) | [LarpCity/larp #1576](https://github.com/larpcity/larp/pull/1576) | Included | Removes the driven-frame slot-free queue rescan and double lock. | Testing | No | Open [#375](https://github.com/iceboerg00/larp-amd/pull/375) |
| [fork testing commit `b90dea0`](https://github.com/BeerMonger/larp-amd/commit/b90dea0b2be5bee3e06e2eac45e10ea395f6f276) | [LarpCity/larp #3951](https://github.com/larpcity/larp/pull/3951) | Included | Gives each DirectStorage worker a reusable archive handle on known non-seeking drives; keeps the serial fallback on seek/unknown/reopen failure. | Testing | No | Not submitted |

## Entry template

| Target item | Origin | Decision | Rationale | Acceptance test | Fork `main` | Upstream PR |
|---|---|---|---|---|---|---|
| `project #NNN` | Native PR, or source PR for a port | Included / Newer equivalent retained | Concise reason | Accepted / Testing | Yes / No | Link or not submitted |
