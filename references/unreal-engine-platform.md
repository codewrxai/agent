# Unreal Engine Game Platform (1.0.0)

**IMPORTANT. THIS DOCUMENT IS THE REFERENCE FOR THE UNREAL ENGINE WASM GAME PLATFORM. READ IT TO THE END BEFORE
PACKAGING, EMBEDDING OR BRIDGING AN UNREAL ENGINE GAME.**

Unreal Engine WASM is one of the four **game platforms** of the multi-platform stack: BabylonJS (the default),
ThreeJS, Unreal Engine WASM and Unity WebGL. All four share the same React app shell, landing page, splash, overlay,
navigation contract and message contract; the only real difference is what renders on the `/play` route. On this game
platform `/play` renders `UnrealSceneViewer`, which plays an **Unreal Engine 5.9+ project packaged for the engine's
Wasm platform** in an iframe, and the **`UnrealToolkit` plugin** is the message bridge between that game and React.

Settle the game platform first (`reference.md` › **Which game platform is this project**). A `.uproject` file, a
`src/unreal/` folder, or a request that says Unreal / UE5 / Blueprint / WASM export is this game platform.

| Read together with | For |
|---|---|
| `react-framework.md` | The React chrome every game platform shares (splash, overlay, router, navigation adapters) |
| `ui-design-system.md` | Where menus go, **Live HUD Values — ENFORCED**, **Per frame or not** |
| `project-installer.md` | Picking the starter by game platform (UnrealTemplate for Unreal Engine WASM) |
| The engine's own Wasm docs, `Engine/Platforms/Wasm/Docs/` in the engine install | `GettingStarted.md` (packaging), `PageContract.md` (page events, intro shell), `Deploy.md` (hosting headers), `Performance.md`, `SupportMatrix.md`, `Troubleshooting.md` |
| The engine's agent skills, `Engine/Platforms/Wasm/Skills/` | `web-deploy`, `web-perf-hillclimb`, `web-texture-sets` |

The engine's documents and skills are the source of truth for the Wasm platform itself — this document points at
them and never repeats them. What it adds is the web app, the bridge and the rules between them.

---

## 1. The pieces

| Piece | Where | What it is |
|---|---|---|
| UnrealTemplate | `StarterProjects/UnrealTemplate` | The React web app: `UnrealSceneViewer` in `/play`, `FrameMessageBus`, the scene list, a mock game |
| UnrealToolkit plugin | `UnrealToolkit/Plugins/UnrealToolkit` | Runtime module `UnrealToolkit`: the Blueprint and C++ message bus inside the game, its page shim, the optional intro shell |
| Test project | `UnrealToolkit/TestProject` | A small C++ project with three test levels and an echo actor (`AWebMessageEchoActor`), used to test and package the bridge |
| Tools | `UnrealToolkit/Tools/package-wasm.sh`, `UnrealToolkit/Tools/serve-export.sh` | The packaging and serving commands for the test project, repeatable |
| Engine | UE 5.9 installed build (on this Mac `/Volumes/External/UnrealEngine/UE_5.9`) | `RunUAT.sh BuildCookRun -platform=Wasm`, `serve.py`, the Wasm docs and skills |

## 2. Create a project

Copy `StarterProjects/UnrealTemplate` to a new folder, then:

```bash
npm install
npm run dev            # http://localhost:5173 — Home lists the mock game's three scenes
npm run build          # type-check and build into dist/
npm run lint
```

With no export configured, Home's scene buttons open the **mock game** (`dev/mock-game/`, served at `/mock-game/` by
`vite-mock-game.ts`): a plain page that plays the game side of the bridge with no engine, so the app runs and is
testable anywhere. `/play?scene=/mock-game/index.html?nobridge=1` plays it as an export built without the bridge.

### Layout

| Path | What it is |
|---|---|
| `src/unreal/system/viewer.tsx` | `BaseUnrealViewer`: the iframe, its `allow` list and focus |
| `src/unreal/system/unreal.tsx` | `UnrealSceneViewer`: bus, scene changer, splash, frame, overlay |
| `src/unreal/system/frame.ts` | The frame's attributes |
| `src/unreal/system/sceneload.ts` | Scene change rules (§8): `SceneChanger`, `parseSceneUrl`, `withLevel`, `SCENE_LOAD_MESSAGE` |
| `src/unreal/system/platform.tsx` | The router-agnostic navigation context |
| `src/unreal/globals.ts` | The engine-free `GameManager`: `EventBus`, `GlobalState`, `NavigateTo`, `RequestScene`, `PostProgressStatus` |
| `src/messaging/protocol.ts` | The message contract, identical in every multi-platform template |
| `src/messaging/FrameMessageBus.ts` | The host side of the bridge (identical in UnrealTemplate and UnityTemplate) |
| `src/config/scenes.ts` | The one place scenes are listed |
| `src/chrome/` | Splash, preloader, overlay (menus go here) |

