# Cumulative Wave64, facial, and performance branch

Base: upstream `main` at `6b5c936` (the amd-4.6.1 merge). The separately
packaged runtime test remains based on the known-good amd-4.6.1 release. This
branch is an integration/testing branch, not a replacement for the upstream
PRs it carries.

## Imported PRs

- larp-amd #842: partial active-mask `WaveActiveSum` lowering on a native
  64-lane host wave.
- larp-amd #733: Wine/RADV facial-animation workspace replacement.
- larp-amd #106: long-session allocator, descriptor-sweep, and pressure
  management work.

## Integration notes

- #106 needs one integration fix: `raw` is diagnostics-only in this code, so
  its non-diagnostics `let _ = raw` suppression is removed.
- The 4.6.1 base already has a newer, default-on implementation of #97's
  placed-view deduplication (`LARP_ZERO_VIEW_PADDING`), so this branch retains
  it instead of applying #97's older conflicting `descriptor/placed.rs` patch.
- 4.6.1's existing shadow-eviction safety guard is retained. It avoids a
  documented save-load fault associated with two-second eviction under VRAM
  pressure.
