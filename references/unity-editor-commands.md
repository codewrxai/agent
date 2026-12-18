## Unity Editor Commands — The Complete Live-Editor Manual

**IMPORTANT. THIS DOCUMENT IS THE COMMAND MANUAL FOR A LIVE UNITY EDITOR. READ IT TO THE END BEFORE DRIVING ONE.**

> *Portions adapted from Unity-Technologies/skills and the `com.unity.pipeline` package documentation,
> © 2026 Unity Technologies, used under the Unity Companion License. Facts restated; command tables
> generated from a live Editor's own catalog.*

This is the **"what can I call, and how"** manual for a running Unity Editor. It covers every command the
`com.unity.pipeline` package registers (**203 in 1.1.0**, each named `<group> <name>`, such as `editor status`),
the seventeen Babylon Toolkit commands in the `bt` group (`bt status`, `bt export_level`, …), and the two
code-execution paths (`script run`, `script eval`).

**What the Editor is for here.** Unity is the authoring tool for content that ships as glTF to BabylonJS
(`unity-exporter-cli.md`). It never builds a Unity player, and no Unity runtime code ships. So the commands
that matter are the authoring, baking, import, capture and export ones. Player-build and test commands are
listed for completeness only. Play Mode is only for a Unity-side look to compare against the browser.

| Read together with | For |
|---|---|
| `unity-exporter-cli.md` | Installing the three packages, the one-shot scaffold, getting a drivable Editor, the licence, exporting glTF, the dev server |
| `unity-authoring-recipes.md` | *How to author* each part of a level (materials, GI, probes, post-processing, terrain, physics, navmesh, animation) so it **exports correctly** |
| `unity-cli-reference.md` | The `unity` binary itself — editors, projects, templates, `build`, `test`, `doctor`, `vcs`, exit codes |

**Verified against** Unity 6000.7.1f1 (macOS arm64), Unity CLI **1.3.0**, `com.unity.pipeline` **1.1.0**. The CLI's
exit codes and `unity close` behaviour were re-checked on CLI **1.4.0**, 2026-12-17. The command names, parameters and the §11 catalog come from a live 1.1.0 Editor. Pipeline 1.0 moved every command into
a group (`run_script` → `script run`, `editor_status` → `editor status`) and spelled parameters in kebab-case
(`--dry-run`, `--project-path`, `--since-session`); an old flat name fails with *No command named …* and lists
the new one under *Related commands*.

---

## 0. The five rules

1. **A typed command beats code.** If a command exists for it, call the command — it is validated, undoable,
   sandboxed, and returns structured identities you can chain. Code (`script run` / `script eval`) is for what no
   command covers.
2. **Code goes in a file, run by `script run`.** `script eval` is for one-liners only. `script run` compiles a real
   `.cs` file — `using` directives, classes, LINQ, `async` — in memory with **no domain reload**.
3. **Discover, never guess.** The catalog changes between Pipeline versions. Before using a command you have not
   used in this session, confirm it: `unity command --query <word>` (§1).
4. **Many destructive and settings commands take `confirm=true` — not all do.** `asset set_import_settings`, `asset move`, `asset rename`, `gameobject delete` and `package resolve` apply immediately. Read the command's schema (`unity command --query <name> --detail full`) and dry-run with `--dry-run true` wherever it exists, always once before a settings or bake command.
5. **Branch on the exit code.** A command that succeeds exits 0 and prints its result on **stdout**; one that fails
   exits non-zero and prints `error: <message>` on **stderr** (CLI 1.3.0): **6** when the command or snippet ran and
   failed, **13** when the Editor rejected the call (no command by that name, a handle that does not resolve),
   **12** when no Editor answered, **14** on a timeout. CLI 1.4.0 adds **17** (`UNAVAILABLE`) when the Editor is
   busy: retry once it settles (1.3.0 answered 6 here). It adds **18** (`AWAITING_INPUT`) when the Editor waits on a
   person: a dialog or prompt. Report it to the user; retry only after they deal with it.

---

## 1. Calling a command

```bash
unity command <name> [--<param> <value> ...] [--project-path <proj>] [--timeout <s>] [--format json | --result-only]
```

| Flag | Use |
|---|---|
| `--project-path <p>` | Which Editor. **Always pass it** when more than one Editor is running — otherwise the CLI picks the Editor whose project contains your cwd, and fails with `AMBIGUOUS_EDITOR` (exit 6, candidates in `data.candidates`) on a tie. |
| `--timeout <s>` | Default **30 s**. Raise it for exports, bakes-with-`wait`, big `script run` builders. |
| `--format json` | The command's result as JSON on stdout (CLI 1.3.0 no longer wraps it in a `{ success, command, data }` envelope). A failure prints nothing on stdout and exits non-zero. |
| `--result-only` | The same result, pretty-printed. Handy for piping to `jq`/`python3`; do not combine with `--detach`. |
| `--detach` | Submit as a background job; prints a job id. Then `unity job wait <id> --timeout <seconds>` (without `--timeout` it waits forever) / `unity job status <id>` / `unity job cancel <id>`. |

**Parameter values.** Scalars are plain (`--count 8`, `--confirm true`). Objects and arrays are **JSON strings**
in single quotes: `--position '[0,5,0]'`, `--settings '{"bounces":3}'`, `--target '{"hierarchyPath":"/Ground"}'`.

**Reading results:**

```bash
unity command editor status --project-path "$PROJ" --format json \
  | python3 -c "import json,sys; d=json.load(sys.stdin); print(d['status'])" || echo "editor status failed"
```

`script eval` prints the snippet's return value itself. `script run` prints an object whose **`result`** is the
entry point's return value, beside `diagnostics` (compile errors) and timing fields.

### Discovery — the listing form

With **no command name**, `unity command` lists the catalog. These flags only mean *listing* when no name is
given; after a name they are forwarded to that command as parameters.

```bash
unity command --query bake --detail compact --project-path "$PROJ"        # substring on name/description/tag
unity command --tag baking/lighting --format json --project-path "$PROJ"  # a tag subtree
unity command --group-by group --detail compact --project-path "$PROJ"   # the whole map, by group (or tag)
unity command --detail full --limit 1000 --format json --project-path "$PROJ" > catalog.json   # every parameter schema
```

`unity commands --grep <term>` searches the CLI's own commands as well as the Editor's.

---

## 2. Handles — how commands name objects

Any parameter typed `ObjectRef` (`target`, `parent`, `prefab`, `material`, `asset`, `controller`, …) accepts
**one** of these forms. They are tried in order `globalId` → `path` → `guid` (+`fileId`) → `instanceId` →
`hierarchyPath`:

| Form | Example | Notes |
|---|---|---|
| Plain hierarchy path | `--target "/Directional Light"` | Leading `/`; resolves in loaded scenes |
| Plain asset path | `--material Materials/Stone.mat` | Has an extension → treated as an asset path; `Assets/` prefix optional |
| JSON handle | `--target '{"instanceId":568105584918845600}'` | Also `{"hierarchyPath":…}`, `{"path":…}`, `{"guid":…}`, `{"globalId":…}` |

**Every creating/mutating command returns an identity** (`instanceId`, `hierarchyPath`, `type`, `globalId`, and
for assets `assetPath` + `guid`). Feed it straight into the next call — that is how commands chain, and inside a
`job batch` it is how `$0.instanceId` references work (§6).

`scene get_hierarchy` returns every node's `instanceId` + `hierarchyPath`; `gameobject find` finds by
`name`/`tag`/`type`/`hierarchy-path`; `editor search` runs a Unity Search query (§9).

---

## 3. Safety conventions

| Convention | Rule |
|---|---|
| **`confirm` / `dry-run`** | Commands that declare `confirm` refuse without `--confirm true`; several destructive ones do not declare it (see §0 rule 4) — check the schema. `--dry-run true` validates and previews — it wins even if `confirm` is also set. Set-style commands report `{ applied[], unknown[] }`, so a dry run also catches misspelled keys. |
| **Authoring root** | Every path parameter resolves against the authoring root (default **`Assets`** — full access) and cannot escape it (`..` is rejected). `authoring get_root` / `authoring set_root --root Assets/AgentWork` narrows it to sandbox yourself. |
| **Undo** | Scene/object mutations (GameObjects, components, serialized fields, scene-side prefab ops) are one Undo step per command. **AssetDatabase writes, settings, packages, bakes, scene saves, and file writes are *not* undoable** — validate first. |
| **Play mode** | Scene-mutating commands are **blocked in Play mode**; read-only ones still work. `editor.playmode stop` first. |
| **Saving** | Commands mutate the *open* scene in memory. Nothing is on disk until `scene save` / `editor save_all`. Those save **scenes only**: an open Prefab Stage stays unsaved (`editor save_all` exits 0 and leaves it dirty). When the Prefab Stage edits are yours, save them with `unity command script eval 'var stage = UnityEditor.SceneManagement.PrefabStageUtility.GetCurrentPrefabStage(); UnityEditor.PrefabUtility.SaveAsPrefabAsset(stage.prefabContentsRoot, stage.assetPath); stage.ClearDirtiness(); return stage.scene.isDirty;' --project-path "$PROJ"` (prints `false` when saved; with no Prefab Stage open it fails harmlessly). When they are not yours, ask the user to save the prefab in Unity. The exporter and every later session read **disk** — always save before exporting. |

