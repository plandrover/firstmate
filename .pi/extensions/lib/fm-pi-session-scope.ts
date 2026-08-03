// Firstmate-managed Pi launch scope.
//
// This file is the single owner of the launch/session identity contract used by
// the tracked primary Pi extensions. An ordinary trusted `pi` or `pi-signed`
// launch sets neither variable and is a primary session. A launch created by
// fm-spawn sets FM_PI_MANAGED_LAUNCH=1 plus exactly one FM_PI_SESSION_ROLE:
// `task` for an ordinary task worker or `primary` for a persistent second mate.
// A partial, empty, or malformed managed identity is quarantined rather than
// receiving primary authority. Task and quarantined sessions must return from
// each primary extension factory before it registers commands or tools, writes
// loaded markers, invokes session start or guard commands, or starts
// monitoring. The one documented exception is the cross-harness PreToolUse
// seatbelt relay (fm-primary-turnend-guard.ts's tool_call handler), which
// registers regardless of scope so Pi task workers keep the same
// fm-arm-pretool-check.sh/fm-cd-pretool-check.sh coverage that Claude and
// Codex wire unconditionally; each seatbelt script owns its own scope and
// stays inert when it does not apply. These variables are internal launch
// metadata, not user configuration.

export type FirstmatePiSessionScope = "primary" | "task" | "quarantine";

const MANAGED_LAUNCH = "FM_PI_MANAGED_LAUNCH";
const SESSION_ROLE = "FM_PI_SESSION_ROLE";

function hasEnvironmentEntry(name: string): boolean {
  return Object.prototype.hasOwnProperty.call(process.env, name);
}

export function firstmatePiSessionScope(): FirstmatePiSessionScope {
  const hasManagedLaunch = hasEnvironmentEntry(MANAGED_LAUNCH);
  const hasSessionRole = hasEnvironmentEntry(SESSION_ROLE);

  if (!hasManagedLaunch && !hasSessionRole) return "primary";
  if (process.env[MANAGED_LAUNCH] !== "1") return "quarantine";
  if (process.env[SESSION_ROLE] === "primary") return "primary";
  if (process.env[SESSION_ROLE] === "task") return "task";
  return "quarantine";
}

export function primaryPiSessionEnabled(): boolean {
  return firstmatePiSessionScope() === "primary";
}
