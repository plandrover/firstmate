#!/usr/bin/env bash
# Behavior tests for the Firstmate-managed Pi launch/session identity contract.
# The contract itself is owned by .pi/extensions/lib/fm-pi-session-scope.ts.
set -u

# shellcheck source=tests/lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

TMP_ROOT=$(fm_test_tmproot fm-pi-session-scope)
REPO="$TMP_ROOT/repo"
HOME_DIR="$TMP_ROOT/home"
ACTION_LOG="$TMP_ROOT/primary-actions.log"
STOP_FILE="$TMP_ROOT/watch-stop"

install_fixture() {
  mkdir -p \
    "$REPO/.pi/extensions/lib" \
    "$REPO/bin" \
    "$REPO/node_modules/@earendil-works/pi-coding-agent" \
    "$REPO/node_modules/@earendil-works/pi-tui" \
    "$REPO/node_modules/typebox" \
    "$HOME_DIR/state" "$HOME_DIR/config"
  cp "$ROOT/.pi/extensions/fm-primary-turnend-guard.ts" "$REPO/.pi/extensions/"
  cp "$ROOT/.pi/extensions/fm-primary-pi-watch.ts" "$REPO/.pi/extensions/"
  cp "$ROOT/.pi/extensions/lib/fm-calm-visibility.ts" "$REPO/.pi/extensions/lib/"
  cp "$ROOT/.pi/extensions/lib/fm-operational-input.ts" "$REPO/.pi/extensions/lib/"
  cp "$ROOT/.pi/extensions/lib/fm-pi-session-scope.ts" "$REPO/.pi/extensions/lib/"
  printf '# Firstmate fixture\n' > "$REPO/AGENTS.md"
  cp \
    "$ROOT/bin/fm-arm-command-policy.mjs" \
    "$ROOT/bin/fm-arm-pretool-check.sh" \
    "$ROOT/bin/fm-cd-command-policy.mjs" \
    "$ROOT/bin/fm-cd-pretool-check.sh" \
    "$ROOT/bin/fm-operational-input.sh" \
    "$REPO/bin/"
  git init -q "$REPO"

  cat > "$REPO/node_modules/@earendil-works/pi-coding-agent/package.json" <<'JSON'
{"name":"@earendil-works/pi-coding-agent","type":"module","exports":"./index.js"}
JSON
  cat > "$REPO/node_modules/@earendil-works/pi-coding-agent/index.js" <<'JS'
export function getMarkdownTheme() { return {}; }
export class UserMessageComponent {
  render() { return []; }
  invalidate() {}
}
JS
  cat > "$REPO/node_modules/@earendil-works/pi-tui/package.json" <<'JSON'
{"name":"@earendil-works/pi-tui","type":"module","exports":"./index.js"}
JSON
  cat > "$REPO/node_modules/@earendil-works/pi-tui/index.js" <<'JS'
export class Box {
  addChild() {}
  clear() {}
  setBgFn() {}
}
export class Container {}
export class Text {}
JS
  cat > "$REPO/node_modules/typebox/package.json" <<'JSON'
{"name":"typebox","type":"module","exports":"./index.js"}
JSON
  cat > "$REPO/node_modules/typebox/index.js" <<'JS'
export const Type = {
  Object(properties) {
    return { type: "object", properties, additionalProperties: false };
  },
};
JS

  cat > "$REPO/bin/fm-sessionstart-nudge.sh" <<'SH'
#!/usr/bin/env bash
printf 'session-start\n' >> "${FM_PRIMARY_ACTION_LOG:?}"
printf 'PRIMARY_NUDGE\n'
SH
  cat > "$REPO/bin/fm-turnend-guard.sh" <<'SH'
#!/usr/bin/env bash
cat >/dev/null
printf 'turn-end-guard\n' >> "${FM_PRIMARY_ACTION_LOG:?}"
printf 'PRIMARY_GUARD_BLOCK\n' >&2
exit 2
SH
  cat > "$REPO/bin/fm-watch-arm.sh" <<'SH'
#!/usr/bin/env bash
printf 'watch-arm\n' >> "${FM_PRIMARY_ACTION_LOG:?}"
printf 'watcher: started pid=%s (beacon fresh)\n' "$$"
trap 'exit 0' TERM INT
while [ ! -e "${FM_STOP_FILE:?}" ]; do sleep 0.02; done
SH
  chmod +x "$REPO/bin/"*.sh
}

reset_case() {
  rm -f "$ACTION_LOG" "$STOP_FILE" \
    "$HOME_DIR/state/.pi-turnend-extension-loaded" \
    "$HOME_DIR/state/.pi-watch-extension-loaded" \
    "$HOME_DIR/state/.lock"
}

