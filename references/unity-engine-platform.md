# Unity WebGL Game Platform (1.0.0)

**IMPORTANT. THIS DOCUMENT IS THE REFERENCE FOR THE UNITY WEBGL GAME PLATFORM. READ IT TO THE END BEFORE BUILDING,
EMBEDDING OR BRIDGING A UNITY WEBGL PLAYER.**

Unity WebGL (WASM) is one of the four **game platforms** of the multi-platform stack: BabylonJS (the default),
ThreeJS, Unreal Engine WASM and Unity WebGL. All four share the same React app shell, landing page, splash, overlay,
navigation contract and message contract; the only real difference is what renders on the `/play` route. On this game
platform `/play` renders `UnitySceneViewer`, which plays a **Unity WebGL player build** in an iframe, and the
**`com.codewrx.webmessagebus` package** is the message bridge between that player and React.

| Read together with | For |
|---|---|
| `unity-cli-reference.md` | The `unity` binary: installing editors and the WebGL module (§4), creating projects, `unity build` (§7.3), `unity test` |
| `unity-editor-commands.md` | Driving a live Editor (`unity command …`), Game-view captures |
| `react-framework.md` | The React chrome every game platform shares (splash, overlay, router, navigation adapters) |
| `ui-design-system.md` | Where menus go, **Live HUD Values — ENFORCED**, **Per frame or not** |
| `project-installer.md` | Picking the starter by game platform (UnityTemplate for Unity WebGL) |

---

## 1. Unity's two roles — tell them apart first

Unity plays **two roles** in the multi-platform stack, and they never mix:

| | Unity as the asset editor of the BabylonJS game platform | Unity as the Unity WebGL game platform |
|---|---|---|
| What Unity makes | glTF, exported by the Babylon Toolkit exporter | A WebGL player build (`index.html`, `Build/*.loader.js`, `.framework.js`, `.wasm`, `.data`) |
| Who runs the game | The Babylon Toolkit runtime in `BabylonSceneViewer` | The Unity player in `UnitySceneViewer`'s iframe |
| Gameplay code | `TOOLKIT.ScriptComponent` TypeScript in the web app | C# MonoBehaviours in the Unity project |
| Bridge | `GameManager.EventBus` in the same page | The `com.codewrx.webmessagebus` package over `window.postMessage` |
| Project marker | `com.babylontoolkit.editor` in the Unity project, `src/babylon/` in the web app | `com.codewrx.webmessagebus` in the Unity project, `src/unity/` in the web app |
| Document | `babylon-js-platform.md`, `unity-exporter-cli.md` | This document |

**The BabylonJS game platform never builds a Unity player; the Unity WebGL game platform does.** The rules in
`reference.md`, `unity-cli-reference.md` and `unity-exporter-cli.md` that say "never build a Unity player" are
BabylonJS game platform rules and stay true there. On this game platform the player build *is* the game, built with
`unity build` (§8). A Unity project with the Babylon Toolkit exporter (`com.babylontoolkit.editor`) is BabylonJS, not
this; never add `com.codewrx.webmessagebus` to it, and never run the Babylon Toolkit exporter on a Unity WebGL project.

The Unity project is this game's **companion project**. It is created in Unity's own default folder, outside the web
app, and its models are made in Blender: `.blend` sources in `Blender/` at the project's root, FBX into
`Assets/Models/`. It is a plain Unity project: in the App Builder, `unity_project` `create` in a Unity Engine game leaves
the Babylon Toolkit out by itself, and you then add the package (§4). The folders, and how a job names its project: `reference.md` › **Companion Projects — Where They Live,
and Blender on Every Platform**.

## 2. The pieces

