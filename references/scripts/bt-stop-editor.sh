#!/usr/bin/env bash
# ============================================================================
# bt-stop-editor.sh - Stop the resident Editor holding a project, on any platform.
#
#   ./bt-stop-editor.sh <ProjectPath> [--discard]     (either order)
#
# Copilot mode leaves an Editor running on purpose. Until it is stopped the
# project is locked and the Unity Hub cannot open it. Use this rather than
# `kill $!`: the pid the scaffold prints is the shell's job id, which is not a
# Windows pid, and kill(1) cannot signal a native Windows process from Git Bash.
#
# Default: save the open scenes (`unity command editor save_all`), then run a
# plain `unity close`. On Unity CLI 1.4.0 a plain close refuses (exit 6) while
# any scene or Prefab Stage edit is unsaved; `editor save_all` saves scenes
# only, never an open Prefab Stage. On a refusal, or an Editor that does not
# quit, this prints the CLI's message (the unsaved list) and exits 2, leaving
# the Editor running and its lock in place: save those edits, or ask the user,
# and run it again. A close that times out but whose Editor quits within the
# wait below still counts as stopped. (CLI 1.3.0's close quits without checking
# for unsaved work.)
#
# --discard throws away every unsaved scene and Prefab Stage edit: it runs
# `unity close --force` (on CLI 1.4.0 --force implies --discard; it works on
# 1.3.0 too), then kills the pid as a fallback. Use it only on edits that are
# provably yours to lose (an Editor you started, an Editor in Safe Mode), or
# after the user says yes.
#
# Exit codes:
#   0  the Editor stopped (lock cleared), or no Editor is registered for the
#      project (lock left untouched)
#   1  the Editor is still running after --discard (lock left in place), or a
#      usage error (no project path, two of them, or an unknown option)
#   2  the Editor refused to close or did not quit (the CLI's message is
#      printed); the Editor and its lock are left as they were
# ============================================================================
set -uo pipefail
export PATH="$HOME/.unity/bin:$PATH"

USAGE="usage: bt-stop-editor.sh <ProjectPath> [--discard]"
# Seconds `unity close` waits for the Editor to exit.
CLOSE_TIMEOUT_SECONDS=30
# Seconds this script then waits for the Editor's process to be gone.
EXIT_WAIT_SECONDS=15

# Exit code of `unity close` when it refuses because of unsaved work (CLI 1.4.0 COMMAND_FAILED).
CLOSE_REFUSED_EXIT_CODE=6

DISCARD=0
PROJECT_ARGUMENT=""
for argument in "$@"; do
  case "$argument" in
    --discard) DISCARD=1 ;;
    -*) echo "$USAGE" >&2; exit 1 ;;
    *)
      if [ -n "$PROJECT_ARGUMENT" ]; then echo "$USAGE" >&2; exit 1; fi
      PROJECT_ARGUMENT="$argument" ;;
  esac
done
if [ -z "$PROJECT_ARGUMENT" ]; then echo "$USAGE" >&2; exit 1; fi
PROJ=$(printf '%s' "$PROJECT_ARGUMENT" | tr '\\' '/')

# CLI 1.3.0 renamed `unity pipeline list` to `unity pipeline editors`; older CLIs only know the first.
PID=$({ unity pipeline editors --format json 2>/dev/null || unity pipeline list --format json 2>/dev/null; } | BT_PROJ="$PROJ" python3 -c "
import json, os, sys
want = os.path.normcase(os.path.abspath(os.environ['BT_PROJ']))
try: inst = json.load(sys.stdin)['data']['instances']
except Exception: sys.exit(0)
for i in inst:
    if i.get('isRunning') and os.path.normcase(os.path.abspath(i.get('projectPath', ''))) == want:
        print(i['pid']); break")

# kill -0 cannot see a native Windows process from Git Bash; ask tasklist there.
alive(){
  if command -v tasklist >/dev/null 2>&1; then tasklist //FI "PID eq $1" 2>/dev/null | grep -q " $1 "
  else kill -0 "$1" 2>/dev/null; fi
}

# Succeeds once the Editor's process is gone; fails if it is still running after EXIT_WAIT_SECONDS.
wait_for_exit(){
  for _ in $(seq 1 "$EXIT_WAIT_SECONDS"); do alive "$PID" || return 0; sleep 1; done
  ! alive "$PID"
}

# Last resort for --discard only: end the Editor's process directly.
kill_editor(){
  if command -v taskkill >/dev/null 2>&1; then taskkill //PID "$PID" //F >/dev/null 2>&1
  else kill "$PID" 2>/dev/null; fi
}

if [ -z "$PID" ]; then
  echo "no running Editor registered for $PROJ - lock left untouched"
  exit 0
fi

if [ "$DISCARD" -eq 1 ]; then
  echo "stopping Editor pid $PID - discarding its unsaved scene and Prefab Stage edits"
  if ! DISCARD_OUTPUT=$(unity close "$PROJ" --force --timeout "$CLOSE_TIMEOUT_SECONDS" 2>&1); then # --discard
    kill_editor
  fi
  printf '%s\n' "$DISCARD_OUTPUT"
  if ! wait_for_exit; then
    echo "ERROR: Editor pid $PID is still running - lock left in place" >&2
    exit 1
  fi
else
  echo "stopping Editor pid $PID"
  # Scenes only: an open Prefab Stage needs its own save (unity-editor-commands.md §3, Saving), which this script
  # cannot make for you because it cannot tell whose edits they are, so a plain close may still refuse.
  unity command editor save_all --project-path "$PROJ" >/dev/null 2>&1
  CLOSE_OUTPUT=$(unity close "$PROJ" --timeout "$CLOSE_TIMEOUT_SECONDS" 2>&1)
  CLOSE_STATUS=$?
  # A refusal leaves the Editor running: report it at once. Any other outcome (a quit, or a close that timed out)
  # counts as stopped if the Editor's process is gone within EXIT_WAIT_SECONDS.
  if { [ "$CLOSE_STATUS" -eq "$CLOSE_REFUSED_EXIT_CODE" ] && alive "$PID"; } || ! wait_for_exit; then
    echo "REFUSED: Editor pid $PID was not stopped (unity close exited $CLOSE_STATUS) - Editor and lock left as they were:" >&2
    printf '%s\n' "$CLOSE_OUTPUT" >&2
    echo "Save the unsaved items listed above (or ask the user), then run this again; --discard throws them away." >&2
    exit 2
  fi
fi

# The lockfile is what actually blocks the Hub. Clear it only once the Editor is gone:
# deleting it under a live Editor lets the Hub open a second Editor on the same project.
rm -f "$PROJ/Temp/UnityLockfile" 2>/dev/null
echo "lock cleared - $PROJ can now be opened from the Unity Hub"