---

## 4. Asynchronous operations — trigger, then poll

Long operations return immediately and are finished by the Editor's update loop. **Never** busy-wait inside
`script eval`/`script run` for them — that blocks the loop that completes them. Trigger, then poll the matching
status command from the shell.

| Trigger | Poll until | Notes |
|---|---|---|
| `lighting bake` | `lighting bake_status` → `completed` | `lighting cancel_bake`; `lighting clear_bake --confirm true` |
| `navmesh bake` (legacy) / `navmesh bake_surfaces` (AI Navigation) | `navmesh bake_status` → `completed` | **Unity-side only.** The export carries the toolkit's Recast bake (`UniRcNavMeshSurface`, `unity-authoring-recipes.md` §12), not these. `navmesh bake_surfaces` returns `package_not_found` without `com.unity.ai.navigation` |
| `occlusion bake` | `occlusion bake_status` → `completed` | |
| `package add` / `package remove` / `package resolve` | `package status` → `completed` / `failed` | then `script recompile_status` (a domain reload follows) |
| `script recompile` | `script recompile_status` → `completed` or `up_to_date` | or the one-shot CLI verb `unity recompile` (`unity-cli-reference.md` §7.1) |
| `build run` | `build status` → `completed` | needs `--confirm true`; one build at a time |
| `build.target switch` | `build.target switch_status` | full reimport + domain reload |
| `test run --async-tests true` | `test status` | `test cancel` |
| `diagnostics run_audit` | `diagnostics audit_status` | needs Project Auditor + `com.unity.project-auditor-rules` |
| `job wait --async true` | `job wait_status` | `job wait_cancel` |