`UnrealSceneViewer` keeps `BabylonSceneViewer`'s props (`fullPage`, `gameMode`, `sceneUrl`, `auxiliaryData`,
`allowQueryParams`, `enableCustomOverlay`), the navigation-state contract and the `key={generation}` remount. Its
`sceneUrl` is a scene URL of the export (§8).

## 3. Add the plugin to an Unreal project

1. Copy `UnrealToolkit/Plugins/UnrealToolkit` into `<Project>/Plugins/`, or point the `.uproject` at the
   folder that holds it with `"AdditionalPluginDirectories": ["<path>"]` (as the test project does).
2. Enable it in the `.uproject` (`{ "Name": "UnrealToolkit", "Enabled": true }`) and regenerate project files. C++
   modules that call it add `"UnrealToolkit"` to their dependencies.
3. Set **Project Settings → Plugins → Web Message Bus** (§6), at least `AllowedOrigins` for the web app's origin.

An export packaged without the plugin still plays in UnrealTemplate (§10); it just has no bridge.

## 4. The message contract and the handshake

Every message, both ways, is the Babylon Toolkit EventBus envelope from `src/messaging/protocol.ts`:

```typescript
{ source: "eventbus", message: "game:score", data?: …, binary?: ArrayBuffer, requestId?: number, replyTo?: number }
```

On the web side, `GameManager.EventBus` (`src/unreal/globals.ts`) is a `FrameMessageBus` while a game is mounted, with
the toolkit EventBus API — `OnMessage`, `PostMessage`, `RemoveHandler`, `ResetHandlers`, `Dispose` — plus `Request`.
It is built from the iframe and the game's origin, taken from the scene URL (`originOfSceneUrl`):

- It posts only to the frame's window, with the game's origin as the target — never `*` — and accepts only messages
  whose `event.source` is that window and whose origin is the game's origin.
- **Handshake.** When the plugin's page shim is installed, the game posts `bridge:ready` `{ protocol: 1 }`. The host
  answers `bridge:hello` `{ protocol, gameMode, auxiliaryData }`, which pins the host's origin in the game. Both sides
  then flush what they queued, in order: posts made before the handshake are never lost. `IsConnected` is true from
  then on; a late `bridge:ready` still connects.
- **Load events.** With `bForwardLoadEvents` on, the shim forwards the page's `ue-progress` as `OnLoadProgress`
  `{ progress: 0..100 }`, and `ue-exit` / `ue-error` as `bridge:exit` `{ code, message }`. `OnLoadComplete` is posted
  when the page's loading cover starts to lift (the intro shell's hand-off, so the React splash lifts onto a drawn
  game), with `ue-ready` as the fallback when the export has no intro shell. The React splash listens for `OnLoadProgress` / `OnLoadComplete` exactly as on every game
  platform.

| Message | Direction | Data |
|---|---|---|
| `bridge:ready` | game → host | `{ protocol: 1 }`, once, when the page shim is listening |
| `bridge:hello` | host → game | `{ protocol: 1, … }`; pins the host's origin, then queued posts flush |
| `OnLoadProgress` / `OnLoadComplete` | game → host | `{ progress }` / none |
| `bridge:exit` | game → host | `{ code, message }` |
| `bridge:pointer-lock` | host → game | `{ wanted }` (§11) |
| `bridge:open-level` | host → game | `{ level }`, for example `"/Game/Maps/Lvl_Test02"`; as a request it is answered with `{ level, accepted }` |
| `bridge:level-changed` | game → host | `{ level }`, after every map load |
| `debug:stats` (request) | host → game | Development builds only: `{ frameTimeMilliseconds, drawCalls, primitivesDrawn, drawCallsSource, primitivesSource }` (`FWebMessageBusStats`). On the web the draw count comes from the WebGPU renderer when the page link carries `-WebGPUStats=N` (`drawCallsSource: "webgpu"`), else from a scene count (`"scene"`) |

Game code never posts the `bridge:*` names; the plugin and the host own them.

## 5. The Blueprint API

