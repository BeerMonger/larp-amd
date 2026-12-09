# Faugus testing environment

This document is the reproducible local contract for the fork's **testing**
environment. It is intentionally separate from the stable profile. Do not
change the stable profile while testing an increment.

## Faugus entry

| Field | Value |
|---|---|
| Game ID | `gta-vi-larp-amd-fork-testing` |
| Executable | `/home/generic/Games/Grand Theft Auto VI/larp-amd-fork-testing/bin/larp.exe` |
| Proton prefix | `/home/generic/Games/Grand Theft Auto VI/larp-amd-fork-testing/pfx` |
| Runner | `GE-Proton11-17-x86_64` |
| Runtime | `umu-steamrt4` |
| Game command | `run "Z:\\home\\generic\\Games\\Grand Theft Auto VI\\game\\game_scarlett_master.exe" --execute --console series-s -- -skipToIIS` |

The Faugus configuration is stored at
`~/.local/share/faugus-launcher/games.json`. The title must identify the
complete cumulative test stack; consult the decision log for the authoritative
PR list.

### Temporary A/B control

At the user's explicit request, a third, isolated profile exists only for the
pre-#4258 comparison:

| Field | Value |
|---|---|
| Game ID | `gta-vi-larp-amd-fork-pre4258-control` |
| Runtime directory / prefix | `/home/generic/Games/Grand Theft Auto VI/larp-amd-fork-pre4258-control` |
| Executable | `v4.6.2-testing.2` source plus only the identical CSV recorder (`535a618f86df…`); the raw preserved executable is `eb9561bca052…`. |
| Purpose | Same profile state, save, settings, cache, runner, and telemetry contract as `testing`, without LarpCity #4258. |

It is a control only: do not deploy new testing artifacts there. Its FSR and
frame-time paths point inside the cloned directory, so it cannot overwrite the
normal testing telemetry. Remove or reconcile this clone when the A/B is
complete.

## Required environment

```text
LARP_BORDERLESS=on
LARP_PERF_OVERLAY=1
LARP_FSR_FG_PROXY=1
LARP_STACKS_AT_KILL=1
LARP_FSR_PATH='Z:\home\generic\Games\Grand Theft Auto VI\larp-amd-fork-testing\bin\fsr'
RUST_FRAME_TIMES='Z:\home\generic\Games\Grand Theft Auto VI\larp-amd-fork-testing\control-artifacts\frame-times-latest.csv'
```

`LARP_FSR_PATH` is mandatory: a missing or incorrect Windows-visible path
causes malformed-DXIL translation failures and dropped draws. Do **not** add
`PROTON_FSR4_UPGRADE`; OptiScaler owns the optional FSR 4 replacement.

`LARP_FSR_FG_PROXY=1` is retained as the known workaround for the FSR frame
generation full-screen flicker. It does not force frame generation on.

`LARP_STACKS_AT_KILL=1` is diagnostic-only. On the first fatal write-to-null
exception—normally the title's 30-second watchdog kill—the loader dumps the
other threads' stacks once. This identifies what the frame loop was waiting
on. It does not prevent the title from exiting, fix a hang, or alter VRAM or
frame-time behavior; retain it only in the testing environment.

`RUST_FRAME_TIMES` records one row for every presented title frame as
`seconds,ms`. It overwrites `frame-times-latest.csv` at launch, so archive that
file after each measured run before starting the next one. This observes title
frames rather than generated frames; use frame generation off for comparable
stutter data.

## Internal configuration

The profile-local files are:

```text
options.ini
data/7952987A/settings.ini
pfx/drive_c/users/steamuser/AppData/Local/larp/data/7952987A/settings.ini
```

The mirrored `settings.ini` files currently specify the local comparison
configuration: `3840x2160`, `frame_rate = 60`, `upscaler = fsr`,
`upscaler_mode = quality`, `frame_generation = off`, and
`frame_generator = fsr`. `options.ini` keeps `wave_lanes = 64`,
`pipeline_wait = full`, `gpu_debug = on`, and the default streamed-memory
budget. The F9 runner overlay is required for local acceptance telemetry.

Frame generation stays off for PortWatch-comparable measurements. It may be
enabled separately for visual/stability tests, while retaining the proxy
environment variable above.

## Data and artifact rules

- Preserve the prefix and its save data; do not make a fresh prefix for a
  normal testing increment.
- Deploy rebuilt `larp.exe` only to this tree. The stable artifact tree is
  `/home/generic/Games/Grand Theft Auto VI/larp-amd-fork-stable` and is
  read-only during testing.
- Do not clear the shader cache for ordinary A/B attempts. A source change
  that intentionally invalidates shader keys is documented with that test.
- Use the runner-native input file only. It avoids desktop focus and keyboard
  injection; its operational procedure is in the test playbook.

## Runner-native input

`LARP_INPUT_SCRIPT` is a runner virtual gamepad, not desktop automation. It
is **not** part of the normal testing Faugus entry: manual keyboard and
gamepad acceptance must remain unmodified. For an unattended route only, add
both `LARP_INPUT_SCRIPT_RELOAD=1` and the profile-local script path for that
one launch. The fork's `ready` action waits for the runner's pipeline-input
hold to lift before sending `A`; this is the reliable way to pass the
post-compilation Account Picker without depending on window focus or a guessed
delay.

The profile-local route is prepared before a test launch:

```bash
tools/arm-playable-boat-route.sh control
```

`LARP_INPUT_SCRIPT_RELOAD=1` allows that one virtual-pad file to be atomically
updated during the local route. The route makes a small right correction at
the playable boat handoff and then holds straight acceleration. Do not replace
this with keyboard injection, focus changes, or repeated game inputs. Use
`tools/watch-boat-handoff.sh` only for the documented boat trace; it records
the rendered handoff before changing the route.

## Benchmark procedure

There are two distinct checks:

1. **Launch smoke check.** Start the testing Faugus entry, let pipeline
   compilation finish, and confirm the Account Picker and first rendered scene
   with native input. Use the virtual-pad bootstrap only when deliberately
   running an unattended smoke check, and remove it before manual acceptance.
   This establishes that the newly deployed binary is still runnable; it is
   not acceptance performance evidence.
2. **Local playable-boat trace.** With the same save, FSR Quality, 3840×2160
   output, frame generation off, and the F9 overlay enabled, collect the
   bounded 60-second route. Retain the rendered captures and artifact hash.
   Record average FPS/frame time, rolling 1% and 0.1% lows, longest frame,
   VRAM/RAM, crashes, and visible stutters. Inspect rendered images directly;
   OCR is indexing only.

   After the route, summarize the raw frame-time capture (dropping loading
   time where appropriate):

   ```bash
   python3 tools/frametimes_summary.py \
     '/home/generic/Games/Grand Theft Auto VI/larp-amd-fork-testing/control-artifacts/frame-times-latest.csv' \
     --skip 60
   ```

The boat trace is a local reproducible A/B probe, **not** a PortWatch
benchmark. For a PortWatch-comparable result, follow the full settings and
evidence rules in the test playbook: normal in-world play, no frame generation
or driver upscaling, a warm cache, and at least one minute of telemetry.

## Launch and evidence

Launch through Faugus, or equivalently:

```bash
python3 -m faugus.runner --game gta-vi-larp-amd-fork-testing --logs
```

The test playbook defines readiness, rendered-window inspection, and the
bounded boat trace. The decision log records the PR stack and its acceptance
state; this document records only the environment contract.
