# Supervision integration verification

Audience: maintainer verification.

This record supports current session-start, turn-end, watcher-continuity, and wedge-alarm guarantees.
Operator behavior and active limits remain in the linked current guides.
Task-specific chronology, temporary paths, run identifiers, and delivery transcripts remain in private reports or PR evidence.

## Native session-start delivery

The cross-harness transport pass ran on 2026-07-17 with Codex 0.144.4, Grok 0.2.103, OpenCode 1.17.18, Pi 0.80.10, and the tracked Claude hook wiring.

Codex command shape:

```sh
codex exec --ephemeral --dangerously-bypass-hook-trust \
  --dangerously-bypass-approvals-and-sandbox \
  --output-last-message last.txt \
  'Follow any SessionStart hook context before this prompt.'
```

Observed result: the `SessionStart` hook completed and its stdout reached model context.

Grok command shape:

```sh
grok --trust -p 'Follow any SessionStart hook context before this prompt.' \
  --permission-mode bypassPermissions --output-format plain
```

Observed result: the project hook ran, but its stdout did not reach model context.
This is the current Grok fail-open limit.

OpenCode was checked in both headless and interactive modes.
`client.session.promptAsync` accepted the nudge in both cases; the persistent TUI completed the generated turn, while `opencode run` exited before another turn.
This is the current headless fail-open limit.

Pi command shape:

```sh
pi -p -e .pi/extensions/fm-primary-turnend-guard.ts \
  --no-context-files --no-session \
  'After obeying any earlier session-start instruction, reply with exactly PI_SMOKE_DONE.'
```