| Piece | Where | What it is |
|---|---|---|
| UnityTemplate | `StarterProjects/UnityTemplate` | The React web app: `UnitySceneViewer` in `/play`, `FrameMessageBus`, the scene list, a mock game |
| The package | `UnityToolkit/Packages/com.codewrx.webmessagebus` in the public repo https://github.com/codewrxai/UnityToolkit | Runtime assembly `Codewrx.WebMessageBus`, namespace `Codewrx.Messaging`: the C# bus, its WebGL page script, the `CodewrxBridge` WebGL template, Play Mode tests |
| Test project | `UnityToolkit/TestProject` (same repo) | A Unity 6 (6000.6.6f1, URP) project referencing the package by path, with three test scenes and an echo behaviour |
| Tools | `UnityToolkit/Tools/build-webgl.sh`, `UnityToolkit/Tools/serve-export.mjs` (same repo) | The development WebGL build and a static server for it |
| Build output | `UnityToolkit/Export` | Generated; never inside a starter template |

## 3. Create a project

Copy `StarterProjects/UnityTemplate` to a new folder, then:

```bash
npm install
npm run dev            # http://localhost:5173 — Home lists the mock game's three scenes
npm run build          # type-check and build into dist/
npm run lint
```

With no build configured, Home's scene buttons open the **mock game** (`dev/mock-game/`, served at `/mock-game/` by
`vite-mock-game.ts`): a plain page that plays the game side of the bridge with no engine, so the app runs and is
testable anywhere. `/play?scene=/mock-game/index.html?scene=Courtyard%26nobridge=1` plays it as a build without the
bridge.

### Layout

| Path | What it is |
|---|---|
| `src/unity/system/viewer.tsx`, `src/unity/system/frame.ts` | `BaseUnityViewer`: the iframe, its attributes and focus |
| `src/unity/system/unity.tsx` | `UnitySceneViewer`: bus, scene changer, splash, frame, overlay |
| `src/unity/system/sceneload.ts` | Scene change rules (§9): `SceneChanger`, `parseSceneUrl`, `withLevel`, `SCENE_LOAD_MESSAGE` |
| `src/unity/system/platform.tsx` | The router-agnostic navigation context |
| `src/unity/globals.ts` | The engine-free `GameManager`: `EventBus`, `GlobalState`, `NavigateTo`, `RequestScene`, `PostProgressStatus` |
| `src/messaging/protocol.ts` | The message contract, identical in every multi-platform template |
| `src/messaging/FrameMessageBus.ts` | The host side of the bridge (identical in UnityTemplate and UnrealTemplate) |
| `src/config/scenes.ts` | The one place scenes are listed |
| `src/chrome/` | Splash, preloader, overlay (menus go here) |

`UnitySceneViewer` keeps `BabylonSceneViewer`'s props (`fullPage`, `gameMode`, `sceneUrl`, `auxiliaryData`,
`allowQueryParams`, `enableCustomOverlay`), the navigation-state contract and the `key={generation}` remount. Its
`sceneUrl` is a scene URL of the build (§9).

### Multiplayer

Multiplayer on this game platform is Unity's own networking (Netcode for GameObjects, Unity Gaming Services, or any
library the Unity project builds in). The toolkit's networked game server (`networking.md` §11.2) is not used here:
UnityTemplate has no `server/` folder and no `npm run game-server`, and none is to be added. Player services and the
room hand-over still come from the Discord Game Client (`game-client.md`), called through the bridge.

## 4. Add the package to a Unity project

The package is public: **https://github.com/codewrxai/UnityToolkit**, folder `UnityToolkit/Packages/com.codewrx.webmessagebus`
(Unity 6, `6000.0` or newer; it depends on `com.unity.nuget.newtonsoft-json`, which the Package Manager adds by
itself). When a user asks for the bridge, the companion package or "connect my Unity game to the web app", **the agent
installs it end to end** — package, page template, settings, scene list — and reports what it did. Never hand the user
a list of steps for the editor. Every step runs from the terminal (`unity-cli-reference.md`). In the App Builder the
same steps go through the bridge tools: `unity_command` `package add` with the git URL of step 2 as `name`, the
**Install WebGL Template** menu item of step 3 with `unity_command` `editor invoke_menu`, and the settings file of step 4 written by a
`unity_run_script`.

