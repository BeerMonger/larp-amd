# Known-good test mechanics

This is the reproducible runtime procedure for the fork. It records how to
build, launch, enter the world, and collect comparable evidence. It is not a
change log; included PRs and their acceptance state belong in the
[decision log](decision-log.md).

## Runtime lanes

Keep exactly two Faugus entries:

| Lane | Runtime directory | Purpose |
|---|---|---|
| `testing` | `/home/generic/Games/Grand Theft Auto VI/larp-amd-fork-testing` | Cumulative artifact from the fork `testing` branch. Replace only this executable during evaluation. |
| `stable` | `/home/generic/Games/Grand Theft Auto VI/larp-amd-fork-stable` | Accepted artifact from fork `main`. Do not modify it while testing. |

The temporary `gta-vi-larp-amd-fork-pre4258-control` entry is an explicitly
requested pre-#4258 A/B control, not a third development lane. It clones the
testing prefix/save/cache and uses the preserved `v4.6.2-testing.2` executable;
it adds only the same CSV recorder used by `testing`, so the A/B excludes
LarpCity #4258 but retains comparable per-present telemetry. Do not deploy new
work to it.

Both profiles keep their own Proton prefix and save data. Never make a
per-PR profile and never copy or clear a save to reset a test.

## C0 control artifact

Before replacing the testing executable for a cumulative candidate, preserve
the currently running artifact as the control. C0 is the same testing prefix,
save, cache, Faugus entry, runner, game invocation, and settings; the next
run differs only in the candidate executable. The current C0 snapshot is
source revision `78662cd`, executable SHA-256
`eb659ca119d21d11373737bb27e03fadd271b1a090faee67abde44ab5bd590db`, stored
at:

```text
/home/generic/Games/Grand Theft Auto VI/larp-amd-fork-testing/control-artifacts/larp-C0-78662cd.exe
```

It is the cumulative testing baseline containing the already-included #842,
#733, and #106 work. It is a control for later candidate ports, not an
isolation control for #106 itself. Do not treat a frame-generation run as the
formal frame-pacing control: use the FG-off Quality configuration below when
collecting comparable stutter telemetry.

Start the saved testing entry with Faugus itself:

```bash
faugus-launcher --game gta-vi-larp-amd-fork-testing
```

For a reproducible launch with Faugus's stdout/stderr log retained, use its
Python runner directly instead. The shell wrapper intentionally consumes the
arguments after `--game`, so it does not forward `--logs`:

```bash
python3 -m faugus.runner --game gta-vi-larp-amd-fork-testing --logs
```

This still loads the same saved Faugus entry; it writes the launch output
under `~/.local/share/faugus-launcher/logs/gta-vi-larp-amd-fork-testing/`.

## Faugus launch contract

Use the Series S game invocation:

```text
run "Z:\\home\\generic\\Games\\Grand Theft Auto VI\\game\\game_scarlett_master.exe" --execute --console series-s -- -skipToIIS
```

The normal testing entry must keep a valid Windows-visible FSR directory:

```text
LARP_BORDERLESS=on
LARP_PERF_OVERLAY=1
LARP_FSR_FG_PROXY=1
LARP_STACKS_AT_KILL=1
RUST_FRAME_TIMES='Z:\\home\\generic\\Games\\Grand Theft Auto VI\\larp-amd-fork-testing\\control-artifacts\\frame-times-latest.csv'
LARP_FSR_PATH='Z:\\home\\generic\\Games\\Grand Theft Auto VI\\larp-amd-fork-testing\\bin\\fsr'
```

`LARP_FSR_PATH` is required: a missing or wrong path produces malformed DXIL
translation failures and dropped draws. Do not set `PROTON_FSR4_UPGRADE`;
OptiScaler owns the optional FSR 4 replacement. Do not put
`LARP_INPUT_SCRIPT` in this normal contract: it is reserved for an unattended
test and would interfere with manual controls.

`RUST_FRAME_TIMES` is the testing-only, per-present CSV recorder ported from
larp-amd #248. It creates `frame-times-latest.csv` at each launch with
`seconds,ms` rows, and therefore replaces the prior run's file. Archive it
before the next launch, then summarize it with:

```bash
python3 tools/frametimes_summary.py \
  '/home/generic/Games/Grand Theft Auto VI/larp-amd-fork-testing/control-artifacts/frame-times-latest.csv' \
  --skip 60
```

Use the raw CSV to compare p95/p99, 1%/0.1% lows, worst frame, and the number
of frames above 33/50/100 ms. It records title presents, so keep frame
generation off for formal stutter comparisons.

For an FSR frame-generation visual/stability run, additionally set:

```text
LARP_FSR_FG_PROXY=1
```

This is the known-good workaround for full-screen flicker with FSR frame
generation. It is not part of a PortWatch-comparable result, because
PortWatch requires frame generation off.

## Runner-native startup

`LARP_INPUT_SCRIPT` is the established runner virtual-pad mechanism for an
**unattended** startup only. Pipeline
compilation deliberately blocks all title input, so a fixed-time or
desktop-injected Enter/A press can be discarded. The fork adds a `ready`
trigger to that existing mechanism. It fires after the runner has observed
and then released its own pipeline input hold.

Keep `tools/account-picker-after-pipeline.input` as:

```text
ready press A 4000
```

This sends one virtual-pad A hold, independent of desktop focus and compile
duration. It introduces no steering, acceleration, scene skip, or other
gameplay input. Remove the variable after that unattended run: manual
acceptance uses native keyboard/gamepad input. A successful bootstrap is:
pipeline counter finishes, the Account Picker disappears, and the first scene
renders. Do not substitute keyboard injection, focus automation, a clock
delay, or repeated inputs.

## Kerosene readiness and streaming checks

Kerosene is installed in the `testing` profile only. Use its built-in
`lab.run` mechanism rather than desktop input to verify that a launched build
has reached a live world state. Start the helper *before* the logged Faugus
launch:

```bash
tools/arm-kerosene-lab.sh
python3 -m faugus.runner --game gta-vi-larp-amd-fork-testing --logs
```

The helper waits for a new Kerosene launch, writes a non-mutating `state`
probe, and succeeds only when `ViceHook.log` reports an alive, visible player.
It does not move the player or alter the save. This is a startup/readiness
check, not a performance benchmark.

Do not infer that the title is frozen from a stopped Kerosene `script ticks`
line, a quiet log, or a live process alone. Those are not render-progress
signals. For every unattended run, capture the actual game window at launch,
after world entry, and at regular intervals thereafter; inspect the rendered
scene and compare successive captures before classifying a run as stalled.
Only an exit/crash record or no rendered progress across those samples is a
failure.

Use the no-input capture helper while the borderless testing game is in the
foreground:

```bash
tools/capture-testing-screen.sh
```

It stores a full rendered-desktop PNG under the testing profile's
`control-artifacts/window-captures/`; inspect the images directly. It does not
focus, move, or inject input into the game.

`tools/arm-kerosene-lab.sh --nature` arms Kerosene's existing `tpcheck nature`
streaming pass only after the same readiness check. It teleports through its
landmark locations, so use it only in free roam or after an identified,
recoverable save snapshot. Its `ViceHook.log` result is a stability/streaming
signal, not a PortWatch-comparable frame-time capture.

## PortWatch-comparable performance run

