# Development decision log

This historical log records completed inclusion decisions in cumulative test
branches, their acceptance result, whether they reached fork `main`, and their
upstream PR state.

## 2026-12-08 — `testing`

| Target item | Origin | Decision | Acceptance test | Fork `main` | Upstream PR |
|---|---|---|---|---|---|
| [larp-amd #842](https://github.com/iceboerg00/larp-amd/pull/842) | [LarpCity/larp #183](https://github.com/larpcity/larp/pull/183) | Included | Testing | No | Open [#842](https://github.com/iceboerg00/larp-amd/pull/842) |
| [larp-amd #733](https://github.com/iceboerg00/larp-amd/pull/733) | [larp-amd #733](https://github.com/iceboerg00/larp-amd/pull/733) | Included | Testing | No | Open [#733](https://github.com/iceboerg00/larp-amd/pull/733) |
| [larp-amd #106](https://github.com/iceboerg00/larp-amd/pull/106) | [larp-amd #106](https://github.com/iceboerg00/larp-amd/pull/106) | Included with integration fix; 4.6.1 shadow-eviction guard retained | Testing | No | Open [#106](https://github.com/iceboerg00/larp-amd/pull/106) |
| [larp-amd #97](https://github.com/iceboerg00/larp-amd/pull/97) | [larp-amd #97](https://github.com/iceboerg00/larp-amd/pull/97) | Newer base equivalent retained | Accepted | Yes | Open [#97](https://github.com/iceboerg00/larp-amd/pull/97) |

## Entry template

| Target item | Origin | Decision | Acceptance test | Fork `main` | Upstream PR |
|---|---|---|---|---|---|
| `project #NNN` | Native PR, or source PR for a port | Included / retained | Passed / testing / failed | Yes / no | Link or not submitted |