Get the bus with **Get Game Instance Subsystem → Web Message Bus** (C++: `UWebMessageBus::Get(WorldContextObject)`).
`UWebMessageBus` is a `UGameInstanceSubsystem`, so it — and every subscription the game instance makes — survives level
changes.

| Node (C++ name) | Purpose |
|---|---|
| **Post Message** (`PostMessage(FName MessageName, FWebMessageValue Data)`) | Post any value |
| **Post Text** / **Post Number** / **Post Boolean** (`PostText`, `PostNumber`, `PostBoolean`) | Post one typed value without building a JSON value |
| **Post Struct** (`PostStruct`, wildcard pin) | Post any Blueprint or C++ struct as a JSON object |
| **Post Bytes** (`PostBytes(FName MessageName, FWebMessageValue Data, TArray<uint8> Bytes)`) | Post binary beside the data |
| **Subscribe** (`Subscribe(FName MessageName, FOnWebMessage Handler)` → `FWebMessageSubscription`) / **Unsubscribe** (`Unsubscribe`) | Per-name subscription |
| **Reply** (`Reply(FWebMessage Request, FWebMessageValue Data)`) | Answer a request from the host |
| **Request Message** (latent `UWebMessageRequestAction`: `OnReply`, `OnTimeout`) | Ask the host and wait for the answer |
| **Is Host Connected** (`IsHostConnected`, pure), **On Host Connected** (`OnHostConnected`, event) | Handshake state |
| **Set Pointer Lock Wanted** (`SetPointerLockWanted(bool bWanted)`) | Let the page take or release the pointer, for in-game menus |

**Typed values.** `FWebMessageValue` is one JSON value. Make one with **Make Web Message Text**, **Make Web Message Number**,
**Make Web Message Boolean**, **Make Web Message Array**, **Make Web Message Object** or **Parse Web Message JSON**; read one with the pure nodes `AsText`, `AsNumber`, `AsBoolean`,
`IsNull`, `GetField`, `GetElement`, `GetLength`, **To JSON String** and `ToStruct` (wildcard pin; field names match
case-insensitively). These live in `UWebMessageValueLibrary`.

**A received message** is an `FWebMessage`: `MessageName`, `Data` (an `FWebMessageValue`), `Bytes`, `RequestId`
(above zero on a request — pass the message to **Reply**) and `ReplyTo`.

**Structs.** **Post Struct** turns any struct into a JSON object field by field; **To Struct** fills a struct from an
object value. A struct is the tidy way to send a record (a score card, a loadout) without building the object by hand.

**The listener component.** `UWebMessageListenerComponent` (**Web Message Listener**): set `MessageName` and bind
`OnMessage`. It subscribes on BeginPlay and unsubscribes on EndPlay, so it re-subscribes by itself when a level change
spawns its actor again — for designers who want a component instead of a **Subscribe** call.

**C++ extras.** `SubscribeNative`, `PostStructValue<TStruct>`, `SendRequest` / `CancelRequest`.

### Worked example — game → host

The game tells React the score whenever it changes (a discrete event, posted once):

- Blueprint: on the score-changed event → **Get Game Instance Subsystem (Web Message Bus)** → **Post Struct**
  (`MessageName` `game:score`, `Struct` a `ScoreCard` struct with `Score` and `Lap`).
- C++:

  ```cpp
  if (UWebMessageBus* Bus = UWebMessageBus::Get(this))
  {
      Bus->PostNumber(TEXT("game:score"), CurrentScore);
  }
  ```

React receives it in the overlay:

```tsx
useEffect(() => {
    const handleScore = (data: MessageData): void => setScore(data as number);
    GameManager.EventBus.OnMessage("game:score", handleScore);
    return () => GameManager.EventBus.RemoveHandler("game:score", handleScore);
}, []);
```

### Worked example — host → game

React's menu pauses the game:

```typescript
GameManager.EventBus.PostMessage("game:pause", { paused: true });
```

- Blueprint: on BeginPlay → **Subscribe** (`MessageName` `game:pause`, `Handler` a custom event taking a
  `Web Message`) → in the event: **Get Field** (`Data`, `paused`) → **As Boolean** → **Set Game Paused**. Or add a
  **Web Message Listener** component with `MessageName` `game:pause` and bind its `On Message`.
- C++:

  ```cpp
  PauseSubscription = Bus->SubscribeNative(TEXT("game:pause"), FWebMessageNativeHandler::CreateUObject(this, &AMyGameMode::HandlePause));

  void AMyGameMode::HandlePause(const FWebMessage& Message)
  {
      const bool bPaused = UWebMessageValueLibrary::AsBoolean(UWebMessageValueLibrary::GetField(Message.Data, TEXT("paused")));
      UGameplayStatics::SetGamePaused(this, bPaused);
  }
  ```