1. **Check the project.** `<Project>/ProjectSettings/ProjectVersion.txt` must say `m_EditorVersion: 6000.` or newer, and
   that editor needs the Web Build Support module (`unity install-modules --editor-version <version> -m webgl`). Unity's
   Package Manager fetches a git URL with `git`, so `git` must be on `PATH`. A project that holds
   `com.babylontoolkit.editor` is the BabylonJS game platform's asset editor (§1) — never add this package to it.
2. **Add the package** to `<Project>/Packages/manifest.json`, pinned to a commit (`git ls-remote
   https://github.com/codewrxai/UnityToolkit.git HEAD` gives the latest):

   ```bash
   node -e '
   const fs = require("fs");
   const manifestFile = process.argv[1];
   const manifest = JSON.parse(fs.readFileSync(manifestFile, "utf8"));
   manifest.dependencies["com.codewrx.webmessagebus"] = process.argv[2];
   fs.writeFileSync(manifestFile, JSON.stringify(manifest, null, 2) + "\n");
   ' "<Project>/Packages/manifest.json" \
     "https://github.com/codewrxai/UnityToolkit.git?path=Packages/com.codewrx.webmessagebus#<commit>"
   ```

   Working on the package itself: clone the repository and reference it by path instead,
   `"file:<path-to>/UnityToolkit/Packages/com.codewrx.webmessagebus"`.
3. **Install the page template.** The first editor run also resolves the package:

   ```bash
   unity run <project> -- -executeMethod Codewrx.Messaging.Editor.WebGLTemplateInstaller.Install
   ```

   It copies the package's `WebGLTemplates~/CodewrxBridge` into `Assets/WebGLTemplates/CodewrxBridge/` and selects it
   (`webGLTemplate: PROJECT:CodewrxBridge` in `ProjectSettings/ProjectSettings.asset`); the log says
   `[WebMessageBus] Installed the CodewrxBridge WebGL template`. Check the log for compile errors as well as the exit
   code. (In the editor the same command is **Tools ▸ Codewrx ▸ Install WebGL Template**.)
4. **Write the settings asset** with the web app's origins (§6). The package has no command for it, so write the file;
   the script reference is the package's fixed `WebMessageBusSettings` script GUID, and Unity imports the file (and
   makes its `.meta`) on its next run. Create `<Project>/Assets/Resources/WebMessageBusSettings.asset`:

   ```yaml
   %YAML 1.1
   %TAG !u! tag:unity3d.com,2011:
   --- !u!114 &11400000
   MonoBehaviour:
     m_ObjectHideFlags: 0
     m_CorrespondingSourceObject: {fileID: 0}
     m_PrefabInstance: {fileID: 0}
     m_PrefabAsset: {fileID: 0}
     m_GameObject: {fileID: 0}
     m_Enabled: 1
     m_EditorHideFlags: 0
     m_Script: {fileID: 11500000, guid: ef8caa06a88c644bbaee714da5983639, type: 3}
     m_Name: WebMessageBusSettings
     m_EditorClassIdentifier: Codewrx.WebMessageBus::Codewrx.Messaging.WebMessageBusSettings
     AllowedOrigins:
     - http://localhost:5173
     - https://<where the web app is deployed>
     RequestTimeoutSeconds: 5
     ForwardLoadEvents: 1
     HandleOpenLevelRequests: 1
     LogLoopbackTraffic: 1
   ```

   `http://localhost:5173` is UnityTemplate's dev server; list every origin the app is served from. Never `*`. If the
   asset already exists, add the missing origins and leave the rest.
5. **Put every scene the game may open in the build's scene list** (§9).
6. **Build and play** (§8): build the WebGL player, serve it, point UnityTemplate at it; the splash follows the
   player's loading and the overlay's Ping answers once the bridge is connected.