run_extension_case() { # <expected enabled|quarantined>
  local expected=$1 out status
  local -a scope_env=(-u FM_PI_MANAGED_LAUNCH -u FM_PI_SESSION_ROLE -u FM_PI_HARNESS)
  if [ "${FM_PI_MANAGED_LAUNCH+x}" = x ]; then
    scope_env+=("FM_PI_MANAGED_LAUNCH=$FM_PI_MANAGED_LAUNCH")
  fi
  if [ "${FM_PI_SESSION_ROLE+x}" = x ]; then
    scope_env+=("FM_PI_SESSION_ROLE=$FM_PI_SESSION_ROLE")
  fi
  if [ "${FM_PI_HARNESS+x}" = x ]; then
    scope_env+=("FM_PI_HARNESS=$FM_PI_HARNESS")
  fi
  out=$(env "${scope_env[@]}" EXPECTED="$expected" \
    TURNEND="$REPO/.pi/extensions/fm-primary-turnend-guard.ts" \
    WATCH="$REPO/.pi/extensions/fm-primary-pi-watch.ts" \
    FM_HOME="$HOME_DIR" FM_ROOT_OVERRIDE="$REPO" \
    FM_PRIMARY_ACTION_LOG="$ACTION_LOG" FM_STOP_FILE="$STOP_FILE" \
    node --input-type=module 2>&1 <<'EOF'
import { existsSync, readFileSync, writeFileSync } from "node:fs";
import { pathToFileURL } from "node:url";

const handlers = new Map();
const commands = new Map();
const tools = new Map();
const customMessages = [];
const followUps = [];
const pi = {
  on(event, handler) {
    const values = handlers.get(event) ?? [];
    values.push(handler);
    handlers.set(event, values);
  },
  registerCommand(name, options) {
    commands.set(name, options);
  },
  registerTool(tool) {
    tools.set(tool.name, tool);
  },
  sendMessage(message) {
    customMessages.push(message);
  },
  async sendUserMessage(message, options) {
    followUps.push({ message, options });
  },
};

const turnend = await import(pathToFileURL(process.env.TURNEND).href);
const watch = await import(pathToFileURL(process.env.WATCH).href);
turnend.default(pi);
watch.default(pi);

if (process.env.EXPECTED === "quarantined") {
  const primaryOnlyHandlers = [...handlers.keys()].filter((key) => key !== "tool_call");
  if (primaryOnlyHandlers.length !== 0) throw new Error(`quarantined extensions registered primary-only handlers: ${primaryOnlyHandlers}`);
  if (commands.size !== 0) throw new Error(`quarantined extension registered commands: ${[...commands.keys()]}`);
  if (tools.size !== 0) throw new Error(`quarantined extension registered tools: ${[...tools.keys()]}`);
  if (customMessages.length !== 0 || followUps.length !== 0) throw new Error("quarantined extension sent a message");
  if (existsSync(`${process.env.FM_HOME}/state/.pi-turnend-extension-loaded`)) throw new Error("quarantined turn-end extension wrote its loaded marker");
  if (existsSync(`${process.env.FM_HOME}/state/.pi-watch-extension-loaded`)) throw new Error("quarantined watcher extension wrote its loaded marker");
  if (existsSync(process.env.FM_PRIMARY_ACTION_LOG)) throw new Error(`quarantined extension invoked a primary command: ${readFileSync(process.env.FM_PRIMARY_ACTION_LOG, "utf8")}`);
  const toolCallHandlers = handlers.get("tool_call") ?? [];
  if (toolCallHandlers.length !== 1) throw new Error(`expected the cross-harness PreToolUse seatbelt relay to still register: ${toolCallHandlers.length}`);
  const seatbeltResult = await toolCallHandlers[0]({ type: "tool_call", toolName: "bash", input: { command: "echo hi" } });
  if (seatbeltResult?.block) throw new Error(`seatbelt relay unexpectedly blocked an inert command: ${JSON.stringify(seatbeltResult)}`);
  const cdSeatbeltResult = await toolCallHandlers[0]({ type: "tool_call", toolName: "bash", input: { command: "cd projects/example" } });
  if (cdSeatbeltResult?.block !== true) throw new Error(`seatbelt relay allowed a primary-copy cd attempt: ${JSON.stringify(cdSeatbeltResult)}`);
  const armSeatbeltResult = await toolCallHandlers[0]({ type: "tool_call", toolName: "bash", input: { command: "bin/fm-watch-arm.sh &" } });
  if (armSeatbeltResult?.block !== true) throw new Error(`seatbelt relay allowed unsafe watcher-arm execution: ${JSON.stringify(armSeatbeltResult)}`);
  process.exit(0);
}

if (!handlers.has("session_start")) throw new Error("primary session_start handler was not registered");
if (!handlers.has("agent_settled")) throw new Error("primary turn-end guard was not registered");
if ((handlers.get("tool_call") ?? []).length !== 1) throw new Error("primary session did not retain exactly one shared PreToolUse seatbelt relay");
if (!commands.has("fm-watch-arm-pi")) throw new Error("primary watcher command was not registered");
if (!tools.has("fm_watch_arm_pi")) throw new Error("primary watcher tool was not registered");
for (const handler of handlers.get("session_start") ?? []) await handler({ reason: "startup" }, {});
if (!customMessages.some((message) => message.content === "PRIMARY_NUDGE")) {
  throw new Error(`primary startup nudge was not delivered: ${JSON.stringify(customMessages)}`);
}
if (!existsSync(`${process.env.FM_HOME}/state/.pi-turnend-extension-loaded`)) throw new Error("primary turn-end marker was not written");
if (!existsSync(`${process.env.FM_HOME}/state/.pi-watch-extension-loaded`)) throw new Error("primary watcher marker was not written");

for (const handler of handlers.get("agent_settled") ?? []) await handler({ type: "agent_settled" }, {});
if (followUps.length !== 1 || !followUps[0].message.includes("PRIMARY_GUARD_BLOCK")) {
  throw new Error(`primary guard did not force one follow-up: ${JSON.stringify(followUps)}`);
}

writeFileSync(`${process.env.FM_HOME}/state/.lock`, `${process.pid}\n`);
const tool = tools.get("fm_watch_arm_pi");
const first = await tool.execute("scope-first", {}, undefined, undefined, {});
const second = await tool.execute("scope-second", {}, undefined, undefined, {});
if (!first.content[0]?.text.includes("started Pi extension arm child")) throw new Error("primary watcher did not start");
if (!second.content[0]?.text.includes("already owns an arm child")) throw new Error("primary watcher did not retain singleton ownership");
for (let i = 0; i < 100; i += 1) {
  const rows = existsSync(process.env.FM_PRIMARY_ACTION_LOG)
    ? readFileSync(process.env.FM_PRIMARY_ACTION_LOG, "utf8").trim().split("\n")
    : [];
  if (rows.filter((row) => row === "watch-arm").length === 1) break;
  await new Promise((resolve) => setTimeout(resolve, 10));
}
const actions = readFileSync(process.env.FM_PRIMARY_ACTION_LOG, "utf8").trim().split("\n");
if (actions.filter((row) => row === "watch-arm").length !== 1) {
  throw new Error(`primary watcher started a non-singleton cycle: ${actions}`);
}
writeFileSync(process.env.FM_STOP_FILE, "stop\n");
EOF
  )
  status=$?
  expect_code 0 "$status" "Pi session-scope $expected case should satisfy its extension boundary: $out"
  [ -z "$out" ] || fail "Pi session-scope $expected case printed output: $out"
}