### Requests

Host asks, game answers — the test project's `AWebMessageEchoActor` answers `demo:ping` this way, and the overlay's
**Ping** button calls it:

```typescript
const reply = await GameManager.EventBus.Request<{ pong: boolean }>("demo:ping");   // rejects after 5000 ms
```

Game side: **Subscribe** to `demo:ping` → in the handler, **Reply** (`Request` = the received message, `Data` =
**Make Web Message Object** `{ pong: true }`). The reply repeats the request's `requestId` in `replyTo`.

Game asks, host answers: **Request Message** (`MessageName` `profile:get`) → `On Reply` gets the answer's
`FWebMessage`, `On Timeout` fires after `RequestTimeoutSeconds` (or the node's own `TimeoutSeconds`). The host answers
from a handler with the envelope's `requestId`.

### Binary

**Post Bytes** sends a `TArray<uint8>` beside the data; the page receives it as a transferred `ArrayBuffer` in
`envelope.binary` — never base64:

```typescript
GameManager.EventBus.OnMessage("replay:chunk", (data, envelope) => {
    const bytes: Uint8Array = new Uint8Array(envelope.binary ?? new ArrayBuffer(0));
});
// Host → game: the buffer is transferred (detached here) and arrives in the message's Bytes.
GameManager.EventBus.PostMessage("save:upload", { slot: 1 }, saveFileBuffer);
```

### How the plugin moves data

Everything the game posts in one frame is serialized once to UTF-8 at the end of the frame (real byte lengths, so
non-ASCII text is safe) and handed to the browser's main thread in one asynchronous call: **the game thread never
waits**. Inbound messages go through a lock-free queue the game thread drains at the start of each frame; only the
subscribers of that message name are called. The build is wasm64 with memory growth; the shim converts pointers that
arrive as numbers or `BigInt` and reads the heap through the module's current view on every call.

## 6. Settings and origin rules

**Project Settings → Plugins → Web Message Bus** (`UWebMessageBusSettings`, saved in `Config/DefaultGame.ini` under
`[/Script/UnrealToolkit.WebMessageBusSettings]`):

| Setting | Default | Meaning |
|---|---|---|
| `AllowedOrigins` | empty | Origins of the pages allowed to embed the game, for example `+AllowedOrigins=http://localhost:5173`. Empty: only the game page's own origin. `*` allows any page and is **refused in Shipping builds**. An origin is `scheme://host[:port]`, no path |
| `RequestTimeoutSeconds` | 5 | How long **Request Message** waits before `On Timeout` |
| `bForwardLoadEvents` | true | Forward `ue-progress` / `ue-ready` / `ue-exit` / `ue-error` to the host (§4) |
| `bHandleOpenLevelRequests` | true | Open levels on `bridge:open-level` and post `bridge:level-changed` (§8) |

The shim drops any message whose `event.source` is not the parent window or whose origin is not allowed, **before
anything is copied into WebAssembly memory**. The game posts only to its parent, at the origin pinned by the handshake.
**The page can never call a Blueprint function by name** — it can only post messages the game subscribed to. Never add
a "call any function" message; give each action its own message name and subscription.

## 7. The editor loopback

In Play In Editor, `-game` runs and desktop builds the bridge runs as a loopback host: posts are written to the log
(`LogUnrealToolkit: Posted …`), the handshake is answered at once (`OnHostConnected` fires), and inbound messages come
from the console command `WebMessageBus.Inject <MessageName> <json>`:

```
WebMessageBus.Inject game:pause {"paused":true}
WebMessageBus.Inject bridge:open-level {"level":"/Game/Maps/Lvl_Test02"}
```

On a command line, `-ExecCmds` turns single quotes into double quotes:
`-ExecCmds="WebMessageBus.Inject game:pause {'paused':true}"`. Test Blueprints this way before packaging; the plugin's
automation tests run headless with `-ExecCmds="Automation RunTests UnrealToolkit; Quit"` (`UnrealToolkit/README.md`).

## 8. Packaging, serving and multi-scene games

### Package

Packaging is the engine's recipe (`Engine/Platforms/Wasm/Docs/GettingStarted.md`): a C++ project, emscripten from the
engine's SDK check (`RunUAT.sh Turnkey -command=VerifySdk -platform=Wasm`), then:

```bash
Engine/Build/BatchFiles/RunUAT.sh BuildCookRun -project=<abs>/<Project>.uproject -platform=Wasm \
    -clientconfig=Development -build -cook -stage -pak -iostore -package \
    -archive -archivedirectory=<abs>/<OutputFolder> -unattended -utf8output
```

`UnrealToolkit/Tools/package-wasm.sh` holds this command for the test project (output `UnrealToolkit/Export/Wasm`;
extra switches pass through, for example `-skipcook`). Package into an output folder of the Unreal side — **never
inside the web app**. If you were told an Unreal project is read-only, never write into it or save an asset there.

### Serve — in place

The packaged folder is **served where it is**, never copied into `public/` or `src/` of the web app. The engine's
server sends every header the game needs:

```bash
python3 <UE>/Engine/Platforms/Wasm/Build/Tools/web/serve.py --root <OutputFolder>/Wasm --port 8900
sh UnrealToolkit/Tools/serve-export.sh            # the same for the test project, http://localhost:8900/index.html
```

Then point the web app at it and list its levels (or put both in a `.env.<mode>` file and run `npx vite --mode <mode>`;
`.env.firstperson` is an example for an export of Unreal's First Person template):

```bash
VITE_SCENE_BASE_URL=http://localhost:8900/index.html \
VITE_SCENE_LIST="Level 1|/Game/Maps/Lvl_Test01,Level 2|/Game/Maps/Lvl_Test02,Level 3|/Game/Maps/Lvl_Test03" \
npm run dev
```

In production host the packaged folder with the headers in §9 (the engine ships ready rules for nginx, Apache, IIS,
Netlify and Cloudflare in `Engine/Platforms/Wasm/Build/Tools/deploy/templates/`, and the `web-deploy` skill) and set
`VITE_SCENE_BASE_URL` to its `index.html`.

### Scene URLs

A **scene URL** on this game platform is the export's `index.html` plus the start level:
`…/index.html?args=/Game/<path-to-level>`. `src/config/scenes.ts` is the one place scenes are listed
(`VITE_SCENE_LIST` = `Name|/Game/Path,Name|/Game/Path`); Home shows one button per scene and the overlay menu lists
them too.

**Cook every level.** List every level the game may open in `MapsToCook` (`Config/DefaultGame.ini`,
`[/Script/UnrealEd.ProjectPackagingSettings]`). The bridge refuses a level that is not in the cooked map list.

**Late chunks.** To download levels on demand, split them into chunks with Primary Asset Labels and
`bGenerateChunks=True`: chunk 0 is the start-up download; higher chunks are "late" on the Wasm platform and are fetched
after the game is ready. `UnrealToolkit/TestProject/Scripts/build_test_levels.py` shows the set-up, run headless with
`UnrealEditor-Cmd … -run=pythonscript -script=… -EnablePlugins=PythonScriptPlugin,EditorScriptingUtilities -unattended
-nosplash -nullrhi`.

### Changing scene without a reload

`src/unreal/system/sceneload.ts` (`SceneChanger`) decides:

- **Same export, bridge connected:** the frame stays. The host posts `bridge:open-level` `{ level }`; the plugin opens
  it with `UGameplayStatics::OpenLevel` (only cooked levels; switch it off with `bHandleOpenLevelRequests`), and the
  splash shows until the game posts `bridge:level-changed` `{ level }`.
- **A different export, or no bridge:** the frame is created again with the new scene URL.

From the game, post `SceneLoad` with `{ level }` (another level of this export) or `{ sceneUrl }`; from React code,
call `GameManager.RequestScene(url)`.

```cpp
// Game → host: ask for the next level; the host decides between open-level and a remount.
TMap<FString, FWebMessageValue> Fields;
Fields.Add(TEXT("level"), FWebMessageValue::FromText(TEXT("/Game/Maps/Lvl_Test02")));
Bus->PostMessage(TEXT("SceneLoad"), FWebMessageValue::FromObject(Fields));
```

## 9. Isolation headers

The export runs on wasm threads, which need `SharedArrayBuffer`, which needs a cross-origin isolated page — and inside
an iframe **both** pages must be isolated (`Engine/Platforms/Wasm/Docs/Deploy.md` §1):

| Where | Header or attribute |
|---|---|
| The web app (`vite.config.ts` in dev and preview; your host in production) | `Cross-Origin-Opener-Policy: same-origin`, `Cross-Origin-Embedder-Policy: credentialless` (or `require-corp`) |
| The frame (`src/unreal/system/viewer.tsx`) | `allow="cross-origin-isolated; fullscreen; gamepad; autoplay"` |
| The export's host, every file | `Cross-Origin-Resource-Policy: cross-origin`, plus COOP / COEP on `index.html` and `sw.js`; byte ranges answered 206; no on-the-fly compression of containers, wasm or scripts; `Content-Type: application/wasm` for `.wasm`. On another origin than the page, also `Access-Control-Allow-Origin` and `Access-Control-Expose-Headers: Content-Range` |

Without `Cross-Origin-Resource-Policy: cross-origin` the browser blocks the frame **with no message**. `serve.py` sends
all of it.

## 10. An export without the bridge

UnrealTemplate does not require the plugin. When the frame has loaded and no `bridge:ready` arrives within 4 seconds
(`DEFAULT_READY_TIMEOUT_MILLISECONDS`), the viewer lifts the React splash (the export's own loading cover then shows),
leaves the bus disconnected, and logs one console warning naming the fix (package with the UnrealToolkit plugin).
Posts stay queued and `Request` calls time out; scene changes remount the frame. A late `bridge:ready` still connects.

## 11. The intro shell and pointer lock

**Intro shell (optional).** `UnrealToolkit/Plugins/UnrealToolkit/Resources/Wasm/shell/unreal-toolkit-shell.js`
registers with the page's intro-shell slot (`ue.shell.register`, `hideLoader: true`), hides the page's own loader,
draws nothing, and posts the page's download and start-up progress to the host as `OnLoadProgress` before the engine
starts — so the React splash is the only splash the player sees. The bridge shim takes over once the game starts. To
use it, copy it to `<Project>/Build/Wasm/Template/shell/` and set in `Platforms/Wasm/Config/WasmEngine.ini`:

```ini
[/Script/WasmTargetPlatform.WasmTargetSettings]
IntroShellScript=shell/unreal-toolkit-shell.js
```

**Pointer lock with React menus.** A first-person game locks the pointer; a React menu needs it back. The overlay
posts `bridge:pointer-lock` `{ wanted: false }` when its menu opens and `{ wanted: true }` when it closes. The shim
gates the page's `Module.ueWebPage`: the pointer is captured only while the game wants it **and** the host allows it,
and a release from the host is flagged as intentional, so the engine does not treat it as a lost lock or send Escape. In-game (UMG) menus do the same from
Blueprint with **Set Pointer Lock Wanted**.

## 12. UI — where HUD and menus go

- **Menus, dialogs, screens, the splash and the pause menu over the game** are React: `src/chrome/overlay.tsx` and the
  shared splash, exactly as on every game platform.
- **The in-game HUD and any 3D-world UI are the game's own UMG**, drawn in the Unreal game view.
- **Per-frame HUD values never cross the bridge** — speed, timers, bars and positions stay in the game and its UMG. The
  bridge carries discrete events only (score after it changes, a menu opening, a level finishing). This is **Game UI
  Performance — ENFORCED** in `reference.md`.

## 13. Making it fast — `bt-optimize`

`bt-optimize`'s Unreal → WASM pass (`UniversalSkills/skills/bt-optimize/platforms/unreal-wasm.md`) measures the running
`/play` page (the development-only `debug:stats` request gives frame time, draw calls and primitives drawn), surveys
the level, applies safe fixes to a working copy of the level — never the source — packages with
`UnrealToolkit/Tools/package-wasm.sh`'s command, and measures again. It builds on the engine's
`Engine/Platforms/Wasm/Docs/Performance.md` and the `web-perf-hillclimb` skill rather than repeating them. Nanite,
virtual shadow maps and hardware ray tracing are not supported on the web tiers (`SupportMatrix.md`) — design levels
without them.

## 14. Checklist

- [ ] The project is Unreal Engine WASM (§ markers above) and the export is packaged for the Wasm platform.
- [ ] The `UnrealToolkit` plugin is enabled and `AllowedOrigins` names the web app's origin (never `*` in Shipping).
- [ ] The export is served in place with the §9 headers — never copied into the web app.
- [ ] Every level the game opens is in `MapsToCook`; scene URLs are `…/index.html?args=/Game/<level>`.
- [ ] React and the game talk only through `GameManager.EventBus` (`OnMessage`, `PostMessage`, `Request`) and the
      Blueprint nodes; the page never calls a Blueprint function by name.
- [ ] Menus are React (with `bridge:pointer-lock`); the HUD is UMG; no per-frame value crosses the bridge.