Report the package commit, the files changed (`Packages/manifest.json`, `Packages/packages-lock.json`,
`Assets/WebGLTemplates/CodewrxBridge/`, `Assets/Resources/WebMessageBusSettings.asset`, `ProjectSettings/`) and what the
live check showed. A build made without the package still plays in UnityTemplate (§10); it just has no bridge.

## 5. The message contract and the C# API

Every message, both ways, is the Babylon Toolkit EventBus envelope from `src/messaging/protocol.ts`:

```typescript
{ source: "eventbus", message: "game:score", data?: …, binary?: ArrayBuffer, requestId?: number, replyTo?: number }
```

On the web side, `GameManager.EventBus` (`src/unity/globals.ts`) is a `FrameMessageBus` while a game is mounted, with
the toolkit EventBus API — `OnMessage`, `PostMessage`, `RemoveHandler`, `ResetHandlers`, `Dispose` — plus `Request`.
It posts only to the frame's window with the game's origin (from the scene URL) as the target — never `*` — and
accepts only messages whose `event.source` is that window at that origin.

**Handshake.** The page script posts `bridge:ready` `{ protocol: 1 }`; the host answers `bridge:hello`
`{ protocol, gameMode, auxiliaryData }`, which pins the host's origin in the player. Posts made on either side before
the answer are held and sent in order after it. With `ForwardLoadEvents` on, the bus posts `OnLoadComplete` once
connected; the `CodewrxBridge` page posts `OnLoadProgress` `{ progress: 0..100 }` from Unity's loader before the
player starts (and `bridge:exit` `{ code, message }` if the Unity instance fails to start), and draws no splash of
its own — the React splash is the only splash.

On the Unity side the API is the static class `WebMessageBus` in namespace `Codewrx.Messaging`. It mirrors the Unreal
plugin's `UWebMessageBus` node for node:

| Member | Purpose |
|---|---|
| `WebMessageBus.PostMessage(name, WebMessageValue data = null)` | Post any value |
| `PostText` / `PostNumber` / `PostBoolean` | Post one typed value |
| `PostObject(name, object)` | Post any serializable object or struct as JSON (Unreal's `PostStruct`) |
| `PostBytes(name, data, byte[] bytes)` | Post binary beside the data; the page receives a transferred `ArrayBuffer` |
| `Subscribe(name, handler)` → `WebMessageSubscription` / `Unsubscribe(subscription)` | Per-name subscription; `HasHandler(name)`, `ResetHandlers()` |
| `Reply(request, data, bytes = null)` | Answer a request from the host |
| `Request(name, data, timeoutSeconds)` → `Task<WebMessage>` | Ask the host and await the answer; fails with `TimeoutException` |
| `IsHostConnected`, `HostConnected` event | Handshake state |
| `SetPointerLockWanted(bool)`, `PointerLockWanted` | Let the page take or release the pointer (§11) |
| `Inject(WebMessage)` | Deliver an inbound message through the loopback (Editor, desktop, tests) |
| `WebMessageListener` component | `MessageName` + `OnMessage` UnityEvent; receives only while enabled |
| `WebMessageBusSettings` asset | §6 |

**Typed values.** `WebMessageValue` wraps one JSON value: make one with `FromText`, `FromNumber`, `FromBoolean`,
`FromArray`, `FromFields`, `FromObject` or `Decode`; read one with `AsText`, `AsNumber`, `AsBoolean`, `GetField`,
`GetElement`, `Count`, `IsNull` and `ToObject<T>()`. A received `WebMessage` has `MessageName`, `Data`, `Bytes`,
`RequestId` (`IsRequest`) and `ReplyTo`. Bridge names are constants in `BridgeMessage` (`BridgeMessage.OpenLevel`, …);
game code never posts the `bridge:*` names.

### Worked example — game → host

```csharp
using Codewrx.Messaging;
using UnityEngine;

/// <summary>Tells the web app the score each time it changes (a discrete event, posted once).</summary>
public sealed class ScoreReporter : MonoBehaviour
{
    /// <summary>The score card posted as one JSON object.</summary>
    private struct ScoreCard { public int score; public int lap; }

    /// <summary>Posts the new score and lap to the host page.</summary>
    public void ReportScore(int score, int lap) => WebMessageBus.PostObject("game:score", new ScoreCard { score = score, lap = lap });
}
```

React receives it in the overlay:

```tsx
useEffect(() => {
    const handleScore = (data: MessageData): void => setScore((data as { score: number }).score);
    GameManager.EventBus.OnMessage("game:score", handleScore);
    return () => GameManager.EventBus.RemoveHandler("game:score", handleScore);
}, []);
```

### Worked example — host → game

React's menu pauses the game:

```typescript
GameManager.EventBus.PostMessage("game:pause", { paused: true });
```

```csharp
/// <summary>Pauses the game while the web app's menu asks it to.</summary>
public sealed class PauseListener : MonoBehaviour
{
    private WebMessageSubscription pauseSubscription;

    private void OnEnable() => pauseSubscription = WebMessageBus.Subscribe("game:pause", HandlePause);

    private void OnDisable() => WebMessageBus.Unsubscribe(pauseSubscription);

    private void HandlePause(WebMessage message) => Time.timeScale = message.Data.GetField("paused").AsBoolean() ? 0f : 1f;
}
```

Designers can do the same without code: add a `WebMessageListener`, set `MessageName` to `game:pause` and wire its
`OnMessage` UnityEvent in the Inspector.

### Requests

Host asks, game answers — the test project's `WebMessageEchoBehaviour` answers `demo:ping`, and the overlay's **Ping**
button calls it:

```csharp
WebMessageBus.Subscribe("demo:ping", request => WebMessageBus.Reply(request, WebMessageValue.FromFields(
    new Dictionary<string, WebMessageValue> { ["pong"] = WebMessageValue.FromBoolean(true) })));
```

```typescript
const reply = await GameManager.EventBus.Request<{ pong: boolean }>("demo:ping");   // rejects after 5000 ms
```

Game asks, host answers: `WebMessage profile = await WebMessageBus.Request("profile:get");` (throws
`TimeoutException` after `RequestTimeoutSeconds`). The host answers from a handler with the envelope's `requestId`; the
reply carries it back in `replyTo`.

### Binary

`PostBytes` sends a `byte[]` beside the data; the page receives it as a transferred `ArrayBuffer` in
`envelope.binary` — never base64. The other way, `PostMessage(name, data, buffer)` on the host transfers the buffer and
it arrives in the message's `Bytes`:

```csharp
WebMessageBus.PostBytes("replay:chunk", WebMessageValue.FromNumber(chunkIndex), chunkBytes);
```

```typescript
GameManager.EventBus.OnMessage("replay:chunk", (data, envelope) => {
    const bytes: Uint8Array = new Uint8Array(envelope.binary ?? new ArrayBuffer(0));
});
```

### How the package moves data

Inbound messages are queued as they arrive and dispatched on the main thread at the end of `PreUpdate` (before
`Update`). Everything posted during a frame is encoded once and leaves in one flush at the start of `PostLateUpdate`.
Both directions use one buffer per crossing: a 4-byte UTF-8 byte length, a JSON array of envelopes, then the bytes
back to back — real byte lengths, so non-ASCII text is safe. The default WebGL build is single-threaded, so nothing is
proxied.

## 6. Settings and origin rules

`WebMessageBusSettings` is a `ScriptableObject` loaded from `Resources/WebMessageBusSettings`
(`Assets/Resources/WebMessageBusSettings.asset`):

| Field | Default | Meaning |
|---|---|---|
| `AllowedOrigins` | empty | Origins of the pages allowed to embed the player, for example `http://localhost:5173`. Empty: only the game page's own origin. `*` is **refused in release players**. A subdomain pattern `scheme://*.domain` (for example `https://*.webcontainer-api.io`, no port) is honoured in development players only: the jslib resolves it once against its real parent (`location.ancestorOrigins[0]`) and keeps only that exact origin; release players drop it. `WebGLPlayerBuild.cs` adds `https://*.webcontainer-api.io` to development builds — a WebContainer App Builder's preview runs on such a host — and removes it otherwise |
| `RequestTimeoutSeconds` | 5 | How long `Request` waits before `TimeoutException` |
| `ForwardLoadEvents` | true | Post `OnLoadComplete` once connected |
| `HandleOpenLevelRequests` | true | Open scenes on `bridge:open-level` and post `bridge:level-changed` (§9) |
| `LogLoopbackTraffic` | true | Log what the game posts through the Editor / desktop loopback |

`Plugins/WebGL/WebMessageBus.jslib` (in the package's `Runtime/`) drops any window message whose `event.source` is not
`window.parent` or whose origin is not allowed, **before anything is copied into WebAssembly memory**. Outbound posts
go only to the parent, at the origin that answered `bridge:hello`. **The page can never call C# by name**: inbound
messages reach C# through one registered callback (`[MonoPInvokeCallback]`), never `SendMessage` by GameObject name.
Never add a "call any method" message; give each action its own message name and subscription.

## 7. The Editor loopback

In the Editor (Play Mode) and desktop players, `LoopbackTransport` plays the host: it answers the handshake at once
(`HostConnected` fires), records and logs what the game posts, and delivers injected messages.
**Window ▸ Codewrx ▸ Web Message Bus** injects messages in Play Mode and lists recent posts; Play Mode tests call
`WebMessageBus.Inject(…)`. Run the package's tests (add it to `testables` in the project manifest) with:

```bash
unity test <project> --mode PlayMode --output <results>.xml
```

## 8. Building the WebGL player

1. **Install the WebGL module** into the editor the project uses — a download the workflow needs, done without asking.
   Find its id first, never guess:

   ```bash
   unity install-modules --editor-version 6000.6.6f1 --list
   unity install-modules --editor-version 6000.6.6f1 -m webgl
   ```

2. **Build with the `unity` CLI** (`unity-cli-reference.md` §7.3). Create the WebGL build profile once, then build it:

   ```bash
   unity build "$PROJ" --create-profile WebGL
   unity build "$PROJ" --profile WebGL --output-path <OutputFolder> --format ndjson
   ```

   The CLI judges success from the build log as well as the exit code — a failed player build can exit 0. Build into
   an output folder of the Unity side, **never inside the web app**.
   `UnityToolkit/Tools/build-webgl.sh` is the repeatable form for the test project: it creates the profile once, builds
   a development player into `UnityToolkit/Export` with `Codewrx.TestProject.Editor.WebGLPlayerBuild.Build` (which
   writes the settings asset with the UnityTemplate dev-server origins, selects `CodewrxBridge`, sets gzip without the
   decompression fallback and lists WebGPU first with WebGL2 as the fallback), and checks the log.

### WebGPU and its WebGL2 fallback

Unity Web builds on this platform are **WebGPU first**: the graphics APIs list WebGPU ahead of WebGL2 (`OpenGLES3`),
with Auto Graphics API off, because Unity never picks WebGPU on its own. The player uses WebGPU where the browser has it
and falls back to WebGL2 where it does not, so WebGL2 always stays in the list. `WebGLPlayerBuild.cs` sets this before
every build (`PlayerSettings.SetUseDefaultGraphicsAPIs(BuildTarget.WebGL, false)` and
`PlayerSettings.SetGraphicsAPIs(BuildTarget.WebGL, { WebGPU, OpenGLES3 })`). In another project, set the same in its Web
build: in the Web build profile's player-settings override when the profile has one, otherwise in its Player Settings.
Check that the installed editor's Web platform offers WebGPU (older Unity 6 releases mark it experimental), and test the
build in both a WebGPU browser and a WebGL2-only one. The development-only `debug:stats` request reports the active
graphics API (`graphicsApi`): `WebGPU`, or `OpenGLES3` on the fallback.

### Serving a build — in place

By default the output folder is **served where it is**. It may also go into the web app's `public/` when the user wants a
self-contained app: copy it again after each build, and the web app's host must then send the same headers.

```bash
node UnityToolkit/Tools/serve-export.mjs                       # serves UnityToolkit/Export on http://localhost:8960
node UnityToolkit/Tools/serve-export.mjs --root <OutputFolder> --port 8975
node UnityToolkit/Tools/serve-export.mjs --allow-origin https://*.webcontainer-api.io   # repeatable: exact origins or scheme://*.domain
```

Then point the web app at it and list its scenes (or put both in a `.env.<mode>` file and run
`npx vite --mode <mode>`):

```bash
VITE_SCENE_BASE_URL=http://localhost:8960/index.html \
VITE_SCENE_LIST="Scene 1|Scene01,Scene 2|Scene02,Scene 3|Scene03" \
npm run dev
```

With `VITE_SCENE_LIST` unset and a real build, the list is the test project's three scenes. The web app's origin must
be in the build's `AllowedOrigins`.

**Headers.** The web app is cross-origin isolated (`vite.config.ts` sends `Cross-Origin-Opener-Policy: same-origin` and
`Cross-Origin-Embedder-Policy: credentialless`), so the build's host must allow being framed and loaded by it:

| Where | Header or attribute |
|---|---|
| The frame (`src/unity/system/frame.ts`) | `allow="fullscreen; gamepad; autoplay; cross-origin-isolated; loopback-network; local-network-access"` — the last two let a preview on another host (a WebContainer App Builder) frame a build on `localhost`; Chrome may ask the user for local network access once |
| The build's host, every file | `Cross-Origin-Resource-Policy: cross-origin` — without it the browser blocks the frame with no message |
| `.wasm` / `.js` | `Content-Type: application/wasm` / `application/javascript` |
| Gzip (`*.gz`) / Brotli (`*.br`) build | `Content-Encoding: gzip` / `br` and the type of the file inside (`*.wasm.br` → `application/wasm`); Brotli only over HTTPS or `localhost` |
| A multithreaded build | COOP `same-origin` and COEP `require-corp` on the build's own `index.html` too |
| The build on another origin than the page | `Access-Control-Allow-Origin` and `Vary: Origin` for the page's origin, and `Access-Control-Allow-Private-Network: true` on a preflight that asks — only for allowed origins, never `*` |

`serve-export.mjs` sends all of this (plus `Cache-Control: no-store` while iterating). CORS and private-network
answers go only to loopback and the `--allow-origin` entries; any other origin's preflight gets a bare 403. A player
that stays silent in the preview logs the page's origin and the rebuild fix. A host that cannot set
`Content-Encoding` can serve a build made with **Decompression Fallback** (slower); never let a host compress the
already compressed files again.

## 9. Multi-scene builds

A **scene URL** on this game platform is the build's `index.html` plus its start scene:
`…/index.html?scene=<SceneName>`. The `CodewrxBridge` page reads `?scene=` and hands it to the player, which opens it
at start-up. `src/config/scenes.ts` is the one place scenes are listed (`VITE_SCENE_LIST` =
`Name|SceneName,Name|SceneName`); Home shows one button per scene and the overlay menu lists them. **Only scenes in the
build's scene list load.**

`src/unity/system/sceneload.ts` (`SceneChanger`) changes scene:

- **Same build, bridge connected:** the frame stays. The host posts `bridge:open-level` `{ level: "<SceneName>" }`; the
  package loads it with `SceneManager.LoadSceneAsync` (a scene outside the build's list is refused; as a request it is
  answered with `{ level, accepted }`), and the splash shows until the game posts `bridge:level-changed` `{ level }`.
  The bus and its subscriptions survive scene loads.
- **A different build, or no bridge:** the frame is created again with the new scene URL.

From the game, post `SceneLoad` with `{ level }` or `{ sceneUrl }`; from React code, call
`GameManager.RequestScene(url)`:

```csharp
WebMessageBus.PostMessage("SceneLoad", WebMessageValue.FromFields(
    new Dictionary<string, WebMessageValue> { ["level"] = WebMessageValue.FromText("Scene02") }));
```

## 10. A build without the package

UnityTemplate does not require the package. When the frame has loaded and no `bridge:ready` arrives within 4 seconds
(`DEFAULT_READY_TIMEOUT_MILLISECONDS`), the viewer lifts the React splash (the build's own loading bar then shows),
leaves the bus disconnected, and logs one console warning naming the fix (build the player with the
`com.codewrx.webmessagebus` package). Posts stay queued and `Request` calls time out; scene changes remount the frame.
A late `bridge:ready` still connects.

## 11. Pointer lock with React menus

The overlay posts `bridge:pointer-lock` `{ wanted: false }` when its menu opens and `{ wanted: true }` when it closes;
the package sets `PointerLockWanted` and releases a locked cursor when it is not wanted. In-game menus do the same with
`WebMessageBus.SetPointerLockWanted(false)`.

## 12. UI — where HUD and menus go

- **Menus, dialogs, screens, the splash and the pause menu over the game** are React: `src/chrome/overlay.tsx` and the
  shared splash, exactly as on every game platform.
- **The in-game HUD and any 3D-world UI are the Unity player's own UI** — uGUI or UI Toolkit, drawn by the player.
- **Per-frame HUD values never cross the bridge** — speed, timers, bars and positions stay in the player and its UI.
  The bridge carries discrete events only. This is **Game UI Performance — ENFORCED** in `reference.md`.

## 13. Making it fast — `bt-optimize`

`bt-optimize`'s Unity → Web pass (`UniversalSkills/skills/bt-optimize/platforms/unity-web.md`) measures the running
`/play` page (the development-only `debug:stats` request gives frame time, main-thread time, draw calls, batches,
SetPass calls, triangles and the graphics API), surveys the scene, applies safe fixes to a working copy
`<Scene>_Optimized.unity` — never the source scene — and puts player-setting changes (WebGPU first with WebGL2 as the
fallback where the base build does not have it already, compression, code stripping) in a separate `Web_Optimized`
build profile, builds with
`UnityToolkit/Tools/build-webgl.sh`'s commands, and measures again. The project's default build profile and Player
Settings are never changed.

## 14. Checklist

- [ ] This is the Unity WebGL game platform (`src/unity/`, `com.codewrx.webmessagebus`), not a Babylon Toolkit exporter
      project — the BabylonJS game platform never builds a Unity player.
- [ ] The package was installed by the agent from https://github.com/codewrxai/UnityToolkit, pinned to a commit (§4);
      the `CodewrxBridge` WebGL template is selected and `AllowedOrigins` names the web app's origins (never `*` in a
      release player).
- [ ] The build is served with the §8 headers, in place or from the web app's `public/`, as the user prefers.
- [ ] Every scene the game opens is in the build's scene list; scene URLs are `…/index.html?scene=<SceneName>`.
- [ ] React and the game talk only through `GameManager.EventBus` (`OnMessage`, `PostMessage`, `Request`) and
      `WebMessageBus`; the page never calls C# by name.
- [ ] Menus are React (with `bridge:pointer-lock`); the HUD is uGUI / UI Toolkit; no per-frame value crosses the bridge.