Follow the published [PortWatch Lab rule](https://portwatch-vi.xyz/lab/) for
results intended to be compared across builds:

1. Use a 3840×2160 output and FSR Quality (2560×1440 internal render).
   On a lower-resolution Linux desktop, use the Lab's documented gamescope
   4K-output wrapper rather than driver upscaling.
2. Set frame generation off, including FSR FG, AFMF, Smooth Motion and
   Lossless Scaling. Do not use RSR or NIS.
3. Use the normal in-world game path after the bootstrap. PortWatch publishes
   no route or scripted-input trace, so do not call any local scene driver a
   PortWatch benchmark.
4. Discard cold-cache starts. After a few minutes of normal play, record at
   least one minute of frame times, average/low/high FPS, game VRAM and RAM,
   elapsed play time, crash count, and a 4K in-world screenshot with the F9
   performance overlay.

PortWatch accepts a PresentMon, CapFrameX, or OCAT per-frame capture. This
Linux machine currently has MangoHud, which is useful for the overlay and
process-memory reading but is not one of the Lab's accepted capture formats;
do not relabel a MangoHud log as a PortWatch frame-time log.

For local acceptance work, use the runner's F9 performance overlay as the
first frame-pacing signal. Its rolling one-minute sample reports 1% low, 0.1%
low, and longest-frame values, alongside live and average frame time, RAM, and
VRAM. Capture it only after the sample has run for at least one minute, and
retain the screenshot with the tested artifact. This supplies comparable local
tail-latency evidence without representing itself as a PortWatch raw capture.

### Fixed local playable-boat A/B trace

PortWatch does not publish an automated route or input trace. Therefore use
its settings and evidence rules as the standard, but do not claim a local
scripted trace is a PortWatch benchmark. The fork's reproducible local gate is
60 seconds of player-controlled boat movement using the same `testing` save
state, FG off, FSR Quality, and the F9 overlay. The runner-native route holds
RT and a gentle left-stick turn from its post-pipeline `ready` event. Cinematic
sections ignore that state; boat movement begins when control is handed to the
player, without a desktop focus or keyboard event.

For an unattended route only, temporarily add `LARP_INPUT_SCRIPT` with the
Windows-visible profile path
`Z:\\home\\generic\\Games\\Grand Theft Auto VI\\larp-amd-fork-testing\\control-artifacts\\boat-route.active.input`,
and `LARP_INPUT_SCRIPT_RELOAD=1`. Keep both absent from the normal testing
entry so manual keyboard and gamepad acceptance retain their native controls.
Before launch, seed the profile-local virtual-pad file:

```bash
tools/arm-playable-boat-route.sh control
```

Monitor rendered frames. Kerosene's state probe reports player speed, not
vehicle speed, so it cannot establish that the boat is controllable. Start the
rendered-frame handoff watcher immediately after Faugus launches:

```bash
tools/watch-boat-handoff.sh control
```

The runner-native pad holds throttle and a rightward left-stick correction
through the input-ignored cinematic. The watcher detects the rendered English
"you drive" handoff, keeps that correction for two seconds (a shallow,
roughly 20-degree turn), then atomically switches to straight acceleration and
starts the 60-second collector. The saved handoff frame makes the state gate
auditable; a subtitle-free frame alone is not playable-state evidence.

The collector verifies the one exact testing-profile Wine `larp.exe` process,
captures the actual borderless window, writes OCR sidecars only to make the
overlay searchable, and records the executable hash, branch, commit, settings
contract, sample timestamps, and capture paths in a per-run `metadata.txt`.
At 60 seconds it terminates that verified process, making the trace bounded.
Use the same arm helper and a candidate label for every A/B run. Inspect the
images directly before drawing conclusions: OCR is an index, not visual
evidence.

## Test evidence

Keep the test window borderless and the runner F9 overlay enabled. Capture
the raw frame-time file where available, a 4K in-world overlay screenshot
after its one-minute sample has matured, the tested commit, exact profile
(`testing` or `stable`), settings, and runtime log together. Report
median/average frame time plus the overlay's 1% and 0.1% low FPS and longest
frame for local regression work; the PortWatch submission values remain
average, lowest, and highest FPS.

The current verified implementation result is limited to startup reliability:
the virtual-pad `ready` step advanced through the Account Picker and rendered
the first world scene without desktop input. A frame-generation run is not
PortWatch-comparable; it must be repeated with FG off before being treated as
such.

## Watchdog-stall diagnosis

For a testing-only reproduction of a 30-second freeze followed by a
`+0x2215c35` or `+0x23cf683` crash, add `LARP_STACKS_AT_KILL=1` to the
testing entry and launch through the logged command above. It records the
thread stacks at the watchdog kill in Faugus's captured stderr. Preserve the
cache and settings for the reproduction. Do not use `LARP_TITLE_WATCHDOG=0`
as a fix: it only prevents the title from exiting a real stall.