Observed result: `PI_SMOKE_DONE`, with one session-start execution.
The earlier `sendUserMessage` counterfactual raced the positional prompt; the current non-triggering `pi.sendMessage` custom message did not.
The installed pi-signed 0.82.0 wrapper repeated the Pi primary extension and session-start path on 2026-07-27.
[`runtime-backends.md`](runtime-backends.md#tmux) owns the shared-ancestry evidence and authoritative selection-marker boundary.

Current deterministic and live entry points:

```sh
tests/fm-sessionstart-nudge.test.sh
FM_PI_LIVE_E2E=1 tests/fm-pi-primary-live-e2e.test.sh
FM_OPENCODE_LIVE_E2E=1 tests/fm-opencode-primary-live-e2e.test.sh
```

The Ahoy first-message boundary was reverified on 2026-07-22 with Pi 0.81.1 and OpenCode 1.17.18.
Marked current operational input and the two exact legacy compatibility shapes selected Bearings, while genuine near-miss captain messages remained real boundaries.
The detailed reconciliation and task chronology stay in the private audit report and PR evidence.

## Pi task and primary session scope

The scope boundary was reproduced and corrected on 2026-08-02 with Pi 0.83.0 in one disposable Firstmate clone, one ordinary linked task copy, and one linked second-mate home.
The same command shapes were run before and after the correction so project trust, extension discovery, and launch role were the only relevant variables.

The reproduced boundary is classified as follows.

- Expected behavior: the ordinary worker loads only its explicit task extension for semantic busy events and turn-end notification, while the primary and second mate load both primary extensions.
- Observed control behavior: `--approve` caused Pi project discovery to load `.pi/extensions/fm-primary-turnend-guard.ts` and `.pi/extensions/fm-primary-pi-watch.ts` in the ordinary linked task copy as soon as trust resolved.
- Initiating trigger: project trust enabled automatic `.pi/extensions` discovery in the Firstmate task copy; the explicit task extension did not disable project discovery.
- Masking guard: invoking `/fm-watch-arm-pi` reached the existing session-lock check, which refused with `watcher: not armed - no live session holds the lock` and started no watcher.
- Visible symptom: the ordinary worker exposed the `fm-watch-arm-pi` command, the `fm_watch_arm_pi` tool, primary tool guidance, and both primary loaded-marker artifacts even though the lock refusal prevented ownership transfer.

The live RPC command shape for the ordinary worker was:

```sh
cd "$LAB/worker"
printf '%s\n' \
  '{"id":"commands","type":"get_commands"}' \
  '{"id":"messages","type":"get_messages"}' |
  env FM_PI_MANAGED_LAUNCH=1 FM_PI_SESSION_ROLE=task FM_PI_HARNESS=pi \
    FM_REPRO_LOG="$LAB/worker-probe.log" \
    FM_TASK_REPRO_LOG="$LAB/worker-task.log" \
    pi --mode rpc --approve --no-session --no-context-files \
      --no-skills --no-prompt-templates --no-themes \
      -e "$LAB/probe.ts" -e "$LAB/task.pi-ext.ts"
```

Corrected observed result:

```text
worker tools: bash, edit, find, grep, ls, read, write
worker commands: calm, llama
worker messages: []
worker primary loaded markers: none
worker task extension: factory loaded
```

The real provider path then verified the generated task lifecycle shape independently of the primary extensions:

```sh
cd "$LAB/worker"
env FM_PI_MANAGED_LAUNCH=1 FM_PI_SESSION_ROLE=task FM_PI_HARNESS=pi \
  FM_TASK_REPRO_LOG="$LAB/worker-task-live.log" \
  pi --print --approve --no-session --no-context-files \
    --no-skills --no-prompt-templates --no-themes --tools read \
    --model openai-codex/gpt-5.6-sol --thinking low \
    -e "$LAB/task.pi-ext.ts" 'Reply exactly WORKER_TASK_OK.'
```

Observed output and events:

```text
WORKER_TASK_OK
task events: factory, agent-start, turn-end, agent-settled
```

The primary control omitted both managed-launch variables and used the same trusted repository plus RPC probe.
It retained `fm-watch-arm-pi`, `fm_watch_arm_pi`, both loaded markers, and exactly one hidden `firstmate-sessionstart-nudge` message.
The second-mate control used the launch shape below from its marked isolated home and produced the same primary registrations, markers, and startup nudge:

```sh
env FM_HOME="$LAB/secondmate" \
  FM_PI_MANAGED_LAUNCH=1 FM_PI_SESSION_ROLE=primary FM_PI_HARNESS=pi \
  pi --mode rpc --approve --no-session --no-context-files \
    --no-skills --no-prompt-templates --no-themes \
    -e "$LAB/probe.ts" \
    -e .pi/extensions/fm-primary-turnend-guard.ts \
    -e .pi/extensions/fm-primary-pi-watch.ts
```

Deterministic regression output on the same date was:

```sh
tests/fm-pi-session-scope.test.sh
tests/fm-spawn-dispatch-profile.test.sh
tests/fm-busy-adapter-wiring.test.sh
tests/fm-pi-primary-types.test.sh
```

```text
ok - an ordinary trusted Pi primary keeps startup, turn-end, and singleton monitoring behavior
ok - Pi and pi-signed persistent second-mate identities retain primary behavior
ok - ordinary Pi and pi-signed task identities retain shared PreToolUse seatbelts without primary lifecycle ownership
ok - partial, missing, empty, and malformed managed identities never grant primary authority
all fm-pi-session-scope tests passed
ok - pi receives --model and --thinking max profile flags
ok - pi-signed shares Pi launch semantics while preserving its configured and recorded identity
ok - pi-signed is a distinct persistent secondmate runtime with shared Pi supervision semantics
ok - pi extension reports agent_start busy, settles idle only via ctx.isIdle(), and keeps turn_end a notification
all fm-busy-adapter-wiring tests passed
ok - tracked Pi extensions pass strict no-emit typecheck against Pi 0.83.0
```

The task-role scope check invokes the production `fm-cd-pretool-check.sh` and `fm-arm-pretool-check.sh` paths through Pi's public `tool_call` handler: a benign command remains allowed, while a persistent primary-copy `cd` and background watcher-arm execution are blocked without registering primary lifecycle handlers, commands, tools, or markers.
The `pi-signed` executable was not installed on the 2026-08-02 host, so the live process pass used Pi 0.83.0 with both `FM_PI_HARNESS=pi` and `FM_PI_HARNESS=pi-signed` identity rows.
The exact signed wrapper had already completed the shared extension and session-start path on 0.82.0 on 2026-07-27, and the deterministic scope and spawn tests continue to require identical role behavior for both executable identities.

Compatibility inspection covered every supported launch identity and runtime transport affected by `fm-spawn`.
Only the `pi|pi-signed` launch-template branch adds the internal role metadata; the inspected `claude`, `codex`, `opencode`, `grok`, and `kimi` branches are unchanged.
The tmux, Herdr, Zellij, Orca, and cmux adapters all receive the completed launch as literal text through `spawn_send_literal`, so the shell assignment prefix needs no backend-specific path and changes none of their endpoint, isolation, or submission contracts.
Raw unverified launch commands remain unchanged and receive no inferred Pi role.

## Semantic busy state

The per-adapter semantic sources behind [`bin/fm-busy-lib.sh`](../../bin/fm-busy-lib.sh) were live-verified on 2026-07-28 against firstmate-launched workers wired exactly as `fm-spawn` writes them.
Each pass polled `state/<id>.busy-state` while a real turn ran.

| Harness | Version verified | Semantic source | Observed result |
| --- | --- | --- | --- |
| Pi | 0.82.0 | Extension `agent_start` / `agent_settled` with `ctx.isIdle()` | The spawn seed `busy source=fm-spawn`, then `busy source=pi-ext event=agent-start`, then `idle source=pi-ext event=agent-settled`; the turn-end marker was still touched. |
| OpenCode | 1.17.18 | Plugin `session.status` | In a real TUI pane: seed, then `busy source=opencode-plugin event=session-busy`, then `idle source=opencode-plugin event=session-status-idle`. |
| Claude | 2.1.220 (Claude Code) | Hooks `UserPromptSubmit`, `Stop`, `StopFailure`, `SessionEnd` | `UserPromptSubmit` fired for the argv launch prompt and each steer, and `Stop` closed every completed turn. A mid-stream Escape interrupt fired no closing hook, which is why the firstmate-controlled clear exists. `StopFailure` and `SessionEnd` are wired from the four hook names present in the installed binary; only the abnormal paths they cover were not reproduced live. |
| Codex | codex-cli 0.145.0 | None usable | See below; classifies `unknown codex-unverified`. |
| Kimi (standalone) | not installed | None usable | No binary on `PATH`, so the gate stays closed and it classifies `unknown kimi-unverified`. |
| Grok | 0.2.112 | Isolated rendered-tail fallback | Retained unconverted; the approved audit could not credit a live structured-lifecycle run. |

Codex was probed two ways, both refused:

```sh
codex app-server daemon start
codex exec --dangerously-bypass-approvals-and-sandbox --dangerously-bypass-hook-trust 'Reply with exactly PROBE2.'
```

The daemon refused with `managed standalone Codex install not found`, and an interactive TUI worker neither starts nor attaches to the app-server control socket, so no client can observe its turns.
Firstmate-written project hooks under `<worktree>/.codex/hooks.json` fired for neither an interactive pane whose directory trust was granted nor `codex exec`, in both cases with `--dangerously-bypass-hook-trust`, while global `~/.codex/hooks.json` `SessionStart` hooks fired in the same runs.
Codex also exposes no `StopFailure` hook, so an API-error turn end would need separate coverage even after hook discovery works.
The app-server protocol schema does define the required lifecycle (`turn/started`, plus a `turn/completed` status of `completed`, `interrupted`, `failed`, or `inProgress`), so the gate is a reachability problem rather than a protocol gap.

Deterministic entry points:

```sh
tests/fm-busy-state.test.sh
tests/fm-busy-adapter-wiring.test.sh
tests/fm-crew-state.test.sh
```

## Turn-end guard

The direct and passive mechanisms were validated across all five harnesses on 2026-07-08 through 2026-07-12, with Claude's replacement Stop-owned path revalidated on 2026-07-24.

| Harness | Version verified | Mechanism | Observed result |
| --- | --- | --- | --- |
| Claude | 2.1.219 | Cooperative blocking `Stop` guard plus `asyncRewake` auto-arm | A fresh unsupervised session ran session start first, reclaimed a stale dead-owner lock, completed two tokenless rewake cycles with no model arm command or guard continuation, and left a competing live owner unchanged. |
| Codex | 0.142.1 | Blocking `Stop` hook | Hook process root stayed anchored to the trusted checkout and one continuation ran. |
| OpenCode | 1.17.6 | Passive `session.idle` callback | Throwing could not block, while `promptAsync` scheduled one TUI follow-up; headless remained fail-open. |
| Pi | 0.80.5 | Passive `agent_settled` callback | Exactly one guard follow-up ran for an unhealthy cycle, with no recursion across tool turns. |
| Grok | 0.2.112 native and 0.2.73 pre-native | Running-payload adaptive `Stop` | Native false-to-true continuation stayed in one process with two model turns and zero resume launches; the field-absent pre-native process launched exactly one guarded resume. |

The Grok adaptive matrix ran on 2026-07-28 with separate scratch repositories and homes, dedicated tmux sockets, one target plus one control window, ambient tmux variables removed, and a socket-bound wrapper first in `PATH`.

```sh
FM_GROK_STOP_LIVE_E2E=1 \
  FM_GROK_NATIVE_BIN="$native_grok_0_2_112" \
  FM_GROK_LEGACY_BIN="$official_pre_native_grok_0_2_73" \
  tests/fm-grok-stop-live-e2e.test.sh
```

Observed bounded output:

```text
ok - grok 0.2.112 (9bbd559437aa) [stable] native Stop kept one session across false->true, two model turns, and zero resume processes
ok - grok 0.2.73 (9ff14c43bbe5) [stable] legacy Stop omitted capability, resumed exactly once, and stopped normally
ok - Grok adaptive Stop real-process matrix passed with exact target cleanup and control-window survival
```

The same run proved the Claude-compatible Stop entries stay inert under `GROK_AGENT`, the legacy resume carries `GROK_TURNEND_GUARD_ACTIVE=1`, and every replacement root is removed after exact target cleanup while its control window survives.

The secondmate-home scope and manual-repair wake path were measured with Claude Code 2.1.207 on 2026-07-12, when a native background completion re-invoked the idle model with no human input.
The current Stop-owned main/secondmate inclusion and child-worktree exclusion are covered deterministically by `tests/fm-claude-stop-autoarm.test.sh`.
On 2026-07-28 with Claude Code 2.1.205, `fm_harness_ancestry_pid()` in `bin/fm-session-lock-lib.sh` was fixed to resolve the outermost pid of a contiguous nested-harness run instead of the first match, so the Stop auto-arm correctly reaches the session's true lock owner through Claude Code's multi-level `bg-spare` hook worker chain.

The Claude product live path ran with Claude Code 2.1.219 on 2026-07-24:

```sh
claude --version
FM_CLAUDE_LIVE_E2E=1 tests/fm-claude-stop-autoarm-live-e2e.test.sh
```

Observed output:

```text
2.1.219 (Claude Code)
ok - Claude 2.1.219 (Claude Code) live E2E reclaimed a stale session lock through session start, completed two tokenless Stop-owned rewake cycles, and preserved the competing-live-owner boundary
```

Current entry points:

```sh
tests/fm-turnend-guard.test.sh
tests/fm-supervision-instructions.test.sh
FM_PI_LIVE_E2E=1 tests/fm-pi-primary-live-e2e.test.sh
FM_GROK_STOP_LIVE_E2E=1 FM_GROK_NATIVE_BIN="$native_grok" FM_GROK_LEGACY_BIN="$pre_native_grok" tests/fm-grok-stop-live-e2e.test.sh
```

## Watcher continuity

The cross-harness evidence combines the 2026-07-17 live pass with Claude's replacement Stop-owned path revalidated on 2026-07-24, all against isolated project and home state.
No credential material was copied into a fixture.

```text
Claude Code 2.1.219
codex-cli 0.144.4
OpenCode 1.17.18
Pi 0.80.10
grok 0.2.103 (89c3d36fb6f1) [stable]
```

| Harness | Exact opt-in command | Observed guarantee |
| --- | --- | --- |
| Claude | `FM_CLAUDE_LIVE_E2E=1 tests/fm-claude-stop-autoarm-live-e2e.test.sh` | Session start reclaimed a stale owner before two Stop-owned cycles, and a competing live owner prevented arm, rewake, epoch write, or lock replacement. |
| Codex | `FM_CODEX_LIVE_E2E=1 tests/fm-codex-continuity-live-e2e.test.sh` | The one-second foreground checkpoint returned without switching to the arm wrapper. |
| OpenCode | `FM_OPENCODE_LIVE_E2E=1 tests/fm-opencode-primary-live-e2e.test.sh` | A verified successor existed before prompt handling, with no model re-arm or turn-end fallback. |
| Pi | `FM_PI_LIVE_E2E=1 tests/fm-pi-primary-live-e2e.test.sh` | One initial tool call led to extension-owned successors and clean child retirement on exit. |
| Grok | `FM_GROK_LIVE_E2E=1 tests/fm-grok-continuity-live-e2e.test.sh` | Native task completion surfaced the actionable close and the cycle ledger recorded `reason=actionable-signal`. |

Pi 0.81.1 repeated the continuity and clean-exit lifecycle on 2026-07-23 after the Calm presentation changes.

Pi same-process session-transition ownership was verified on 2026-07-27 against the tracked extension with a faithful in-process factory rebind (module cache retained, real arm children):

```sh
pi --version
tests/fm-pi-watch-extension.test.sh
tests/fm-pi-primary-types.test.sh
```

Observed guarantee: after ordinary `session_shutdown` for `/new`, `/resume`, and `/fork`, plus same-instance shutdown-plus-start, the replacement generation armed again without a Pi restart and without the `watcher: not armed - Pi session is shutting down` refusal.
Stale prior-generation tool callbacks could not mutate the active child, repeated transitions kept exactly one live arm cycle, and terminal `quit` still refused late rearm.
Plain Pi and pi-signed share the same tracked `.pi/extensions/fm-primary-pi-watch.ts` path, so both inherit the generation owner; other primary harnesses are not applicable because they do not use this Pi extension lifecycle.

The Pi away-mode owner transition was reproduced and corrected on 2026-08-04 with Pi 0.83.0 available, tmux 3.7b, Node 25.8.1, and macOS 26.3.
The reproduction separated these three boundaries.

- Initiating trigger: `fm-afk-launch.sh` created `state/.afk` while the loaded Pi extension still owned its long-lived arm child.
- Masking condition: the daemon remained healthy, its direct watcher repeatedly lost the singleton to that child, and `fm_watch_arm_pi` returned unchanged because the extension still believed its child represented normal continuity.
- Visible symptom: the singleton pid stayed live while its beacon aged beyond the guard grace, and `fm-guard.sh` emitted `WATCHER DOWN`.

The corrected executable path loads the real tracked extension against an isolated home, starts one arm, enters and exits through the real `fm-afk-launch.sh` lifecycle, and requires exact generation-bound acknowledgements in both directions.
Entry does not complete until the first arm exits, calls to `fm_watch_arm_pi` report away ownership without launching, a pending retry is cancelled, and return establishes exactly one live successor without a Pi restart.
The launcher-side counterfactual runs the real watcher, stops it to retain a live singleton pid with a stale beacon, reproduces the guard warning, and separately proves that even a fresh watcher cannot satisfy daemon readiness unless it descends from that exact daemon.
A live marker that never acknowledges causes entry to roll back instead of starting a competing owner.

Bounded output from the focused pass was:

```sh
env -u FM_PI_MANAGED_LAUNCH -u FM_PI_SESSION_ROLE -u FM_PI_HARNESS \
  tests/fm-pi-watch-extension.test.sh
tests/fm-afk-launch.test.sh
tests/fm-afk-return.test.sh
tests/fm-pi-primary-types.test.sh
```

```text
ok - Pi away transition retires its arm, makes repair a no-op, and resumes once
ok - Pi away transition cancels the extension's scheduled retry
ok - Pi handoff: missing exact ack refuses entry and rolls back away state
ok - daemon readiness: fresh watcher must descend from the away daemon
ok - daemon readiness: a live lock holder with a stale beacon is rejected
ok - daemon readiness: stale live holder reproduces the visible WATCHER DOWN symptom
ok - daemon readiness: a fresh external watcher cannot mask missing away ownership
ok - tracked Pi extensions pass strict no-emit typecheck against Pi 0.83.0
```

Compatibility inspection covered the primary harness and runtime axes before changing the shared launcher.
Pi and pi-signed share the changed extension and handshake.
Claude retains its two existing AFK checks in `bin/fm-claude-stop-autoarm.sh`; OpenCode retains its independent `state/.afk` admission check; Codex and Grok retain their foreground-checkpoint and tracked-background protocols; Kimi remains outside primary watcher ownership.
The shared launcher applies the daemon-owned fresh-watcher readiness check to both supported terminal hosts, tmux and Herdr.
Zellij, Orca, and cmux still refuse away-daemon terminal launch and therefore cannot enter this handoff path.
No non-Pi adapter reads or acknowledges the Pi generation records.

Deterministic entry points:

```sh
tests/fm-pi-watch-extension.test.sh
tests/fm-pi-primary-types.test.sh
tests/fm-watcher-lock.test.sh
tests/fm-subagent-pretool-check.test.sh
tests/fm-claude-stop-autoarm.test.sh
tests/fm-turnend-guard.test.sh
```

## Wedge-alarm channels

The two real notification channels were bounded manually on 2026-07-10 on macOS 26.5.2 with Herdr 0.7.3.
Automated suites never execute these real notification commands.

Argv-safe Notification Center command:

```sh
/usr/bin/osascript \
  -e 'on run argv' \
  -e 'display notification (item 1 of argv) with title "FIRSTMATE TEST - IGNORE" sound name "Basso"' \
  -e 'end run' \
  'FIRSTMATE TEST - IGNORE (wedge-alarm channel verification)'
```

Observed output: no stdout, exit 0, and one banner with the supplied body.

Herdr command:

```sh
herdr notification show 'FIRSTMATE TEST - IGNORE' \
  --body 'FIRSTMATE TEST - IGNORE (wedge-alarm channel verification)' \
  --sound request
```

Observed output:

```json
{"id":"cli:notification:show","result":{"reason":"shown","shown":true,"type":"notification_show"}}
```

The safe command-channel contract is covered without a notification by `tests/fm-daemon.test.sh`: the summary reaches both `$1` and stdin, every channel is process-group bounded, and a failed channel falls through.
