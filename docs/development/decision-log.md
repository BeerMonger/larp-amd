# Development decision log

This historical log records completed inclusion decisions in cumulative test
branches, their acceptance result, whether they reached fork `main`, and their
upstream PR state.

## 2026-12-08 — `dev/cumulative-wave64-facial-perf`

| Target item | Origin | Decision | Acceptance test | Fork `main` | Upstream PR |
|---|---|---|---|---|---|
| [larp-amd #842](https://github.com/iceboerg00/larp-amd/pull/842) | [LarpCity/larp #183](https://github.com/larpcity/larp/pull/183) | Included | Accepted in the pre-fork broad #183 baseline. | No | Open [#842](https://github.com/iceboerg00/larp-amd/pull/842) |
| [larp-amd #733](https://github.com/iceboerg00/larp-amd/pull/733) | [larp-amd #733](https://github.com/iceboerg00/larp-amd/pull/733) | Included | Accepted in the pre-fork broad #183 baseline. | No | Open [#733](https://github.com/iceboerg00/larp-amd/pull/733) |
| [LarpCity #183 integration](https://github.com/larpcity/larp/pull/183) | [LarpCity/larp #183](https://github.com/larpcity/larp/pull/183) | Included | Accepted in the pre-fork baseline; current fork build is testing. | No | Not submitted separately |
| [larp-amd #106](https://github.com/iceboerg00/larp-amd/pull/106) | [larp-amd #106](https://github.com/iceboerg00/larp-amd/pull/106) | Included with integration fix | Testing | No | Open [#106](https://github.com/iceboerg00/larp-amd/pull/106) |
| [#106 shadow eviction guard](https://github.com/iceboerg00/larp-amd/pull/106) | [larp-amd #106 adaptation](https://github.com/iceboerg00/larp-amd/pull/106) | Retained | Testing | No | Not submitted separately |
| [larp-amd #97](https://github.com/iceboerg00/larp-amd/pull/97) | [larp-amd #97](https://github.com/iceboerg00/larp-amd/pull/97) | Newer base equivalent retained | Accepted in the pre-fork baseline. | No | Open [#97](https://github.com/iceboerg00/larp-amd/pull/97) |

## Entry template

| Target item | Origin | Decision | Acceptance test | Fork `main` | Upstream PR |
|---|---|---|---|---|---|
| `project #NNN` | Native PR, or source PR for a port | Included / retained | Passed / testing / failed | Yes / no | Link or not submitted |