run_unmanaged_primary_case() {
  reset_case
  unset FM_PI_MANAGED_LAUNCH FM_PI_SESSION_ROLE FM_PI_HARNESS
  run_extension_case enabled
  pass "an ordinary trusted Pi primary keeps startup, turn-end, and singleton monitoring behavior"
}

run_managed_primary_cases() {
  local harness
  for harness in pi pi-signed; do
    reset_case
    FM_PI_MANAGED_LAUNCH=1 FM_PI_SESSION_ROLE=primary FM_PI_HARNESS="$harness" \
      run_extension_case enabled
  done
  pass "Pi and pi-signed persistent second-mate identities retain primary behavior"
}

run_managed_task_cases() {
  local harness
  for harness in pi pi-signed; do
    reset_case
    FM_PI_MANAGED_LAUNCH=1 FM_PI_SESSION_ROLE=task FM_PI_HARNESS="$harness" \
      run_extension_case quarantined
  done
  pass "ordinary Pi and pi-signed task identities retain shared PreToolUse seatbelts without primary lifecycle ownership"
}

run_invalid_identity_cases() {
  reset_case
  FM_PI_MANAGED_LAUNCH=1 run_extension_case quarantined
  reset_case
  FM_PI_SESSION_ROLE=primary run_extension_case quarantined
  reset_case
  FM_PI_MANAGED_LAUNCH=1 FM_PI_SESSION_ROLE=unknown run_extension_case quarantined
  reset_case
  FM_PI_MANAGED_LAUNCH=0 FM_PI_SESSION_ROLE=primary run_extension_case quarantined
  reset_case
  FM_PI_MANAGED_LAUNCH='' FM_PI_SESSION_ROLE='' run_extension_case quarantined
  pass "partial, missing, empty, and malformed managed identities never grant primary authority"
}

install_fixture
run_unmanaged_primary_case
run_managed_primary_cases
run_managed_task_cases
run_invalid_identity_cases
printf '%s\n' "all fm-pi-session-scope tests passed"