**Match status words unquoted.** Older Pipeline packages printed some status results (`lighting bake_status`,
`package status`, …) as a **JSON-encoded string** (`"{\"status\":\"completed\"}"`), where `grep '"completed"'`
never matches; 1.1.0 prints plain JSON. Match `completed` / `failed` unquoted, with a bounded
[`wait.mjs`](https://raw.githubusercontent.com/codewrxai/agent/main/references/scripts/wait.mjs) `cmd` wait (below),
which re-runs the status command from Node — never a shell `sleep` loop and never an unbounded `until`.

**A domain reload takes the Pipeline server down for ~15–25 s.** Every poll must treat *cannot connect* as
*not yet*, never as failure — the `2>/dev/null` inside the polled command makes such a run print nothing. The wait
exits 0 on `completed`, and 1 on `failed`, on `idle` after it was running (stopped without completing), or after
15 min:

```bash
WAIT="https://raw.githubusercontent.com/codewrxai/agent/main/references/scripts/wait.mjs"   # waits without a shell sleep
node "$WAIT" cmd "unity command lighting bake_status --project-path \"$PROJ\" --result-only 2>/dev/null" \
  --match completed --fail failed --running 'baking|running|in_progress' --stopped idle --interval 5 --timeout 900 || exit 1
```

---

## 5. Code execution — pick the right tool

| You need to… | Use | Why |
|---|---|---|
| Do something a command covers | **the command** | Typed, undoable, sandboxed, chainable |
| Build many objects, wire fields, generate content, anything multi-statement | **`script run`** | Real C# file, `using` allowed, in-memory compile (~0.1–0.3 s warm), no domain reload, `file:line` errors |
| Read one value / call one API | **`script eval '<code>'`** | One-liner, no file |
| Run a snippet you already have as a file | `script eval --file <path>` | Same compiler and rules as inline code — a script, not a class file |
| Add a **persistent** type (a `MonoBehaviour`, an `EditorScriptComponent`) | write the `.cs` under `Assets/`, then `script recompile` | Only a compiled project type can be attached as a component |

### 5.1 `script run` — the builder pattern (verified)

Put the code in a `.cs` file **outside `Assets/`** (writing it then triggers no import and no reload) and call a
`static` entry point:

```bash
mkdir -p "$PROJ/AgentScripts"
cat > "$PROJ/AgentScripts/Probe.cs" <<'CS'
using UnityEngine;
using UnityEditor;
using System.Linq;

public static class Probe
{
    public static string Info(string label, int n)
    {
        var scene = UnityEditor.SceneManagement.EditorSceneManager.GetActiveScene();
        var roots = scene.GetRootGameObjects().Select(g => g.name).Take(n);
        return label + " unity=" + Application.unityVersion + " scene=" + scene.path
             + " roots=" + string.Join(",", roots);
    }
}
CS
unity command script run --file AgentScripts/Probe.cs --entry Probe.Info --args '["hello",3]' \
  --project-path "$PROJ" --format json
# .result -> "hello unity=6000.5.10f1 scene=Assets/Scenes/SampleScene.unity roots=..."
```

| Parameter | Meaning |
|---|---|
| `--file` | Relative paths resolve against the **project root** (the folder holding `Assets/`). Absolute paths work too. |
| `--entry` | `Namespace.Type.Method`, `Type.Method`, or a bare method name. Default: the single public static method, else `Main`. |
| `--args` | JSON array coerced to the method's parameter types — primitives, enum names, `string[]`, and an `ObjectRef` handle for any `UnityEngine.Object` parameter. |
| `--dry-run true` | Compile only; returns `diagnostics`, loads and runs nothing. Use it to check a builder before running it. |
| `--timeout` | Seconds, default 60. Bounds the whole run, including how long an `async Task<T>` entry is awaited. |
| `--pdb true` | Map exception stack traces to `file:line` precisely. |
| `--defines` | Extra `#if` symbols appended to the project's defines. |

Compile errors come back as full Roslyn diagnostics with line/column and execute nothing; runtime exceptions come
back with a stack trace mapped to your file's lines. Both exit **6** (CLI 1.3.0, verified): a compile error still
prints the result object on stdout — `result: null` and a `diagnostics[]` list (`severity`, `id`, `line`, `column`,
`message`, `source`) — and lists the errors on stderr; an exception prints nothing on stdout and
`error: The entry point threw <Type>: <message>` plus the trace on stderr.

**Namespaces trip builders.** The Babylon Toolkit's `UnityTools` and `WebServer` live in the **`System`**
namespace and `ToolkitManager` in **`UnityEngine`**; `CanvasToolsInfo` and `EditorBuildType` are global. A builder
that calls `UnityTools.*` needs `using System;` (CS0103 otherwise). `async Task<T>` entries are awaited without blocking the
Editor loop, so `await Task.Yield()` / `Task.Delay` work.

**Builder rules:**
- Prefer **one builder entry per job** over many tiny runs — each run keeps one small assembly loaded for the
  session (same as `script eval`).
- A builder is still arbitrary code: it runs with the Editor's full rights, bypasses the authoring-root sandbox,
  and (unless you use `Undo` APIs yourself) is **not** undoable. Save the scene only when the build succeeded.
- Keep builders in `AgentScripts/` — they are a reproducible record of how a level was made, for the user to commit.

### 5.2 `script eval` — one-liners

```bash
unity command script eval 'return UnityEngine.Application.unityVersion;' --project-path "$PROJ" --format json
```

The snippet is compiled with Roslyn **script mode** (Pipeline 1.1.0, verified on Unity 6000.7.1f1):

| Rule | Detail |
|---|---|
| **`using` directives go first** — inline *and* `--file` | `using System.Linq; return new[]{3,1,2}.OrderBy(x => x).First();` works. `--auto-import true` adds the `using` for a type it cannot find and prints a warning naming it. (Pipeline 0.x compiled a method body and rejected `using`.) |
| **`UnityEngine` and `UnityEditor` are imported** | `Application.unityVersion`, `AssetDatabase.…` work bare. Bare `Object` is ambiguous with `System.Object` — write `UnityEngine.Object` |
| **Extension methods need their `using`** | `OrderBy`/`First` need `using System.Linq;` (or `--auto-import true`) |
| **`--internals true`** (Editor only) | Compiles where Unity's modules grant internal access, so internal APIs are callable |
| **Prefer non-obsolete APIs** — `FindAnyObjectByType<T>()`, `FindObjectsByType<T>(FindObjectsInactive.Include, FindObjectsSortMode.None)`, `Rigidbody.linearVelocity` | Pipeline 0.5.0 compiled with warnings-as-errors, so obsolete calls and unreachable code failed there; later versions accept them. Current names work everywhere |
| **`return` a string** rather than `Debug.Log` | The CLI prints the returned value |
| **Fresh scope per call** | Nothing you declared survives to the next call |

A C# exception or compile error exits non-zero with the message on stderr. `script eval --file` resolves a
relative path against the project root (the folder holding `Assets/`); an absolute path works too.

**`script eval` is for quick calls.** Its `--timeout` is in seconds (default 30; Pipeline 0.x used milliseconds
and cut a main-thread call off at 5 s). Anything slower or bigger (a bake, a big import, a builder) goes through
`script run` with a matching `--timeout`.

**Undo from code.** `Undo.RecordObject` alone registers nothing useful when called from `script eval`. For an undoable
change: `UnityEditor.Undo.IncrementCurrentGroup()` → `Undo.SetCurrentGroupName("…")` →
`Undo.RegisterCompleteObjectUndo(obj, "…")` → mutate → `UnityEditor.EditorUtility.SetDirty(obj)` →
`Undo.FlushUndoRecordObjects()` → `Undo.CollapseUndoOperations(group)`. Easier: use a typed command.

**AssetDatabase searches from code** must be scoped: `UnityEditor.AssetDatabase.FindAssets("t:Material", new[]{"Assets"})`
— unscoped, it also returns every package's assets.

---

## 6. `job batch` — many commands, one request, one Undo step

`job batch` runs up to 200 commands in one main-thread turn. Later operations reference earlier results with
`"$<id-or-index>.<jsonPath>"`. With `transactional` (the default) the whole batch is **one Undo step** and
**rolls back completely** if any operation fails.

```bash
unity command job batch --project-path "$PROJ" --format json --operations '[
  {"id":"ball","command":"gameobject create","params":{"name":"Ball","primitive":"sphere"}},
  {"command":"component add","params":{"target":"$ball.instanceId","type":"Rigidbody"}},
  {"command":"gameobject set_transform","params":{"target":"$ball.instanceId","position":[0,5,0]}}
]'
unity command scene save --project-path "$PROJ"      # standalone — see restrictions below
```

| Option | Default | Meaning |
|---|---|---|
| `transactional` | `true` | One Undo step + full rollback on failure |
| `on-error` | `abort` | `continue` runs every op and collects errors (forces `transactional=false`) |
| `dry-run` | `false` | Validates commands, parameters and `$` references without mutating — **run it first** |
| `timeout` | 60 (seconds) | Remaining ops are skipped (and a transactional batch rolls back) when it is about to run out |

**Transactional restrictions (verified):** anything that writes outside the Undo system is rejected with
`not_batchable_transactional` — asset and file writes, prefab **asset** writes, `scene save`/`editor save_all`, build
list, every `settings.* set` and `*set_settings`, animation/timeline asset edits, `material set_properties`, and every bake. Run those
standalone, or in a batch with `"transactional": false`. Since 1.1.0 a transactional batch also refuses any
command that is neither read-only nor declared `Revertible` — third-party commands included.

**Never batchable:** `scene open`, `scene create` (they wipe the Undo stack), `script eval`, `script run`,
nested `job batch`, `editor invoke_menu`, synchronous `job wait`, `build run`, `build.target switch`, the `package`
commands, `editor.playmode start` / `stop` / `pause`, `script recompile`, `test run`, `test list`.

References are **backward-only** and **whole-value** (the entire string must be the reference); `"$$"` escapes a
literal `$`. Results over 16 KiB are truncated in the echo (the reference still sees the full value); use
`result-fields` to project large results.

---

## 7. `job wait` — wait on the Editor, not in a shell loop

`job wait` evaluates a condition on the Editor's own frame loop and can **capture a screenshot in the same frame
it becomes true**:

```bash
# async (the default choice): returns a wait id immediately; other commands keep working
unity command job wait --project-path "$PROJ" --async true --timeout 300 \
  --condition '{"member":"MatchManager.Instance.State","op":"equals","value":"Ended"}' \
  --on-met '{"capture":{"view":"game","source":"screen","output-path":"Screenshots/victory.png"}}'
unity command job wait_status --wait-id <id> --project-path "$PROJ"
```

| Field | Values |
|---|---|
| `condition.member` | Dotted path to a **public** field/property — static, or on `target` (a handle) or `find-type` (a type whose instance is found) |
| `condition.op` | `equals`, `notEquals`, `greaterThan`, `lessThan`, `contains`, `changed` |
| `--timeout` | Seconds, default 30, clamped to 0–600 |
| `--tolerate-missing` | `true` retries while the type/object does not exist yet (spawn waits) |
| `--on-met` | `{ capture: {view, source, output-path, width, height, include-image}, pause: true }` |

**Use sync only when** the wait is short (< 30 s) **and** needs no further command from you — a sync wait blocks
the command queue, so a condition that depends on your next command deadlocks until timeout. A domain reload or
exiting play mode resolves every wait as `interrupted`.

---

## 8. Seeing, reading, compiling, testing

### 8.1 Seeing the Editor

| Command | Captures | Use |
|---|---|---|
| `capture game_view --output-path <png> --width --height` | What the Game window shows (`--source screen`, the default — includes Screen-Space-Overlay UI in Play Mode, and works in batch mode) or one camera (`--source camera --camera <name>`) | Checking what the player sees |
| `capture scene_view --output-path <png>` | The active Scene View camera | Checking layout from the editing camera |

`--output-path` takes an absolute path, or one relative to the **project root** (`Screenshots/x.png`, outside
`Assets/`, so nothing is imported) and returns `savedPath` without the image (add
`--include-inline-image true` for both). Without it, `capture` commands return the PNG **inline** in `base64`
(Pipeline 0.x had a separate `screenshot` command for file output; 1.x folds it into `capture`):

```bash
unity command capture game_view --output-path "$PWD/qa/game.png" --project-path "$PROJ" --result-only   # verified, 1.1.0
unity command capture game_view --camera "Main Camera" --width 1920 --height 1080 \
  --project-path "$PROJ" --result-only | jq -r .base64 | base64 -d > "$PWD/qa/main.png"   # verified
```

Hand-rolled `Camera.Render()` into a `RenderTexture` from `script eval` wrote an all-black frame under URP in a
batch Editor — use `capture game_view`. Then open the file and look at it.

> **Unity-side captures work in a `-batchmode` Editor once the GPU Resident Drawer is off.** With it on, camera
> renders showed **only the skybox** — no scene geometry, with `capture game_view` and a manual
> `Camera.Render` alike. The Editor log showed `QueryRendererInstancesJob` exceptions: a failed drawer
> registration takes the renderers off the normal draw path, and they stay invisible until the scene reloads.
> Turn it off with `unity command script eval 'return RenderPathTools.DisableResidentDrawerReport();'` (toolkit 9.25+,
> dialog-free; it also reloads the open scenes) — **save first** (`unity command editor save_all`), or unsaved edits
> are lost to the reload. The `unity-exporter-cli.md` §4B bootstrap does this (with `DisableResidentDrawer(false)`, which does not reload). *Verified: Unity 6000.5.10f1,
> Metal, URP — a batch-mode `capture game_view` then rendered the full lit scene.* Always also judge the
> **exported** level in the browser at milestones — that is the result that ships. `--max-resolution` caps the inline image only. For
multi-angle shots, move the Scene View camera (`SceneView.lastActiveSceneView.pivot/rotation/size`) from
`script run`, then capture.


### 8.2 Reading the Editor

| Command | Returns |
|---|---|
| `editor status` | `status` — `ready`, `settling` (cold import/compile still running: wait), or **`blocked_by_dialog`** with a `dialog` payload (title, buttons) — plus `compiling`, `domainReloadInProgress`, `playMode`, version. A modal dialog blocks every main-thread command: stop retrying, and avoid the code path that opened it (`Automate` exports, no `editor invoke_menu`). Report the dialog's title and buttons to the user and wait. Since CLI 1.4.0 a plain `unity close` refuses while the Editor cannot answer (exit 6, or 18), and `--force` implies `--discard`. So run `unity close <project> --force` only after the user agrees that every unsaved scene and Prefab Stage edit may be lost (it discards them). Headless Editors cancel dialogs instead. |
| `console get --tail 50 --level warn` | Captured console entries plus a `cursor` + `session`. Follow with `--since <cursor> --since-session <session>`; a stale pair returns the tail with `reset=true`. |
| `console status` | Cheap: `groundTruth.compilationFailed`, `compiling`, console error/warning counts. Poll this while a compile runs. |
| `console clear` | Clears buffer + Console (sticky compile errors stay until the next compile) |
| `diagnostics get_performance` | Render, memory, frame timing |
| `scene list_open`, `scene get_hierarchy`, `gameobject get_selection` | Scene state |

The Editor log file is still the ground truth for export and TypeScript errors (`grep -E "error TS|Failed to
build" <logFile>`) — see `unity-exporter-cli.md` §15.

### 8.3 Keep an unfocused Editor responsive

A GUI Editor that is not the foreground app ticks slowly, so compiles, tests and async commands crawl.
In copilot mode, once per session:

```bash
unity command editor set_auto_tick --enabled true --project-path "$PROJ"     # ~60 Hz forced tick; survives domain reloads
```

`--interval-ms 0` pegs a CPU core — use it only with `--persist false`. Headless (`-batchmode`) Editors do not
need it.

### 8.4 Compile and test loop

```bash
unity recompile --project-path "$PROJ" --format json   # CLI verb (beta.11+): exit 0 ok, 6 compile errors, 7 no Editor reachable
                                                       # prints file:line:col diagnostics; --strict fails on warnings
# or, command form:  unity command script recompile  ->  poll  unity command script recompile_status
```

`script create` → `script recompile` → poll → `script attach` is the path for a **persistent** component type. For
anything that must reach BabylonJS, that type is an **`EditorScriptComponent`** paired with a TypeScript class
(`unity-exporter-cli.md` §8.2) — `script create`'s default `MonoBehaviour` base is Unity-only and never exports.
`script attach` on a not-yet-compiled type returns a *recoverable* error — recompile and retry.

Unity tests (`test list` / `test run`) exist for Editor tooling; exported content is verified in the browser
(`unity-authoring-recipes.md` §21).

---

## 9. Packages, search, menus

```bash
unity command package add --name com.unity.ai.navigation --dry-run true --project-path "$PROJ"   # preview
unity command package add --name com.unity.ai.navigation --confirm true --project-path "$PROJ"   # async
WAIT="https://raw.githubusercontent.com/codewrxai/agent/main/references/scripts/wait.mjs"   # waits without a shell sleep
node "$WAIT" cmd "unity command package status --project-path \"$PROJ\" --result-only 2>/dev/null" \
  --match completed --fail failed --running 'baking|running|in_progress' --stopped idle --interval 5 --timeout 900 || exit 1
unity command package list --project-path "$PROJ" --format json          # installed (default) | available | all
unity command package search --query com.unity.timeline --project-path "$PROJ"
```

`--name` takes `name`, `name@version`, a **git URL**, or `file:<path>` (Pipeline 0.x called it `--identifier`) — so the two Babylon Toolkit git
packages install the same way (`unity-exporter-cli.md` §4.1). Add packages **one at a time**; a second
operation while one is running returns `busy`. `--wait true` blocks until the operation finishes instead of polling.

**Unity Search** (`editor search --query … --limit`) takes Unity Search syntax: `t:Material`, `t:[Texture2D,Material]`,
`t:Light`, `dir:Levels`, `l:<label>`, `p: <text>` (project), `h: <name>` (hierarchy), `ref=<asset>` and
`ref={t:texture}` (what references what). Results carry `path` and a `globalId` handle.

**`editor invoke_menu --path "Assets/Reimport All"`** runs any menu item (omit `--path` to list them). Menu items can open
modal dialogs that wedge a GUI Editor — prefer a command or code.

---

## 10. The Babylon Toolkit commands (`bt` group)

Shipped in `com.babylontoolkit.editor` (`Editor/CLI/`), registered only when `com.unity.pipeline` **1.0+** is
present. Call them as `unity command bt <name>`; list them with `unity command --query bt --project-path "$PROJ"`.
Toolkit builds made for Pipeline 0.x named them `bt_<name>` (`unity command bt_status`). Their parameters keep
their camelCase names (`--geometryOnly`, `--compileScripts`). Full behaviour: `unity-exporter-cli.md` §11.

| Command | Parameters | Does |
|---|---|---|
| `bt status` | — | Exporter readiness and output paths: toolkit version, active scene, `pro`, export root, formats, compiling/baking, dev server |
| `bt license` | `refresh`=false | Pro Tools licence and its source; `--refresh true` re-checks the codewrx API key |
| `bt automation` | `grant` | Enable App Builder automation mode with a signed grant, or report it |
| `bt refresh` | `force`=false | `AssetDatabase.Refresh` so rebuilt toolkit libraries reload |
| `bt export_level` | `scene`, `filename`, `folder`, `geometryOnly`=**true**, `compileScripts`=**true**, `save`=false, `additive` | Export the active (or named — **asset path**, e.g. `Assets/Scenes/Level01.unity`) scene as a game level. `geometryOnly=true` skips the web project; `compileScripts=true` still compiles `Assets/**/*.ts` into the bundle (generated Shader Graph classes must be in it). `save=true` saves dirty open scenes before opening `scene`; `additive` opens more scenes after it |
| `bt export_prefab` | `paths` (comma-separated: bare name = scene root, `A/B` = exact path from a root, inactive included), `filename`, `folder`, `metadata`=true | Export the named transforms (no `paths`: the selection) as an asset container (no scene metadata). Duplicates export once; a missing, ambiguous or malformed entry fails before anything is written, and the error lists every bad entry with its candidates (all matches, or the nested paths of a name that is not a root) |
| `bt export_animation` | `path` (resolved like one `bt export_prefab` entry), `filename`, `folder` | Export one animated transform as a `.glb` |
| `bt bake_timelines` | `scene`, `force`=false | Bake (or load from cache) every PlayableDirector Timeline in the open (or named) scene; returns the bake report |
| `bt build_project` | — | Full `EditorBuildType.Automate` build: scene + TypeScript bundle + web project |
| `bt build_game_assets` | `only` | Start building every game asset in `Assets/[Config]/assets.json`; poll `bt build_game_assets_status` |
| `bt build_content_manifest` | `folder`, `check`=false | Write `scenes/content-manifest.json` for the export folder as it stands; `--check true` compares instead |
| `bt deploy_targets` | — | The Amazon S3 targets in `Assets/[Config]/deploy.json` (secrets shown only as set / not set) |
| `bt deploy` | `target`, `confirm`=false, `always`=false | Deploy the export folder: a dry run unless `--confirm true`; returns at once — poll `bt deploy_status` |
| `bt devserver_start` | `port`=0 (keep current), `auto`=false | Start the toolkit dev web server |
| `bt devserver_status` | — | Server state, root, ports |

Run `unity command --query bt --detail full --project-path "$PROJ"` for the exact parameters of each.

---

## 11. Full command catalog (generated)

Generated from `unity command --detail full --format json` on `com.unity.pipeline` **1.1.0** (Unity CLI 1.3.0,
Unity 6000.7.1f1): every command of the Pipeline package itself, grouped by its first tag. Descriptions are the
command's own, shortened past 220 characters. For complete parameter descriptions and types, run
`unity command --query <name> --detail full --format json`. The `runtime` commands drive the running application —
Play Mode in the Editor, or a development **Player** reached with `--runtime`.

**Regenerate** this section whenever `unity pipeline editors` reports a new `pipelineVersion`:
`unity command --detail full --limit 1000 --format json > catalog.json`, then rebuild the tables from
`commands[]` (`command`, `tags[0]`, `parameters[].name/required/defaultValue`, `description`). A command that
disappears in a new version must be removed here, not left as a phantom.

### GameObjects & components

| Command | Parameters (`*` required, `=default`) | What it does |
|---|---|---|
| `component add` | `target`\*, `type`\* | Add a component (by type name) to a GameObject. |
| `component get_properties` | `target`\*, `type` | Get a component's serialized properties as a JSON map. Address the component by handle, or by GameObject handle + type. |
| `component remove` | `target`\*, `type` | Remove a component from a GameObject. Provide either a component handle (target) or a GameObject handle (target) plus a type name. |
| `component set_properties` | `target`\*, `properties`\*, `type` | Set serialized properties on a component (one Undo step). 'properties' maps property name -> value; object references accept an ObjectRef handle. A component on a prefab asset is saved to the prefab file; Ctrl+Z reverts… |
| `gameobject create` | `name`, `primitive`, `parent` | Create an empty GameObject or a built-in primitive (cube/sphere/capsule/cylinder/plane/quad) in the active scene. |
| `gameobject create_many` | `name`, `primitive`, `parent`, `count`=1, `positions`, `rotations`, `scales` | Batch-create N empty GameObjects or primitives in one call. Optional positions/rotations/scales are arrays of [x,y,z] (length must equal count). Returns the created identities. |
| `gameobject delete` | `target`\* | Delete a GameObject from the scene (reversible via Undo). |
| `gameobject find` | `name`, `tag`, `type`, `hierarchy-path`, `include-inactive`=true | Find GameObjects in loaded scenes by name, tag, component type, and/or hierarchy path (filters are combined). Returns structured identities. |
| `gameobject rename` | `target`\*, `name`\* | Rename a GameObject. A GameObject in a prefab asset is saved to the prefab file; Ctrl+Z reverts it in memory, not the saved file. |
| `gameobject set_active` | `target`\*, `active`\* | Set a GameObject's active self-state (activeSelf). A GameObject in a prefab asset is saved to the prefab file; Ctrl+Z reverts it in memory, not the saved file. |
| `gameobject set_layer` | `target`\*, `layer`\* | Set a GameObject's layer by name or numeric index (0-31). A GameObject in a prefab asset is saved to the prefab file; Ctrl+Z reverts it in memory, not the saved file. |
| `gameobject set_parent` | `target`\*, `parent`, `world-position-stays`=true | Reparent a GameObject under a new parent, or detach it to scene root when no parent is given. |
| `gameobject set_tag` | `target`\*, `tag`\* | Set a GameObject's tag (the tag must already exist in the project). A GameObject in a prefab asset is saved to the prefab file; Ctrl+Z reverts it in memory, not the saved file. |
| `gameobject set_transform` | `target`\*, `position`, `rotation`, `scale` | Set a GameObject's local position/rotation(euler)/scale. Omitted channels are left unchanged. A GameObject in a prefab asset is saved to the prefab file; Ctrl+Z reverts it in memory, not the saved file. |

### Scenes & build list

| Command | Parameters (`*` required, `=default`) | What it does |
|---|---|---|
| `editor save_all` | — | Save all open scenes that have unsaved changes. |
| `scene add_to_build` | `path`\*, `enabled`=true | Add a scene to the Build Settings scene list (idempotent). Optionally enable it. |
| `scene create` | `path`\*, `additive`=false, `template`="empty", `confirm`=false, `dry-run`=false, `save`=false, `discard`=false | Create a new scene and save it to the given path under the authoring root. |
| `scene get_hierarchy` | `path`, `root`, `depth`, `include-components`=true | Return the GameObject tree of an open scene (or the active scene), or of one GameObject in a scene or prefab asset. Each node carries instanceId + hierarchyPath usable by GameObject commands. |
| `scene list_open` | — | List all currently open scenes with their load/active/dirty state. |
| `scene open` | `path`\*, `additive`=false, `save`=false, `discard`=false | Open an existing scene from the given path. |
| `scene remove_from_build` | `path`\* | Remove a scene from the Build Settings scene list (idempotent). |
| `scene save` | `path` | Save an open scene. Saves the active scene when no path is given. |
| `scene set_active` | `path`\* | Set which open scene is the active scene (new objects are created in the active scene). |

### Prefabs

| Command | Parameters (`*` required, `=default`) | What it does |
|---|---|---|
| `prefab apply_overrides` | `instance`\* | Apply a prefab instance's overrides back to its source prefab asset. |
| `prefab create` | `source`\*, `path`\* | Save a GameObject as a prefab asset at a project path; the source becomes a connected instance. |
| `prefab create_variant` | `base`\*, `path`\* | Create a prefab variant asset that inherits from a base prefab. |
| `prefab instantiate` | `prefab`\*, `scene-path`, `name` | Instantiate a prefab asset into a loaded scene and return the created instance. |
| `prefab revert_overrides` | `instance`\* | Revert a prefab instance's overrides so it matches its source prefab asset. |
| `prefab save_contents` | `prefab`\*, `rename-child`, `new-name`, `set-active-child`, `active`=true | Open a prefab asset in an isolated prefab stage, apply a declarative edit, and save it back (nested-prefab safe). |
| `prefab unpack` | `instance`\*, `completely`=false | Unpack a prefab instance into plain GameObjects (outermost level or completely). |

### Assets, import settings & text files

| Command | Parameters (`*` required, `=default`) | What it does |
|---|---|---|
| `asset copy` | `asset`\*, `destination`\*, `confirm`=false, `dry-run`=false | Copy an asset to a new path under the authoring root. The copy gets a fresh GUID. |
| `asset create` | `path`\*, `type`\*, `shader`, `confirm`=false, `dry-run`=false | Create a new ScriptableObject (or other UnityEngine.Object) asset of the given type at a path under the authoring root. |
| `asset create_folder` | `path`\* | Create a folder under the authoring root (creates intermediate folders). |
| `asset delete` | `asset`\*, `confirm`=false, `dry-run`=false | Delete an asset from the project. Destructive: requires confirm=true. |
| `asset find` | `type`, `name`, `label`, `search-in`, `limit`=200 | Find assets by type and/or name and/or label, returning their path, GUID and type. At least one filter is required. |
| `asset get_import_settings` | `asset`\*, `platform`="Default", `importer-type` | Read an asset's import settings, structured by importer type (texture/model/audio), including the default-platform fields and (for textures/audio) one platform override block. |
| `asset import` | `source`\*, `path`\*, `confirm`=false, `dry-run`=false | Import an external file (e.g. a texture, model, audio clip) into the project by copying it to a path under the authoring root, then importing it. |
| `asset move` | `asset`\*, `destination`\*, `dry-run`=false | Move (or rename via a new path) an asset to a new location under the authoring root. Preserves the asset's GUID. |
| `asset read_text` | `path`\*, `max-bytes`=1048576 | Read a UTF-8 text file under the authoring root and return its contents. |
| `asset refresh` | — | Import changes made to project files on disk (AssetDatabase.Refresh). If scripts changed, a compile starts; poll script recompile_status for it. |
| `asset rename` | `asset`\*, `new-name`\*, `dry-run`=false | Rename an asset in place (keeps it in the same folder, keeps its GUID). |
| `asset set_import_settings` | `asset`\*, `settings`\*, `platform`="Default", `dry-run`=false | Set import settings on an asset's AssetImporter (default platform top-level properties, or a texture/audio per-platform override) and re-import it. |
| `asset write_text` | `path`\*, `contents`\*, `confirm`=false, `dry-run`=false | Write UTF-8 text to a file under the authoring root, then import it. Overwriting an existing file requires confirm=true. |
| `editor save_project` | — | Save every asset and project setting that has unsaved changes, like File > Save Project. This also writes unsaved changes the caller didn't make. Scenes are not saved: use editor save_all. |

### Materials & shaders

| Command | Parameters (`*` required, `=default`) | What it does |
|---|---|---|
| `material get_properties` | `material`\* | Read a material's shader, render queue, enabled keywords, and all shader properties with their current values (Color as [r,g,b,a], Vector as [x,y,z,w], Texture as an object reference). |
| `material get_shader_properties` | `shader`, `material` | Introspect a shader's declared property list (name, description, type Color\|Vector\|Float\|Range\|TexEnv\|Int, range, textureDimension, flags). Provide 'shader' (by name) OR 'material' (read the shader off that materia… |
| `material list_shaders` | `filter`, `include-builtin`=true, `limit`=200 | Discover available shaders so an agent can pick a valid name for material set_properties / asset create. Returns [{ name, assetPath\|null, isBuiltin, isSupported }]. |
| `material set_properties` | `material`\*, `shader`, `properties`, `render-queue`, `enable-keywords`, `disable-keywords`, `confirm`=false, `dry-run`=false | Set shader properties on a material (Float/Range/Int=number; Color=[r,g,b,a] or "#RRGGBBAA" hex; Vector=[x,y,z,w]; Texture=an object reference or null to clear), optionally reassign the shader, set the render queue, and… |

### Animation — clips, Animator controllers, Timeline

| Command | Parameters (`*` required, `=default`) | What it does |
|---|---|---|
| `animation.animator add_layer` | `controller`\*, `name`\*, `weight`=1, `blending-mode`="Override", `dry-run`=false | Add a layer to an AnimatorController. |
| `animation.animator add_parameter` | `controller`\*, `name`\*, `type`\*, `default-value`, `dry-run`=false | Add a parameter (Float \| Int \| Bool \| Trigger) to an AnimatorController. A duplicate name fails. |
| `animation.animator add_state` | `controller`\*, `layer`, `name`\*, `motion`, `is-default`=false, `position`, `dry-run`=false | Add a state to a layer, optionally with a motion (AnimationClip or BlendTree) and as the layer default. A layer that doesn't exist fails with not-found. |
| `animation.animator add_transition` | `controller`\*, `layer`, `from-state`\*, `to-state`\*, `conditions`, `has-exit-time`=false, `exit-time`=0, `duration`=0.25, `has-fixed-duration`=true, `dry-run`=false | Add a transition between two states (or from AnyState/Entry, to Exit) on a layer, with optional conditions. Validates that the states exist and each condition's parameter exists and its mode matches the parameter type. |
| `animation.animator create_controller` | `path`\*, `confirm`=false, `dry-run`=false | Create an .controller AnimatorController asset (with a default Base Layer) under the authoring root. |
| `animation.animator get_controller` | `controller`\* | Read an AnimatorController's full structure: parameters, layers, states (with motion / default), and transitions (with conditions). |
| `animation.clip create` | `path`\*, `frame-rate`=60, `loop`=false, `confirm`=false, `dry-run`=false | Create an empty .anim AnimationClip asset under the authoring root, with an optional frame rate and loop flag. |
| `animation.clip get` | `clip`\*, `include-keys`=false | Read an AnimationClip's metadata and all float curve bindings (optionally with keyframes). |
| `animation.clip remove_curve` | `clip`\*, `path`="", `type`\*, `property`\*, `confirm`=false, `dry-run`=false | Remove a float curve binding from an AnimationClip (SetEditorCurve(clip, binding, null)). Destructive: requires confirm=true. |
| `animation.clip set_curve` | `clip`\*, `path`="", `type`\*, `property`\*, `keys`\*, `dry-run`=false | Add or replace a single float curve binding on an AnimationClip (via AnimationUtility.SetEditorCurve). Replacing an existing binding overwrites it rather than duplicating. |
| `animation.timeline add_clip` | `timeline`\*, `track`\*, `start`\*, `duration`\*, `asset`, `dry-run`=false | Add a clip to a named track on a TimelineAsset. For Animation tracks pass an AnimationClip asset; for Audio tracks an AudioClip. Requires the com.unity.timeline package. |
| `animation.timeline add_track` | `timeline`\*, `track-type`\*, `name`, `parent-track`, `dry-run`=false | Add a track (Animation \| Audio \| Activation \| Control \| Playable \| Signal \| Marker) to a TimelineAsset, optionally nested under a parent group/track. Requires the com.unity.timeline package. |
| `animation.timeline create` | `path`\*, `frame-rate`=60, `confirm`=false, `dry-run`=false | Create a .playable TimelineAsset under the authoring root (optional frame rate). Requires the com.unity.timeline package. |
| `animation.timeline get` | `timeline`\* | Read a TimelineAsset's structure: frame rate, duration, and its tracks with their clips. Requires the com.unity.timeline package. |

### Baking — lighting, NavMesh, occlusion

| Command | Parameters (`*` required, `=default`) | What it does |
|---|---|---|
| `lighting bake` | `confirm`=false, `dry-run`=false | Trigger an async lightmap bake of the open scene(s) via Lightmapping.BakeAsync(). Returns immediately; poll lighting bake_status until completed. |
| `lighting bake_status` | — | Get the status of the last lighting bake: idle \| baking \| completed. |
| `lighting cancel_bake` | — | Cancel an in-progress lighting bake (Lightmapping.Cancel()). |
| `lighting clear_bake` | `confirm`=false, `include-disk-cache`=false, `dry-run`=false | Clear baked lightmap data for the open scene(s). Destructive: requires confirm=true. |
| `lighting get_settings` | — | Read the active LightingSettings (lightmapper, bounces, resolution, directional mode, AO, etc.). |
| `lighting set_settings` | `settings`\*, `dry-run`=false | Apply a subset of lighting settings to the active LightingSettings. Returns { applied[], unknown[] }. |
| `navmesh bake` | `confirm`=false, `dry-run`=false | Trigger an async legacy NavMesh bake of the open scene(s) via UnityEditor.AI.NavMeshBuilder. Returns immediately; poll navmesh bake_status until completed. |
| `navmesh bake_status` | — | Get the status of the last NavMesh bake: idle \| baking \| completed. |
| `navmesh bake_surfaces` | — | Bake NavMeshSurface components (AI Navigation package). v1 stub: fails, saying whether the package is absent or the bake is not implemented yet. |
| `navmesh cancel_bake` | — | Cancel an in-progress NavMesh bake (NavMeshBuilder.Cancel()). |
| `navmesh clear_bake` | `confirm`=false, `dry-run`=false | Clear the baked NavMesh for the open scene(s). Destructive: requires confirm=true. |
| `navmesh get_settings` | — | Read the default agent's legacy NavMesh bake settings (agentRadius/Height/Slope/Climb, minRegionArea, voxelSize). |
| `navmesh set_settings` | `settings`\*, `dry-run`=false | Apply a subset of legacy NavMesh bake settings to the default agent. Returns { applied[], unknown[] }. |
| `occlusion bake` | `smallest-occluder`=-340282346999999984391321947108527833088, `smallest-hole`=-340282346999999984391321947108527833088, `backface-threshold`=-340282346999999984391321947108527833088, `confirm`=false, `dry-run`=false | Trigger an async occlusion-culling bake of the open scene(s) via StaticOcclusionCulling.GenerateInBackground(). Returns immediately; poll occlusion bake_status until completed. |
| `occlusion bake_status` | — | Get the status of the last occlusion bake: idle \| baking \| completed. |
| `occlusion cancel_bake` | — | Cancel an in-progress occlusion bake (StaticOcclusionCulling.Cancel()). |
| `occlusion clear_bake` | `confirm`=false, `dry-run`=false | Clear baked occlusion-culling data for the open scene(s). Destructive: requires confirm=true. |

### Project settings

| Command | Parameters (`*` required, `=default`) | What it does |
|---|---|---|
| `settings.audio get` | — | Read project Audio settings (volume, rolloff scale, doppler factor). |
| `settings.audio set` | `settings`, `confirm`=false, `dry-run`=false | Change project Audio settings. Requires confirm=true; use dry-run to preview. Not undoable via Ctrl+Z. Not saved to disk until the project is saved. |
| `settings.graphics get` | — | Read GraphicsSettings (default render pipeline). |
| `settings.graphics set` | `settings`, `confirm`=false, `dry-run`=false | Set the default render pipeline asset. Requires confirm=true; use dry-run to preview. Not undoable via Ctrl+Z. Not saved to disk until the project is saved. |
| `settings.input get` | — | Read the legacy Input Manager axes (names and count). |
| `settings.input set` | `settings`, `confirm`=false, `dry-run`=false | Tune a legacy Input Manager axis (sensitivity/gravity/dead) by name. Requires confirm=true; use dry-run to preview. Not undoable via Ctrl+Z. Not saved to disk until the project is saved. |
| `settings.multiplayer_roles get` | — | Read Multiplayer Roles settings (enabled, safety-checks, strip-audio, strip-rendering, strip-ui). |
| `settings.multiplayer_roles set` | `settings`, `confirm`=false, `dry-run`=false | Change Multiplayer Roles settings: enable roles, safety checks, and the server's automatic stripping of audio, rendering and UI components (Edit Mode only). Requires confirm=true; use dry-run to preview. Not undoable vi… |
| `settings.physics get` | — | Read Physics settings (gravity, solver iterations, bounce threshold). |
| `settings.physics set` | `settings`, `confirm`=false, `dry-run`=false | Change Physics settings. Requires confirm=true; use dry-run to preview. Not undoable via Ctrl+Z. Not saved to disk until the project is saved. |
| `settings.player get` | — | Read PlayerSettings (company/product/version, scripting backend, API level). |
| `settings.player set` | `settings`, `confirm`=false, `dry-run`=false | Change PlayerSettings. Requires confirm=true; use dry-run to preview. Not undoable via Ctrl+Z. Not saved to disk until the project is saved. Scripting backend / API level changes trigger a domain reload. |
| `settings.quality get` | — | Read QualitySettings (current level, level names, vSync, anti-aliasing). |
| `settings.quality set` | `settings`, `confirm`=false, `dry-run`=false | Change QualitySettings. Requires confirm=true; use dry-run to preview. Not undoable via Ctrl+Z. Not saved to disk until the project is saved. |
| `settings.runtime_pipeline get` | — | Read Pipeline Runtime settings (enable-in-development-builds, enable-in-release-builds, port, enable-audit-logging, auto-start, max-work-items-per-frame). Reports the settings in effect, falling back to built-in default… |
| `settings.runtime_pipeline set` | `settings`, `confirm`=false, `dry-run`=false | Change Pipeline Runtime settings. Requires confirm=true; use dry-run to preview. Not undoable via Ctrl+Z. Refused while in Play Mode: the running driver already loaded its own settings, so a change would silently not ap… |
| `settings.tags_layers get` | — | Read the project's tags and (named) layers. |
| `settings.tags_layers set` | `settings`, `confirm`=false, `dry-run`=false | Add/remove tags and assign user layer names (index 8-31). Requires confirm=true; use dry-run to preview. Not undoable via Ctrl+Z. Not saved to disk until the project is saved. |
| `settings.time get` | — | Read Time settings (fixed-delta-time, maximum-delta-time, time-scale). |
| `settings.time set` | `settings`, `confirm`=false, `dry-run`=false | Change Time settings. Requires confirm=true; use dry-run to preview. Not undoable via Ctrl+Z. Not saved to disk until the project is saved. |

### Player build & build settings

| Command | Parameters (`*` required, `=default`) | What it does |
|---|---|---|
| `build create_profile` | `name`\*, `platform`\*, `subtarget`="", `folder`="", `activate`=false, `confirm`=false, `dry-run`=false | Create a Build Profile asset for a platform (Unity 6 only). Call build list_platforms first to get a platform id. Fails on earlier versions. |
| `build export_status` | `output-path`\*, `confirm`=false, `dry-run`=false | Write the completed build's full report (JSON: the build status summary plus files, packedAssets and buildSteps) to output-path, overwriting an existing file. Fails until the build is 'completed'. Destructive: requires… |
| `build get_settings` | — | Read the current build configuration from EditorUserBuildSettings / EditorBuildSettings. |
| `build list_platforms` | `show-all`=false | List the platforms a Build Profile can target, with their platform id (Unity 6 only). Lists only platforms whose build support is installed; pass show-all=true for every known platform. |
| `build list_profiles` | — | List Build Profile assets in the project (Unity 6 only). Fails on earlier versions. |
| `build run` | `target`="", `output-path`="", `profile-name`="", `options`, `scenes`, `confirm`=false, `dry-run`=false, `timeout`=60 | Trigger an async Player build and report the full BuildReport. Returns immediately (queued) with an operation handle to wait on; poll build status until status is 'completed'. DetailedBuildReport is included by default… |
| `build set_profile` | `name`\*, `folder`="", `override-global-scenes`, `scenes`, `scripting-defines`, `confirm`=false, `dry-run`=false | Edit an existing Build Profile's scene list and scripting defines (Unity 6 only). Every setting is optional; only the ones supplied change. The platform cannot be changed here: recreate the profile with build create_pro… |
| `build set_settings` | `settings`, `confirm`=false, `dry-run`=false | Set mutable EditorUserBuildSettings fields. Does NOT manage scenes (use scene add_to_build / scene remove_from_build) or switch target (use build.target switch). Use dry-run to preview. |
| `build status` | `id` | Status of the current/most recent build: idle \| queued \| building \| completed \| refused, or superseded for an id a later build replaced. refused carries the errors and the previous build as lastBuild. Once completed… |
| `build.target list` | — | List the known BuildTarget values with their group and whether build support is installed. |
| `build.target switch` | `target`\*, `confirm`=false, `timeout`=60 | Switch the active build target (destructive, long-running: triggers a full reimport + domain reload). Requires confirm=true. Returns immediately; poll build.target switch_status. |
| `build.target switch_status` | — | Status of the last target switch: idle \| switching \| completed (with success + activeBuildTarget). |
| `script.methodreload generate_link_xml` | `delete`=false | Generate ProjectSettings/Packages/com.unity.pipeline/MethodReload.link.xml: per-type preservation of the engine/package types the game's assemblies reference and of the game's own types, plus the interpreter's host surf… |

### Capture (seeing the Editor)

| Command | Parameters (`*` required, `=default`) | What it does |
|---|---|---|
| `capture editor_element` | `window`\*, `selector`\*, `output-path`="" | Capture a UI Toolkit VisualElement (by selector) from an EditorWindow to a PNG; returns path + base64. |
| `capture editor_window` | `window`\*, `output-path`, `include-inline-image`=false, `max-resolution`=0 | Capture an open Editor window of any type (Inspector, Console, Project, a custom window...) as a PNG at the window's size. A window behind another tab is brought to the front while it is read, then the previous tab is p… |
| `capture game_view` | `width`=1280, `height`=720, `camera`, `output-path`, `include-inline-image`=false, `max-resolution`=0, `source`, `overlay` | Capture the game view as a PNG. source=screen (default) captures what the Game window shows, incl. Screen Space - Overlay UI; source=camera renders a single camera instead, with overlay UI drawn on top on URP/HDRP (over… |
| `capture runtime_element` | `panel`="", `selector`\*, `output-path`="" | Capture a UI Toolkit VisualElement (by selector) from a live runtime panel (UIDocument or PanelRenderer) to a PNG; returns path + base64. |
| `capture scene_view` | `width`=1280, `height`=720, `output-path`, `include-inline-image`=false, `max-resolution`=0, `source` | Capture the active Scene View as a PNG. source=camera (default) renders the Scene view camera: the scene only, at width x height; source=screen captures the Scene window as drawn, with grid, gizmos and toolbars, at the… |

### Editor lifecycle & play mode

| Command | Parameters (`*` required, `=default`) | What it does |
|---|---|---|
| `editor focus` | — | Bring the Unity Editor window to the foreground and, in Play Mode, give the Game view play mode focus |
| `editor get_bug_report_args` | — | Get the launch arguments the Unity Editor passes to the Unity Bug Reporter (project, editor mode, analytics id, log, company and product); editorAnalyticsId is a string |
| `editor invoke_menu` | `path`="" | Execute an Editor menu item by path, or list available items when no path is given |
| `editor quit` | `save`=false, `discard`=false, `exit-code`=0 | Quit the Editor. Fails if scenes or a prefab have unsaved changes, unless --save or --discard is passed. |
| `editor set_auto_tick` | `enabled`=true, `interval-ms`=16, `persist`=true | Keep the editor ticking while unfocused by forcing EditorApplication.SignalTick at a throttled rate |
| `editor skill_info` | — | Check whether the unity-pipeline agent skill, which teaches AI agents these commands and their workflows, is installed for an AI agent client, and get the Unity CLI command that installs it |
| `editor status` | — | Get detailed Unity Editor status and state information |
| `editor.playmode list_instances` | — | List running Editor instances reachable over Pipeline (this Editor + its MPPM virtual player clones). Connect to one with 'unity command --project-path <its projectPath>'. |
| `editor.playmode pause` | — | Toggle pause state of Unity Editor play mode |
| `editor.playmode set_run_in_background` | `enabled`=true | Override the project's Run In Background Player Setting, recording enough state to restore it later and to keep it out of builds |
| `editor.playmode start` | `run-in-background`=true | Enter Unity Editor play mode. Turns Run In Background on until play mode exits, so the game keeps running while the Editor is unfocused; builds keep the project's value |
| `editor.playmode stop` | — | Exit Unity Editor play mode |

### Running application (Editor Play Mode or a development Player)

| Command | Parameters (`*` required, `=default`) | What it does |
|---|---|---|
| `runtime quit` | `exit-code`=0 | Gracefully quit the Unity application. In the Editor, behaves like editor quit. |
| `runtime set_target_frame_rate` | `frame-rate`\* | Set the target frame rate for the application |
| `runtime set_time_scale` | `scale`\* | Set the time scale for the application |
| `runtime simulate_key` | `key`\*, `action`="press" | Simulate a keyboard key event (Input System). Drives the running app. |
| `runtime simulate_pointer` | `x`\*, `y`\*, `action`="click", `button`="left" | Simulate a mouse/pointer event at screen coordinates (Input System). |
| `runtime status` | — | Get comprehensive runtime application status |

### Multiplayer roles

| Command | Parameters (`*` required, `=default`) | What it does |
|---|---|---|
| `multiplayer.role get_active` | — | Get the multiplayer role the Editor runs as in Play Mode, and whether Multiplayer Roles are enabled for the project. |
| `multiplayer.role get_build` | `profile` | Get the role a build profile builds for. Defaults to the active build profile, or the active build target when no profile is active. |
| `multiplayer.role get_component` | `target`\*, `type` | Get the roles a component is kept for. Address it by component handle (e.g. its GlobalObjectId), or by GameObject handle + type. |
| `multiplayer.role get_game_object` | `target`\* | Get the roles a GameObject is kept for. For one of its components, use multiplayer.role get_component. |
| `multiplayer.role list_component_types` | — | List the component types the project automatically keeps for specific roles, beyond the server's audio, rendering and UI stripping. |
| `multiplayer.role set_active` | `role`\* | Set the multiplayer role the Editor runs as in Play Mode (Edit Mode only). role: client \| server \| client_and_server. |
| `multiplayer.role set_build` | `role`\*, `profile` | Set the role a build profile builds for. Defaults to the active build profile, or the active build target when no profile is active. role: client \| server \| client_and_server. |
| `multiplayer.role set_component` | `target`\*, `role`\*, `type` | Set the roles a component is kept for; it is stripped from the others. Address it by component handle (e.g. its GlobalObjectId), or by GameObject handle + type. Undoable. role: client \| server \| client_and_server. |
| `multiplayer.role set_component_type` | `type`\*, `role`\* | Keep every component of a type for the given roles only, project-wide. client_and_server keeps it everywhere. role: client \| server \| client_and_server. |
| `multiplayer.role set_game_object` | `target`\*, `role`\* | Set the roles a GameObject is kept for; it is stripped from the others. Undoable. For one of its components, use multiplayer.role set_component. role: client \| server \| client_and_server. |

### Observability — console, diagnostics, performance

| Command | Parameters (`*` required, `=default`) | What it does |
|---|---|---|
| `console clear` | — | Clear the captured log buffer and the Unity Editor console. |
| `console get` | `tail`=100, `level`="log", `since`=-1, `since-session` | Get captured Unity console output (Editor or Player; supports tail, level filtering, and follow via a cursor) |
| `console status` | — | Console ground truth and buffer counters without pulling entries: compile-failure flag, Editor console counts, and the buffer's retained counts and cursor. |
| `console write` | `message`\*, `level`="info" | Write a message to Unity console |
| `diagnostics audit_status` | — | Get the status of the last audit: idle \| scanning \| completed \| failed \| interrupted \| unavailable. |
| `diagnostics command_log` | `enabled` | Turn the command log on or off, or report whether it is on. Each command the Editor runs, from any client, is written to Logs/pipeline.log with its arguments, result and errors. |
| `diagnostics get_performance` | — | Read render, memory, and frame-timing stats (structured, read-only). |
| `diagnostics memory_snapshot` | `flags`="", `output-path`="", `collect-garbage`=true, `timeout-seconds`=600 | Capture a memory snapshot (.snap) of whatever the Editor's Profiler is connected to (see diagnostics profiler_connect). Returns immediately; poll diagnostics memory_snapshot_status until status is 'completed', then read… |
| `diagnostics memory_snapshot_status` | — | Get the status of the last memory snapshot: idle \| queued \| capturing \| completed \| failed \| interrupted. |
| `diagnostics profiler_close` | `session`\* | Close a capture session, or all of them, releasing its cached frame views and Profiler event subscriptions. The Profiler keeps whatever frames it holds. |
| `diagnostics profiler_connect` | `target`\* | Point the Editor's Profiler connection at a target from diagnostics profiler_targets, as choosing it in the Profiler window does. It stays there afterwards. Refused while a recording or memory snapshot is in progress. |
| `diagnostics profiler_counters` | `session`\*, `counters`="", `first-frame`=-1, `last-frame`=-1, `per-frame`=false | List the counters recorded in a capture session, or summarize chosen counters over a frame range: min, median, p95, max and mean, optionally per frame. |
| `diagnostics profiler_frame` | `session`\*, `frame`=-1, `thread`="Main Thread", `domain`="cpu", `limit`=10, `exclude`="", `target-frame-ms`=0 | Break down one frame of a capture session: timings, bottleneck, the hot path through each thread's call tree, and the samples with the most self time and the most direct GC allocation, each with a sampleId, path and mar… |
| `diagnostics profiler_markers` | `session`\*, `first-frame`=-1, `last-frame`=-1, `thread`="Main Thread", `sort`="self", `filter`="", `exclude`="", `limit`=25, `domain`="cpu" | Aggregate CPU (default) or GPU (domain gpu) markers over a frame range of a capture session, as the Profile Analyzer does: per-frame self and total time, calls and GC allocation, with marker descriptions. |
| `diagnostics profiler_record` | `frames`=300, `output-path`="", `deep-profile`=false, `timeout-seconds`=300, `areas`="", `callstacks`="", `stall-seconds`=30 | Record Unity Profiler frames from whatever the Editor's Profiler is connected to (see diagnostics profiler_connect) and save them to a .data file. Returns immediately; poll diagnostics profiler_record_status until statu… |
| `diagnostics profiler_record_status` | — | Get the status of the last Profiler recording: idle \| queued \| recording \| completed \| failed \| interrupted, or unreadable \| malformed when the status file could not be read. |
| `diagnostics profiler_record_stop` | — | Stop the Profiler recording early and save the frames recorded so far. Returns the final status. |
| `diagnostics profiler_sample` | `session`\*, `frame`=-1, `thread`="", `marker`="", `max-children`=25, `sample-id`=-1, `callstacks`=false, `related-thread`="" | Read one sample of a capture session (diagnostics profiler_session), found by marker name path or sampleId: its total/self ms, calls, GC alloc and share of the thread, and its children with their share of it, with marke… |
| `diagnostics profiler_session` | `capture`="", `confirm`=false, `dry-run`=false | Open a capture session on a saved Profiler .data capture and return its sessionId, which every analysis command takes. Reopening the same file returns its existing session. Without capture, lists the open sessions. Load… |
| `diagnostics profiler_summary` | `session`\*, `first-frame`=-1, `last-frame`=-1, `target-frame-ms`=0, `spikes`=5, `sort`="cpu", `hiccup-factor`=2 | Summarize a capture session over a frame range: frame-time and GC statistics, frames over budget, hiccups (frames far above the median CPU time), the median frame, and the frames ranked by CPU, GC, GPU or thread active… |
| `diagnostics profiler_targets` | — | List what the Editor's Profiler can connect to: this Editor plus any connected development Players. 'current' marks what diagnostics profiler_record and diagnostics memory_snapshot capture from; change it with diagnosti… |
| `diagnostics recent_analytics` | — | List the last analytics events the Pipeline sent while recording, newest last: each one's name, time and payload. Empty until diagnostics record_analytics starts recording. |
| `diagnostics record_analytics` | — | Start recording the analytics events the Pipeline sends, for diagnostics recent_analytics to list. Recording lasts until the next domain reload. |
| `diagnostics run_audit` | `categories`="", `output-path`="" | Run a Project Auditor static-analysis scan. Returns immediately; poll diagnostics audit_status until status is 'completed', then read the CSV. |

### Packages (UPM)

| Command | Parameters (`*` required, `=default`) | What it does |
|---|---|---|
| `package add` | `name`\*, `confirm`=false, `dry-run`=false, `wait`=false, `timeout`=300 | Add a UPM package by name@version, git URL, or 'file:' local path. Async by default (returns in_progress; poll package status); pass wait=true to block until added. A recompile/domain reload follows — poll script recomp… |
| `package list` | `scope`="installed", `include-indirect`=true, `offline`=false, `timeout`=60 | List packages by scope: installed (default) \| available (registry) \| all (both). Returns the full result synchronously — available/all block until the registry query completes. |
| `package remove` | `name`\*, `confirm`=false, `dry-run`=false, `wait`=false, `timeout`=300 | Remove a UPM package by name. Async by default (returns in_progress; poll package status); pass wait=true to block until removed. A recompile/domain reload follows — poll script recompile_status. Requires confirm=true;… |
| `package resolve` | — | Resolve/refresh packages from the manifest (re-fetch and re-link). May trigger a recompile/domain reload — poll script recompile_status. Its outcome is recorded for package status. |
| `package search` | `query`="", `offline`=false, `timeout`=60 | Search packages available in the registry. Provide a name (e.g. com.unity.foo) or omit to list all. Returns the full result synchronously (blocks until the registry query completes). |
| `package status` | — | Status of the last async package operation (add/remove/resolve): idle \| in_progress \| completed \| failed, with the added package, manifest, and any error. |

### Tests

| Command | Parameters (`*` required, `=default`) | What it does |
|---|---|---|
| `test cancel` | — | Cancel running test execution |
| `test list` | `mode`="all" | List all available tests (EditMode and/or PlayMode) without running them |
| `test run` | `mode`="editor", `filter`="", `filter-type`=0, `include-explicit`=false, `async-tests`=false, `timeout`=600, `save`=false | Execute Unity tests with filtering options |
| `test status` | `detail`, `id` | Get status of running async test execution |

### Scripts — eval, run, compile, method reload

| Command | Parameters (`*` required, `=default`) | What it does |
|---|---|---|
| `component get_fields` | `target`\*, `field`, `component`, `detail` | Read serialized fields of a component/asset. Returns each top-level field's name, type and value (object references are returned as re-usable handles). Pass 'field' to read a single SerializedProperty path. Pass detail=… |
| `component set_field` | `target`\*, `field`\*, `value`\*, `component` | Set a serialized field on a component/asset. Supports primitives, enums, Vector/Color/Rect/Bounds, object references (value = an ObjectRef: asset by guid/fileId/path or scene object by instanceId/hierarchyPath), [Serial… |
| `script attach` | `target`\*, `type`, `script` | Add a MonoBehaviour to a GameObject by its (compiled) type name OR by its script asset path. Provide exactly one of 'type' or 'script'. If the type isn't compiled yet, returns a recoverable error: script recompile, poll… |
| `script create` | `name`\*, `path`, `namespace`, `base-class`="MonoBehaviour", `overwrite`=false | Create a new C# script (default base class MonoBehaviour) from a template under the authoring root. NOTE: the type does not exist until a recompile completes — to attach it, call script recompile, poll script recompile_… |
| `script eval` | `code`, `file`, `timeout`=30, `dry-run`=false, `auto-import`=false, `internals`=false | Evaluate C# code, given inline or read from a .cs file, using Roslyn's script mode |
| `script recompile` | `focus`=false | Force a script recompile (works while unfocused/minimized). Poll script recompile_status for completion. |
| `script recompile_status` | `id` | Get the status of the last recompile: idle \| triggered \| compiling \| reloading \| completed \| up_to_date, or superseded for an id a later compile replaced. |
| `script run` | `file`\*, `entry`, `args`, `mode`="ephemeral", `references`, `defines`, `pdb`=false, `timeout`=60, `dry-run`=false | Compile a project C# file in memory (no domain reload) and execute a named static entry point. The builder-pattern path for bulk construction. Still arbitrary code execution — shares script eval's capability gate. |
| `script.methodreload cleanup` | `assembly-dir`\*, `force-domain-reload`=true | Remove old method reload DLL versions and clear registry |
| `script.methodreload reload` | `filename`\*, `timeout`=60, `assembly-dir`, `pdb`=false | Compile and apply in-place [MethodReload] edits from a source file |
| `script.methodreload reload_editor` | `filename`\*, `timeout`=60, `assembly-dir`, `pdb`=false | Compile in-place [MethodReload] edits and run them through the IlInterpreter VM in this process instead of Assembly.Load (IL2CPP-safe; only a minimal host API + the target type are available) |
| `script.methodreload reload_player` | `filename`\*, `player`=-1 | Compile a file's (or folder's) [MethodReload] method(s) and push the IL to a connected player (IL2CPP-safe) over PlayerConnection, then wait for the player to apply it. Folders are walked recursively and pushed once. |
| `script.methodreload status` | — | Show current method reload registry status and statistics |

### Selection & Unity Search

| Command | Parameters (`*` required, `=default`) | What it does |
|---|---|---|
| `editor search` | `query`\*, `limit`=50 | Run a Unity Search query and return structured results. |
| `gameobject get_selection` | — | Read the current Editor selection as structured object identities. |
| `gameobject set_selection` | `instance-ids`, `paths` | Set the Editor selection to the given assets/scene objects. |

### Authoring root

| Command | Parameters (`*` required, `=default`) | What it does |
|---|---|---|
| `authoring get_root` | — | Get the base folder (under Assets/) that bare authoring paths resolve against. |
| `authoring set_root` | `root`\* | Set the base folder (under Assets/) that bare authoring paths resolve against and are confined to. Use 'Assets' for full project access. |

### Server-side waits

| Command | Parameters (`*` required, `=default`) | What it does |
|---|---|---|
| `job wait` | `condition`\*, `timeout`=30, `poll-interval-ms`=100, `on-met`, `return-history`=false, `tolerate-missing`=false, `async`=false | Wait server-side until a member condition holds, then optionally act in the same frame. Sync waits hold the exec queue (every other command waits behind them, including one the condition may depend on) — keep them short… |
| `job wait_cancel` | `wait-id`\* | Cancel an async wait started with job wait (async=true). |
| `job wait_status` | `wait-id`\* | Get the status/result of an async wait started with job wait (async=true). |

### Batch

| Command | Parameters (`*` required, `=default`) | What it does |
|---|---|---|
| `job batch` | `operations`\*, `transactional`=true, `on-error`="abort", `dry-run`=false, `result-fields`, `timeout`=60 | Run multiple registered commands in one transactional request. Later ops can reference earlier results with "$<id-or-index>.<jsonPath>" (e.g. "$0.instanceId"; "$$" escapes a literal '$'). transactional=true (default) gr… |

### Pipeline introspection

| Command | Parameters (`*` required, `=default`) | What it does |
|---|---|---|
| `pipeline list_commands` | `detail`, `query`, `group`, `tag`, `include-tests`=false, `group-by`, `sort`, `order`, `offset`, `limit` | List the registered commands, filtered, sorted and grouped as /api/commands serves them. |
| `pipeline progress` | — | Get the progress of the running command, as /api/progress serves it: whether a command runs, and what it last reported. |
