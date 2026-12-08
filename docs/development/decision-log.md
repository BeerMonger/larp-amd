# Development decision log

This historical log records completed inclusion decisions in cumulative test
branches, their acceptance result, whether they reached fork `main`, and their
upstream PR state.

## 2026-12-08 — `testing`

| Target item | Origin | Decision | Rationale | Acceptance test | Fork `main` | Upstream PR |
|---|---|---|---|---|---|---|
| [larp-amd #842](https://github.com/iceboerg00/larp-amd/pull/842) | [LarpCity/larp #183](https://github.com/larpcity/larp/pull/183) | Included | Ports the Wave64 partial-active-mask fix and required cached-compute coupling. | Testing | No | Open [#842](https://github.com/iceboerg00/larp-amd/pull/842) |
| [larp-amd #733](https://github.com/iceboerg00/larp-amd/pull/733) | [larp-amd #733](https://github.com/iceboerg00/larp-amd/pull/733) | Included | Preserves facial-animation workspace values on Wine/RADV. | Testing | No | Open [#733](https://github.com/iceboerg00/larp-amd/pull/733) |
| [larp-amd #106](https://github.com/iceboerg00/larp-amd/pull/106) | [larp-amd #106](https://github.com/iceboerg00/larp-amd/pull/106) | Included | Integrates allocation and descriptor fixes while retaining 4.6.1's shadow-eviction guard. | Testing | No | Open [#106](https://github.com/iceboerg00/larp-amd/pull/106) |
| [larp-amd #97](https://github.com/iceboerg00/larp-amd/pull/97) | [larp-amd #97](https://github.com/iceboerg00/larp-amd/pull/97) | Newer equivalent retained | 4.6.1 already normalizes placed SRV/UAV padding. | Accepted | Yes | Open [#97](https://github.com/iceboerg00/larp-amd/pull/97) |

## Entry template

| Target item | Origin | Decision | Rationale | Acceptance test | Fork `main` | Upstream PR |
|---|---|---|---|---|---|---|
| `project #NNN` | Native PR, or source PR for a port | Included / Newer equivalent retained | Concise reason | Accepted / Testing | Yes / No | Link or not submitted |
