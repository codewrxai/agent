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
| The engine's agent skills, `Engine/Platforms/Wasm/Skills/` | `web-texture-sets` (when the game is for phones too — §8, Phones and tablets), `web-deploy` (before hosting), `web-perf-hillclimb` |

The engine's documents and skills are the source of truth for the Wasm platform itself — this document points at
them and never repeats them. What it adds is the web app, the bridge and the rules between them.

**Read the engine before you state a limit — ENFORCED.** Never tell the user that Unreal's web export "can't" do
something, or that a device is unsupported, before you have searched `Engine/Platforms/Wasm/` (`Docs/`, `Skills/`,
`Source/Developer/WasmTargetPlatform/Public/WasmTargetSettings.h`) for it. A beginner has no way to know the answer is
wrong. The mistake this rule comes from: a desktop-only package was handed over with "phones can't run it", while the
engine ships a skill for exactly that.

**Phones are the project's choice — always say which devices a build is for.** A plain `BuildCookRun -platform=Wasm` makes
desktop (BC) textures only, and most phones refuse it. That is the default, and right for many games. Phones are a second
cook (§8 › **Phones and tablets**, with its cost). Add it when the user asks for phones, tablets, iPhone, Android or "every
device", or the project already has it; otherwise build for computers. When you hand over a build, say in one line which
devices it runs on and that phones can be added, so a beginner knows the choice exists. codewrx's own Under Construction
starter scene always has both.

---

## 1. The pieces

| Piece | Where | What it is |
|---|---|---|
| UnrealTemplate | `StarterProjects/UnrealTemplate` | The React web app: `UnrealSceneViewer` in `/play`, `FrameMessageBus`, the scene list, a mock game |
| UnrealToolkit plugin | `UnrealToolkit/Plugins/UnrealToolkit` in the public repo https://github.com/codewrxai/UnrealToolkit | Runtime module `UnrealToolkit`: the Blueprint and C++ message bus inside the game, its page shim, the optional intro shell |
| Test project | `UnrealToolkit/TestProject` (same repo) | A small C++ project with three test levels and an echo actor (`AWebMessageEchoActor`), used to test and package the bridge |
| Tools | `UnrealToolkit/Tools/build-level.sh` + `build_level.py`, `package-wasm.sh`, `serve-export.sh` (same repo) | Headless level building from a JSON scene file (any project; a companion project through `codewrx unreal build-level` / `unreal_project` `build_level`, §8), and the packaging and serving commands for the test project, repeatable |
| Desktop Client Bridge | `codewrx unreal …` in a terminal; the App Builder's `unreal_*` tools through the paired helper | The companion Unreal project, its editor's MCP server, packaging and serving — one path for both clients (§14) |
| Engine | UE 5.9 installed build (on this Mac `/Volumes/External/UnrealEngine/UE_5.9`) | `RunUAT.sh BuildCookRun -platform=Wasm`, `serve.py`, the Wasm docs and skills, the editor's MCP server and toolsets |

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

### Multiplayer

Multiplayer on this game platform is Unreal's own networking (replication, its online subsystems, or any plugin the
Unreal project builds in). The toolkit's networked game server (`networking.md` §11.2) is not used here: UnrealTemplate
has no `server/` folder and no `npm run game-server`, and none is to be added. Player services and the room hand-over
still come from the Discord Game Client (`game-client.md`), called through the bridge.

## 3. Add the plugin to an Unreal project

The plugin is public: **https://github.com/codewrxai/UnrealToolkit**, folder `Plugins/UnrealToolkit` (UE 5.9 or newer,
the first engine with the Wasm platform). When a user asks for the bridge, the companion plugin or "connect my Unreal
game to the web app", **the agent installs it end to end** — download, enable, settings, build, test — and reports what
it did. Never hand the user a list of files to copy. Run every command from the terminal; the editor never needs to
open.

1. **Find the project and the engine.** `<Project>` is the folder holding the `.uproject`. `UE_ROOT` comes from the
   `.uproject`'s `EngineAssociation`: a version (`"5.9"`) is the launcher install (macOS `/Users/Shared/Epic Games/UE_5.9`,
   Windows `C:\Program Files\Epic Games\UE_5.9`); a GUID is a source or custom build listed under `[Installations]` in
   `~/Library/Application Support/Epic/UnrealEngine/Install.ini` (macOS) or in the registry key
   `HKCU\Software\Epic Games\Unreal Engine\Builds` (Windows). No 5.9+ engine → stop and say so.

   **An engine on another volume** (an external disk, `/Volumes/External/UnrealEngine/UE_5.9`) has no launcher folder
   under `/Users/Shared/Epic Games`; it is registered only in `Install.ini` (Linux: `~/.config/Epic/UnrealEngine/Install.ini`),
   one line per engine under `[Installations]`, `<GUID>=<engine root>`, and a project made with it carries that GUID
   as its `EngineAssociation`. Read `Install.ini` before concluding there is no engine; `codewrx unreal engines` lists
   every engine it finds there and in the launcher folders. Nothing registered → pass the root with `--unreal <root>`.

   **Check that the engine has the Wasm target platform** before anything that packages. It is an optional component
   (the launcher's `platform_Wasm` install option, like Android or iOS), and a launcher update can leave it
   unselected — the engine then opens and builds the editor normally but cannot package for the web. It is installed
   when `$UE_ROOT/Engine/Platforms/Wasm/Build/Tools/web/serve.py` and `$UE_ROOT/Engine/Platforms/Wasm/Docs/GettingStarted.md`
   exist. When they do not, **warn the user** in one message and start no packaging job:

   > ⚠️ Your Unreal Engine <version> does not have the **Wasm target platform** installed, so it cannot package web
   > builds. Enable it in the Epic Games Launcher: **Unreal Engine → Library → <version> ▾ → Options → Target
   > Platforms → tick Wasm → Apply**, and let the download finish. (A source build: build its Wasm platform.)

   Editor work (levels, Blueprints, the plugin's tests) does not need it, so carry on with that and package once the
   user has enabled it.
2. **Download only the plugin folder** (no git needed; `tar` and `curl` ship with macOS and Windows 10+):

   ```bash
   mkdir -p "<Project>/Plugins"
   curl -fsSL https://codeload.github.com/codewrxai/UnrealToolkit/tar.gz/refs/heads/main \
     | tar -xz -C "<Project>/Plugins" --strip-components=2 UnrealToolkit-main/Plugins/UnrealToolkit
   ```

   It lands at `<Project>/Plugins/UnrealToolkit/UnrealToolkit.uplugin`. To pin a version, put a commit in place of
   `refs/heads/main` (`git ls-remote https://github.com/codewrxai/UnrealToolkit.git HEAD` gives the latest) and the same
   commit in place of `main` in the archive's folder name, `UnrealToolkit-<commit>/Plugins/UnrealToolkit`. If the folder already exists, compare its `VersionName` and replace
   the whole folder only to upgrade — never merge two copies. Working on the plugin itself: clone the repository and point
   the `.uproject` at it with `"AdditionalPluginDirectories": ["<path>/UnrealToolkit/Plugins"]` instead (as the test
   project does).
3. **Enable it in the `.uproject`** — a JSON edit that keeps every other entry:

   ```bash
   node -e '
   const fs = require("fs");
   const projectFile = process.argv[1];
   const project = JSON.parse(fs.readFileSync(projectFile, "utf8"));
   project.Plugins = project.Plugins ?? [];
   const pluginEntry = project.Plugins.find((plugin) => plugin.Name === "UnrealToolkit");
   if (pluginEntry) pluginEntry.Enabled = true;
   else project.Plugins.push({ Name: "UnrealToolkit", Enabled: true });
   fs.writeFileSync(projectFile, JSON.stringify(project, null, "\t") + "\n");
   ' "<Project>/<Name>.uproject"
   ```

   C++ modules that call the bus add `"UnrealToolkit"` to `PublicDependencyModuleNames` in their `.Build.cs`.
4. **Allow the web app's origins** in `<Project>/Config/DefaultGame.ini` (§6). Add the section once; each origin on its
   own line and **quoted** — Unreal's ini parser cuts an unquoted value at `//`:

   ```ini
   [/Script/UnrealToolkit.WebMessageBusSettings]
   +AllowedOrigins="http://localhost:5173"
   +AllowedOrigins="https://<where the web app is deployed>"
   ```

   `http://localhost:5173` is UnrealTemplate's dev server; add every origin the app is served from. Never `*`.
5. **Build the editor with the plugin.** A C++ project (it has a `Source/` folder) builds its editor target; a
   Blueprint-only project builds the engine's editor target for the project, which compiles the plugin into
   `<Project>/Plugins/UnrealToolkit/Binaries`:

   ```bash
   "$UE_ROOT/Engine/Build/BatchFiles/Mac/Build.sh" <Name>Editor Mac Development -Project="<absolute .uproject>" -WaitMutex   # C++ project
   "$UE_ROOT/Engine/Build/BatchFiles/Mac/Build.sh" UnrealEditor Mac Development -Project="<absolute .uproject>" -WaitMutex  # Blueprint-only
   ```

   Windows: `Engine\Build\BatchFiles\Build.bat` with `Win64`; Linux: the same script under `BatchFiles/Linux` with `Linux`.
6. **Prove it** with the plugin's own automation tests, headless:

   ```bash
   "$UE_ROOT/Engine/Binaries/Mac/UnrealEditor-Cmd" "<absolute .uproject>" \
     -ExecCmds="Automation RunTests UnrealToolkit; Quit" -nullrhi -unattended -nosplash -ReportExportPath="<scratch folder>"
   ```

   Every `UnrealToolkit` test in `<scratch folder>/index.json` must report success — except
   `UnrealToolkit.Level.OpenLevelRequest` and `UnrealToolkit.Level.SubscriptionsSurvive`, which open the test
   project's own `Lvl_Test02` / `Lvl_Test03` and so fail in any other project. Report those two as not applicable,
   never as passed.
7. **Package and play** (§8): package for Wasm, serve it, point UnrealTemplate at it; the overlay's Ping answers once
   the bridge is connected.

Report the plugin version (or commit), the files changed (`<Project>/Plugins/UnrealToolkit/`, the `.uproject`,
`Config/DefaultGame.ini`, any `.Build.cs`) and the test result. An export packaged without the plugin still plays in
UnrealTemplate (§10); it just has no bridge.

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
| `AllowedOrigins` | empty | Origins of the pages allowed to embed the game, for example `+AllowedOrigins="http://localhost:5173"` (quoted: unquoted, the value is cut at `//`). Empty: only the game page's own origin. `*` allows any page and is **refused in Shipping builds**. An origin is `scheme://host[:port]`, no path. A page that is not listed still shows the game, but only after the host page's wait for the bridge, and its buttons and messages do nothing. A subdomain pattern `scheme://*.domain` (for example `https://*.webcontainer-api.io`, no port) is honoured in Development packages only: at start-up the game resolves it against its real parent (`location.ancestorOrigins[0]`) and keeps only that exact origin; Shipping drops it like `*` |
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

## 8. Levels, packaging, serving and multi-scene games

### Build a level headless

An agent builds and edits levels with no editor window and no GPU: it writes a **scene file** (JSON), and
`UnrealToolkit/Tools/build_level.py` builds it in `UnrealEditor-Cmd -run=pythonscript -nullrhi` (about 15 seconds).

- **A companion project (§14) — through the bridge.** `codewrx unreal build-level <abs>/scene.json [--overwrite --yes]` in a
  terminal; `unreal_project` `build_level` with the scene object in the App Builder. The result's first line is
  `Headless (no editor window): …`; the verdict is the `BUILDLEVEL DONE` line. A first headless run builds the
  project's editor modules first, and stale modules are rebuilt once.
- **Any other project — `build-level.sh`.** The tools are in the public repo; for another project copy `Tools/` from
  it and pass the project's `.uproject`. The project's editor modules must be compiled first (§3; a commandlet with
  stale modules exits).
- **One project, one engine process.** A headless job is refused (`OPEN_EDITOR`) while any Unreal Editor or
  `UnrealEditor-Cmd` holds the project. With an editor open, build through its MCP tools (§14), or stop it first.

```bash
codewrx unreal build-level <abs>/scene.json [--overwrite --yes] [--project <Name>] # a companion project (which one: §14)
sh UnrealToolkit/Tools/build-level.sh <abs>/scene.json [<abs>/<Project>.uproject]   # default: the test project
```

```json
{
  "level": "/Game/Maps/Lvl_Arena",
  "materials": {
    "Floor": { "color": [0.06, 0.07, 0.10], "roughness": 0.85 },
    "Gold":  { "color": [1.0, 0.72, 0.25], "roughness": 0.3, "metallic": 1.0 }
  },
  "actors": [
    { "type": "mesh", "name": "Floor", "mesh": "plane", "material": "Floor", "scale": [40, 40, 1] },
    { "type": "mesh", "name": "Orb", "mesh": "sphere", "material": "Gold", "location": [0, 0, 350], "scale": 3 },
    { "type": "sun", "name": "Sun", "rotation": [-40, 120, 0], "intensity": 7, "color": [1, 0.9, 0.8] },
    { "type": "skyLight", "name": "SkyLight" },
    { "type": "fog", "name": "Fog", "density": 0.035, "color": [0.25, 0.35, 0.6] },
    { "type": "pointLight", "name": "Glow", "location": [0, 0, 650], "intensity": 8000, "radius": 1500 },
    { "type": "camera", "name": "ViewCamera", "location": [-1800, -1400, 900], "rotation": [-18, 38, 0] },
    { "type": "playerStart", "name": "PlayerStart", "location": [-1800, -1400, 700] },
    { "type": "class", "name": "Echo", "class": "/Script/TestProject.WebMessageEchoActor", "location": [0, 0, 100] }
  ]
}
```

- **Units are Unreal's:** centimetres, Z up, `rotation` = `[pitch, yaw, roll]` in degrees, `scale` a number or
  `[x, y, z]`. The basic shapes (`cube`, `sphere`, `cylinder`, `cone`, `plane`) are 1 m; any static mesh asset path works
  too (`/Game/Props/SM_Crate.SM_Crate`).
- **Materials** in `"materials"` become colour instances (`MI_<Level>_<Name>`, in `assetFolder`, default
  `/Game/Levels/<Level>`) of one base material the tool creates once (`/Game/UnrealToolkit/Materials/M_ToolkitColor`:
  Color, Roughness, Metallic). An actor's `material` may also be a material asset path.
- **Types:** `mesh`, `sun`, `skyLight`, `fog`, `pointLight`, `spotLight` (`coneAngle`), `camera` (player 0 views through
  it, no 16:9 letterbox; `fieldOfView`), `playerStart`, and `class` — any native (`/Script/Module.Class`) or Blueprint
  (`/Game/…/BP_Name.BP_Name_C`) actor, with `properties` set by snake_case name.
- **`"mode": "replace"`** (default) starts from an empty level, creating it if needed. **`"mode": "edit"`** keeps the
  level's actors: an actor whose `name` matches an existing label replaces it, and `"remove": ["Label", …]` deletes
  actors. Running the same scene file again gives the same level, so iterate by editing the file. Through the bridge,
  `replace` over a level whose `.umap` exists is refused (`EXISTING_LEVEL`, nothing runs) unless `overwrite: true`
  (`--overwrite`) is sent, which asks the user first (`--yes` locally); `edit` needs no flag.
- **Cooked by default:** the level is added to `MapsToCook` (`"cook": false` to skip), so the next package includes it.
- **No SkyAtmosphere:** the web renderers draw it only through a sky mesh with an IsSky material and otherwise print an
  on-screen warning. Height fog gives the sky its colour, and the sky light captures once at load.
- **Result:** one `BUILDLEVEL ok …` line per material and actor, then `BUILDLEVEL DONE ok level=… total=<actors>`. The
  script exits 0 only on `DONE ok`; on `BUILDLEVEL DONE failed: <reason>` nothing is saved. The full editor log is
  `BUILD_LEVEL_LOG` (default a temporary file, path printed).
- **Then:** package (below), serve, and open `…/index.html?args=/Game/Maps/Lvl_Arena`; capture it with `bt-cdp.mjs` and
  judge it. For a level that needs more than the scene file covers (landscape, foliage, Blueprint graphs, sequences),
  write an editor Python script in the same style (`unreal.EditorActorSubsystem`, `unreal.LevelEditorSubsystem`,
  `unreal.EditorAssetLibrary`). On a companion project the bridge runs it headless:
  `codewrx unreal run-script <abs>/script.py [--timeout <s>] --yes`, or `unreal_project` `run_script` with the
  `source` (`timeoutSeconds` 10–3600, default 600) — both need **Allow scripts**. A fixed runner runs the script and
  prints `BRIDGESCRIPT DONE ok`, or the traceback as `BRIDGESCRIPT TRACE` lines and then `BRIDGESCRIPT DONE failed`;
  that line is the verdict, never the exit code. The output is the script's `LogPython` lines (`print`,
  `unreal.log`). On another project run it with the same `UnrealEditor-Cmd … -run=pythonscript -script=<abs>.py
  -EnablePlugins=PythonScriptPlugin,EditorScriptingUtilities -unattended -nosplash -nullrhi` command.
  `UnrealToolkit/TestProject/Scripts/build_test_levels.py` is a worked example.

### Bring in a model made in Blender

Blender is the modeling software here too; the Unreal project receives the result. In a companion project (§14) the
`.blend` sources go in `Blender/` and the GLBs in `Blender/Export/`, both at the project's root, outside `Content/`.

1. **Export from headless Blender** (`unity-blender-cli.md`) to `Blender/Export/<Model>.glb` — in the App Builder
   `blender_run_script` in the Unreal project, with that path as an output.
2. **Import it with an editor Python script, headless** (`codewrx unreal run-script` / `unreal_project` `run_script`,
   above). It raises an error when the model is missing, so the verdict line tells the truth:

   ```python
   import os
   import unreal

   MODEL_NAME = "Crate"
   MODELS_FOLDER = "/Game/Models"

   project_folder = unreal.Paths.convert_relative_path_to_full(unreal.Paths.project_dir())
   task = unreal.AssetImportTask()
   task.filename = os.path.join(project_folder, "Blender", "Export", MODEL_NAME + ".glb")
   task.destination_path = MODELS_FOLDER
   task.automated = True
   task.replace_existing = True
   task.save = True
   unreal.AssetToolsHelpers.get_asset_tools().import_asset_tasks([task])
   unreal.EditorAssetLibrary.save_directory(MODELS_FOLDER)

   asset_paths = unreal.EditorAssetLibrary.list_assets(MODELS_FOLDER + "/" + MODEL_NAME, recursive=True)
   meshes = [path for path in asset_paths if isinstance(unreal.EditorAssetLibrary.load_asset(path), unreal.StaticMesh)]
   if not meshes:
       raise RuntimeError("No static mesh was imported from " + task.filename)
   print("Imported", meshes)
   ```

   *Verified on UE 5.9:* a model whose one mesh is named like its file arrives as
   `/Game/Models/<Name>/StaticMeshes/<Name>`, its materials in `/Game/Models/<Name>/Materials/`. While an editor holds
   the project the job is refused (`OPEN_EDITOR`): stop the editor first.
3. **Place it** in a level: the printed mesh path (`/Game/Models/Crate/StaticMeshes/Crate.Crate`) is an actor's
   `"mesh"` in the scene file.

### Package

Packaging is the engine's recipe (`Engine/Platforms/Wasm/Docs/GettingStarted.md`): a C++ project, the engine's Wasm
target platform installed (§3 step 1 — warn the user with the launcher fix when it is missing), emscripten from the
engine's SDK check (`RunUAT.sh Turnkey -command=VerifySdk -platform=Wasm`), then:

```bash
Engine/Build/BatchFiles/RunUAT.sh BuildCookRun -project=<abs>/<Project>.uproject -platform=Wasm \
    -clientconfig=Development -build -cook -stage -pak -iostore -package \
    -archive -archivedirectory=<abs>/<OutputFolder> -unattended -utf8output
```

This command is the **quick package**: Development, desktop textures only. Use it to try a change on the computer in
front of you. The build you publish is Shipping: the same command with `-clientconfig=Shipping`.

`UnrealToolkit/Tools/package-wasm.sh` holds this command for the test project (output `UnrealToolkit/Export/Wasm`;
extra switches pass through, for example `-skipcook`). Package into an output folder of the Unreal side — **never
inside the web app**. If you were told an Unreal project is read-only, never write into it or save an asset there.

### Phones and tablets — optional (both texture sets)

*Verified on UE 5.9 (2026-12-22): one site, tested in Chrome as a desktop, in Chrome with an Android phone's identity,
and in WebKit with an iPhone's identity.*

A GPU reads one family of compressed textures: desktop GPUs BC, phones and tablets ASTC (Apple's newer chips read both).
There is no "iOS" or "Android" checkbox that adds the second family: **it is a second cook**, merged into the first.
The engine's guide is `Engine/Platforms/Wasm/Skills/web-texture-sets/SKILL.md`; read it when anything here fails. The
page then picks the set by itself: ASTC on a phone or tablet, BC on a desktop. A player downloads only their own set.

**What it costs.** Measured on the Under Construction scene (one small level): about 1 more minute of packaging, and 21 MB
more on the host (56 → 77 MB). A player downloads no more than before. Both grow with the game's textures: Epic gives about
600 MB more on the host for its Lyra sample with the finest phone textures. The larger cost is work, not files: touch
controls, a layout that fits a phone, a look at the phone renderer's picture, and phone memory and speed for a big level.

**A companion project:** `codewrx unreal package --mobile` does all of it. **By hand**, three commands, always Shipping:

```bash
UAT="$UE_ROOT/Engine/Build/BatchFiles/RunUAT.sh"
COMMON=(BuildCookRun "-project=<abs>/<Project>.uproject" -platform=Wasm -clientconfig=Shipping
        -stage -pak -iostore -package -unattended -utf8output)
"$UAT" "${COMMON[@]}" -build -cook                                       # 1. the game and the BC set
"$UAT" "${COMMON[@]}" -skipbuild -cook -cookflavor=ASTC                  # 2. the ASTC set, same binaries
"$UAT" "${COMMON[@]}" -skipbuild -skipcook -archive "-archivedirectory=<abs>/<OutputFolder>" \
       "-WasmAddTextureSet=<abs>/<Project folder>/Saved/StagedBuilds/Wasm_ASTC"   # 3. both in one site
```

- Both cooks need the same settings: change an ini, then run all three again. `-cookflavor=+ASTC` does **not** cook both.
- Packaging again without step 3 drops the phone set, with no error.
- **Shipping, not Development:** an iPhone's browser closes the tab while it compiles a Development build.
- **Check it:** the export's `index.html` has
  `<meta name="ue-texture-sets" content="bc=texture-compression-bc;astc=texture-compression-astc">`, and its folder has
  `Content/Paks/ASTC/`. In the browser console: `WEB_COMPAT texture set astc` or `bc`. `?textures=astc` on the game's own
  page forces the phone set on a computer whose GPU has it (an Apple silicon Mac).

**Settings for phones** — `[/Script/WasmTargetPlatform.WasmTargetSettings]`, in the project's
`Platforms/Wasm/Config/WasmEngine.ini` (Project Settings › Platforms › Wasm). Each has a default that suits a large game:

| Setting | Default | When to change it |
|---|---|---|
| `MobileDevices` | `Warn` | `Allow` once the game has touch controls or needs none: `Warn` shows "Phones and tablets are not supported". `Block` stops them before the download |
| `MinDeviceMemoryGB` | 8 | Lower it for a small game: many phones report 4 and get a warning |
| `IOSThreadingMode` | `SingleThreaded` | Leave it: threads make Safari close the tab |
| `AndroidThreadingMode` | `Threaded` | Leave it |
| `bIOSEnableSound`, `bAndroidEnableSound`, `bDesktopEnableSound` | `True` | `False` for a silent game: no audio thread, no "click for sound" |
| `[/Script/Engine.InputSettings]` `DefaultTouchInterface` (`Config/DefaultInput.ini`) | two thumb joysticks on every phone | `None` when the game has nothing to steer or draws its own touch controls |

**What a phone draws.** Phones always get the mobile **forward** renderer; the desktop you test on gets **deferred**. So
look at the phone's picture on the computer before you hand over: `?tier=forward` on the game's own page. Known in 5.9:
metal near a Reflection Capture can turn black in forward (turn on Project Settings › Rendering › Mobile › Clustered
reflections, `r.Mobile.Forward.EnableClusteredReflections=True`, and cook again), and a shadow-casting spot light came
out fully dark in our starter scene (its shadow is off in forward).

**What the player needs.** Android: a current Chrome. iPhone and iPad: **iOS 26 or later** (older ones have no WebGPU;
the page says so). On iOS 26.0.1 a game's own UMG interface does not draw, which Epic lists as fixed in 5.9.1
(UE-419831); React HUDs are not affected. The host page must send COEP `require-corp` (§9) or no iPhone, and no Safari on a Mac, can start it.

**Test phones without a phone**, then say what was tested and what was not: Chrome through `bt-cdp.mjs` with an Android
user agent, touch and a phone's size; Safari on a Mac for Apple's engine. The iOS Simulator needs an iOS 26 runtime. A
real phone needs HTTPS (or `adb reverse` for Android): `http://<LAN address>` is not a secure page.

### Serve — in place

By default the packaged folder is **served where it is**. It may also go into the web app's `public/` when the user wants
a self-contained app: copy it again after each package, and the web app's host must then send the same headers. The
engine's server sends every header the game needs:

```bash
python3 <UE>/Engine/Platforms/Wasm/Build/Tools/web/serve.py --root <OutputFolder>/Wasm --port 8900
sh UnrealToolkit/Tools/serve-export.sh            # the same for the test project, http://localhost:8900/index.html
python3 UnrealToolkit/Tools/serve.py --root <OutputFolder>/Wasm --port 8900 \
  --allow-origin https://*.webcontainer-api.io    # repeatable: exact origins or scheme://*.domain
```

`UnrealToolkit/Tools/serve.py` is the engine's server plus `--allow-origin`: it answers CORS (`Access-Control-Allow-Origin`,
`Vary: Origin`) and, on a preflight that asks, `Access-Control-Allow-Private-Network: true` only to loopback and the
allowed origins — nothing extra to any other page. `package-wasm.sh` and `serve-export.sh` copy it into `Export/`.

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
| The web app (`vite.config.ts` in dev and preview; your host in production) | `Cross-Origin-Opener-Policy: same-origin`, `Cross-Origin-Embedder-Policy: require-corp`. **Never `credentialless` for an Unreal game:** Safari and every iPhone and iPad browser ignore it, the page is then not isolated, and the export stops with "can't run on this site". With `require-corp`, a picture or script from another host needs that host to send `Cross-Origin-Resource-Policy: cross-origin`, or CORS and a `crossorigin` attribute |
| The frame (`src/unreal/system/frame.ts`, used by `viewer.tsx`) | `allow="cross-origin-isolated; fullscreen; gamepad; autoplay; loopback-network; local-network-access"` — the last two let a preview on another host (a WebContainer App Builder) frame an export on `localhost`; Chrome may ask the user for local network access once |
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

## 14. Editor control over Unreal MCP

Unreal Engine 5.9's editor ships its own MCP server (the `ModelContextProtocol` plugin) and, through
`ToolsetRegistry` + `AllToolsets`, **112 toolsets / about 2,289 tools** (5.9.0). The **companion Unreal project**
turns them on for the editor only, so the agent builds levels in a live editor through tools — and the packaged game
carries none of it. There is one path for both clients, run by the same helper code with the same tiers:

| Client | Drives the project with | Reaches the editor's tools through |
|---|---|---|
| Claude Code (or any terminal agent) | `codewrx unreal …` | `.mcp.json` (direct), or `codewrx unreal call` (tiered, same as the App Builder) |
| The App Builder | the Desktop Client Bridge tools `unreal_*` | `unreal_tools` / `unreal_call`, relayed by the paired helper |

### Three ways to run Unreal

| Way | When | Claude Code | App Builder |
|---|---|---|---|
| **Headless** (the default) | Always, unless the user asks to watch or to use their open editor. Level builds and editor scripts run with **no editor at all**; live tools and captures use a **hidden editor** (nothing on screen) | `codewrx unreal build-level <abs>/scene.json [--overwrite --yes]`, `codewrx unreal run-script <abs>/script.py [--timeout <s>] --yes`; `codewrx unreal editor start` (hidden) | `unreal_project` `build_level` (`scene`, `overwrite`) / `run_script` (`source`, `timeoutSeconds`); `unreal_editor` `start` with no `window` (hidden) |
| **Visible** | The user asks to watch, or live tools are needed and the hidden editor is unavailable (`HIDDEN_UNAVAILABLE`) | `codewrx unreal editor start --window visible`; `codewrx unreal editor switch --window visible\|hidden` | `unreal_editor` `start` with `window: "visible"`; `switch` with `window` |
| **Take over** | The user asks, or their project is already open in an editor they opened | `codewrx unreal editor takeover [<Name> \| --path <abs>.uproject] --yes` | `unreal_editor` `takeover` with `name` (`path` only to tell two same-named projects apart); asks first |

- **Say which way you run** — one line to the user before the work: headless, hidden editor, visible editor, or
  their open editor. Every result starts with the same line: `Headless (no editor window): …`,
  `Unreal Editor ready — hidden window (nothing on screen), MCP on port N.`,
  `Unreal Editor ready — visible window, MCP on port N.` or `Unreal Editor ready — your open editor, MCP on port N.`
- **One project, one engine process.** `build_level` and `run_script` are refused with `OPEN_EDITOR` while any
  `UnrealEditor` or `UnrealEditor-Cmd` process has the project's `.uproject` open — the bridge's own hidden or visible
  editor, the user's editor, or another headless job. With an editor open, use its tools (`unreal_tools` /
  `unreal_call`), or close or stop it, then run the job again.
- **Replace needs overwrite.** Scene `mode: "replace"` over a level that already exists is refused with
  `EXISTING_LEVEL` and nothing runs. Send `overwrite: true` (`--overwrite`), which asks the user first, or use
  `mode: "edit"` to keep the level's actors.
- **Headless gives no image** — look at it packaged and served (§8, `bt-cdp.mjs`), or with a hidden editor's capture
  (`SceneCaptureToolset.SceneCaptureToolset.Capture`, below).
- **Tiers:** `run_script` is **scripts** (Allow scripts; `--yes` locally); `build_level` with `overwrite` and
  `takeover` are **consent**; every other `build_level`, and `status`, `start`, `stop` and `switch`, are **allowed**.

### The companion project

```bash
codewrx unreal engines                               # the engines found (launcher folders, Install.ini, registry)
codewrx unreal create MyGame [--origin <url>]…       # create, build, test, start the hidden editor with MCP
codewrx unreal create MyGame --path <folder> --yes   # the same, in a folder the user named
codewrx unreal adopt <abs>/Game.uproject --yes       # add the same to an existing project
codewrx unreal open <abs>/Game.uproject --yes        # remember a companion project anywhere, to name it from then on
codewrx unreal list                                  # the projects it knows, by name
codewrx unreal status [--project <Name>]             # a project's editor and export server, and every open Unreal project
codewrx unreal origins <url>… [--project <Name>]     # let more web origins embed the project's game
```

- **Where:** anywhere on the computer, never inside a web app (every platform's companion: `reference.md` ›
  **Companion Projects — Where They Live, and Blender on Every Platform**). `create` makes
  `~/Documents/Unreal Projects/<Name>` (Epic's own default folder; created if missing) — or, with a parent folder the
  user named, `<folder>/<Name>` (`--path` in a terminal, `path` in the App Builder, which asks first). A project
  anywhere else is **opened once by its path**: in the App Builder `unreal_project` `open` with `path` (the absolute
  `.uproject` the user gives) asks the user first, then the project is **remembered** (`linkedUnrealProjects` in
  `~/.codewrx/bridge.json`), listed with the folder's projects and known by name from then on, also after a restart. A
  project that is not a companion yet is refused with a pointer to `adopt`.
- **Which project a command works in:** every job names its project. In a terminal that is `--project <Name>`
  (`<folder>/<Name>` when two share a name); without it, the companion project whose folder you run the command in,
  then the only project there is — else the command stops and lists the names. In the App Builder it is the tools'
  `project`; without it, this game's own companion. The examples below leave `--project` out.
- **Engine:** locally, `--unreal <root>` adds an engine to those found (a project's own `EngineAssociation` still wins).
- **Name:** a letter, then up to 19 letters or digits — it is also the C++ module name. A taken name gets a digit
  (`MyGame2`).
- **Time:** about 4.5 minutes on this Mac (plugin download, editor build, start level, tests). A failed create keeps
  the engine logs in `.logs/<Name>` in the folder the project was to be created in.

What `create` writes and runs, in order:

| Step | What |
|---|---|
| `<Name>.uproject` | `UnrealToolkit` enabled. `ModelContextProtocol`, `ToolsetRegistry`, `AllToolsets`, `PythonScriptPlugin`, `EditorScriptingUtilities`, `AgentLook` enabled with `"TargetAllowList": ["Editor"]` — the wall that keeps them out of the game. `AIAssistant` and `MCPClientToolset` `"Enabled": false` (`MCPClientToolset` re-publishes other MCP servers' toolsets under names the block list cannot see) |
| `Source/<Name>/` | A C++ game module — packaging for Wasm needs a C++ project — with `U<Name>PingAnswerer`, a game instance subsystem that answers the overlay's `demo:ping` in every level (adopt adds it only when no source file already handles `demo:ping`) |
| `Config/DefaultEngine.ini` | `/Game/Maps/Lvl_Start` as `EditorStartupMap` and `GameDefaultMap`; the test project's renderer recipe; every web renderer turned on: `r.MobileHDR=True` under `[/Script/Engine.RendererSettings]`, and `bTargetMobileDeferredTier=True` and `bTargetDesktopTier=True` under `[/Script/WasmTargetPlatform.WasmTargetSettings]`. Mobile forward is always built. The exported page picks one for each player (`ue-default-tier`, `auto`): forward on phones, tablets, Firefox and GPUs below its speed check; desktop SM5 on a fast enough GPU whose browser has all it needs (16 storage buffers per shader stage among them); mobile deferred on the other desktop-class GPUs, which includes Chrome on an Apple silicon Mac (it allows 10). Mobile deferred needs Mobile HDR. The desktop SM5 renderer is experimental in UE 5.9. Never add `?tier=desktop` to a player's game URL: it skips the speed check; it is for tests, and falls back to mobile deferred where SM5 cannot run. A player downloads only the renderer the page picked. Changing either `bTarget…` setting needs a full cook |
| `Config/DefaultGame.ini` | `+AllowedOrigins="…"` **quoted** (each paired App Builder's origin, `http://localhost:5173`, every `--origin`); `bForwardLoadEvents`, `bHandleOpenLevelRequests`; under `[/Script/ToolsetRegistry.ToolsetRegistrySettings]` one `+BlockedNames="<toolset>"` per refused toolset (below); packaging `bGenerateChunks=True`, Development, `MapsToCook` `Lvl_Start`, and `+DirectoriesToNeverCook=(Path="/ToolsetRegistry")` / `(Path="/PythonScriptPlugin")` — ToolsetRegistry's manifest assets import an editor-only class and break the Wasm cook |
| `Config/DefaultEditorPerProjectUserSettings.ini` | `[/Script/ModelContextProtocol.ModelContextProtocolSettings]` `ServerPortNumber=<port>` (the first free port from **8000**), `bAutoStartServer=True`, `bEnableToolSearch=False` (every tool listed by its full name) |
| `Platforms/Wasm/Config/WasmEngine.ini` | `r.AllowOcclusionQueries=False`; `IntroShellScript=shell/unreal-toolkit-shell.js` (§11) |
| Plugin, build, level, tests | Downloads `Plugins/UnrealToolkit` (§3 step 2), builds the editor, builds `Lvl_Start`, runs the `UnrealToolkit` tests — the two TestProject-bound Level tests are reported not applicable (§3 step 6) |
| Finish | The project is known by name and its editor starts **hidden** with the MCP server — never a window. Where the hidden editor is unavailable the editor is left stopped and the result ends: `The editor was not started — headless jobs need no editor; start it with window "visible" to watch.` |

`adopt` writes the same into an existing project anywhere on the computer after a full backup (restored if any step
fails), builds `Lvl_Start` only when the project has no `GameDefaultMap`, and remembers the project when it is outside
the default folder. It ends like `create`: the editor hidden, or not started. In the App Builder, adopt asks the user
first; in a terminal it needs `--yes`.

### Start the editor and connect

```bash
codewrx unreal status                                   # the project's editor, and every open Unreal project
codewrx unreal editor start [--window hidden|visible]   # connect, or launch (default hidden) and wait (up to 10 min) for MCP
codewrx unreal editor switch --window hidden|visible    # save the levels, reopen the bridge's editor with that window
codewrx unreal editor takeover [<Name> | --path <abs>.uproject] --yes   # the user's open editor, driven with MCP
codewrx unreal editor stop | status                     # stop only an editor the bridge launched: SIGTERM, 60 s, then
                                                        # SIGKILL (UE 5.9.0 on macOS can hang in teardown); or report it
```

- `start` first tries the port recorded in `DefaultEditorPerProjectUserSettings.ini`; if nothing answers it launches
  `UnrealEditor <uproject> -ModelContextProtocolStartServer -ModelContextProtocolPort=<port> -unattended -nosplash`
  detached, on the recorded port when free, else the first free port from 8000 (written back).
- **Hidden** (the default) is the same launch plus **`-RenderOffScreen`**: no window on screen, every MCP tool, and
  `SceneCaptureToolset.SceneCaptureToolset.Capture` works — the capture tools register a few seconds after the port
  opens, so list them again if they are missing at first. Proven on **macOS** only (`open -g -j -n` still shows a
  window); elsewhere a hidden start is refused with `HIDDEN_UNAVAILABLE` and never falls back to a window — start it
  with `--window visible` (`window: "visible"`) when the user wants to see it; headless level builds and scripts
  still run with no window.
- **The bridge's own editor.** Every bridge launch writes `Saved/Bridge/editor.json` (pid, port, window, `.uproject`,
  launch arguments). A later helper run — the next `codewrx unreal` call — treats that editor as the bridge's only
  while a live process has the recorded pid and its command line carries the `.uproject`,
  `-ModelContextProtocolStartServer`, `-ModelContextProtocolPort=<port>` (and `-RenderOffScreen` when hidden);
  otherwise the record is dropped and the editor stays the user's. So `editor start`, `editor switch` and
  `editor stop` work across separate calls.
- **`switch`** works only on the bridge's own editor (`SWITCH_NOT_OURS` otherwise — use `takeover`). It saves the
  levels first (`EditorToolset.LevelToolset.SaveCurrentLevel`), waiting up to 5 min while a freshly started editor
  is busy with its start-up slow task, then restarts the editor with the other window; when the save fails the
  editor keeps running as it was. A switch takes about 1.5 minutes on this Mac (save, the 60 s quit wait and kill,
  relaunch).
- **`takeover`** is for an editor the user opened, on any open project (with no name, the
  one open editor without its MCP server), and asks first. A companion project opened by hand usually serves MCP by
  itself (`bAutoStartServer=True`), so takeover just connects (`… — your open editor, MCP on port N.`). For an editor
  with no MCP server the bridge **never closes it**: it waits (up to 30 min) for the user to save and close it, adopts
  the project if it is not a companion (full backup), then reopens it **visible** with MCP. Wherever the project
  lives, a takeover remembers it by name. A cancel or timeout changes nothing. A headless `UnrealEditor-Cmd` job is never a takeover target.
- **`stop`** stops only the bridge's own editor (launched in this run, or a launch record that still matches the live
  process) and never signals one the user opened. Such an editor is reported, not killed — to drive it, use
  `takeover`.
- **Open projects.** `codewrx unreal status` lists every Unreal project open in an engine process (editor or headless
  job) with its path, MCP state, who opened it and whether it is a companion; the App Builder hears of them by name
  only, never a path.
- The endpoint is **`http://127.0.0.1:<port>/mcp`** (streamable HTTP, JSON-RPC 2.0). Claude Code negotiates the
  server's newest protocol (`2026-07-28`) and works; it shows each tool with underscores for the dots, e.g.
  `mcp__unreal-editor__EditorToolset_LevelToolset_GetCurrentLevel`.
- After `create`, `adopt`, `editor start` and `status` the CLI prints the Claude Code entry. Put it in `.mcp.json` of
  the **local working folder** you run Claude Code in — **never in an App Builder project** (the App Builder reaches
  the editor through the helper):

  ```json
  { "mcpServers": { "unreal-editor": { "type": "http", "url": "http://127.0.0.1:<port>/mcp" } } }
  ```

  Use the port the CLI printed; when it changes, update the entry and reconnect (`/mcp`).

**Writing your own MCP client** (the helper's `mcp-client.js` does all of this):

| Rule | Why |
|---|---|
| `initialize` first; send its `Mcp-Session-Id` header and `Mcp-Protocol-Version: 2025-11-25` (the negotiated version) on every later request | An unknown session answers HTTP 404 — the editor restarted; initialize again once |
| **Never send the `Mcp-Method` header or `params._meta`** | Either switches UE 5.9 into the stateless 2026-07-28 mode, which then demands `params._meta` protocol versions on every request (`tools/list` fails without them) |
| `Accept: application/json` | Plain JSON answers; `text/event-stream` in `Accept` gets SSE |
| No `Origin` header | A non-browser client; allowed |

### Discover the tools — never guess a name

Tools are named **`<Module>.<UClass>.<Tool>`**, for example `EditorToolset.LevelToolset.CreateLevel`,
`EditorToolset.LevelToolset.SaveCurrentLevel`, `SceneCaptureToolset.SceneCaptureToolset.Capture`. Each carries
`annotations.accessMode` — `read`, `write` or `execute` — and an `inputSchema`. The tools differ between engine
versions: list them, read the schema, then call.

```bash
codewrx unreal tools LevelToolset                                   # one toolset: name, [accessMode], tier
codewrx unreal call EditorToolset.LevelToolset.GetCurrentLevel '{}'
```

`codewrx unreal tools` with no toolset lists all ~2,289; the App Builder's `unreal_tools` falls back to a per-toolset
summary when the listing is too long — call it again with `toolset`.

### Tiers

Every call is classified in this order (`UniversalSkills/lib/bridge/unreal/tiers.js`; the App Builder keeps the same
table in `app/lib/bridge/unreal-tiers.ts`). A toolset matches on any segment before the tool name, case-insensitively.

| Tier | Which tools | Through the App Builder / `codewrx unreal call` |
|---|---|---|
| **refused** | Any toolset in `FileSystemToolset`, `ShellToolset`, `PluginToolset`, `ConfigSettingsToolset`, `MCPClientToolset`, `KnowledgeBaseToolset` (and its class `KnowledgeBaseTools`), `AgentPluginToolset`, `CheatsToolset`, `GameFeaturesToolset` | Never runs |
| **scripts** | Everything in `LiveCodingToolset`; any `execute` tool | Needs **Allow scripts** (the cube icon in the chat box); locally `--yes` |
| **consent** | A `write` tool whose own name contains `Delete`, `Overwrite`, `Rename` or `MoveAsset(s)` / `MoveFolder` / `MoveLevel` …; a `write` call with `overwrite` / `bOverwrite: true`; a tool with no or an unknown access mode; a toolset the bridge does not know | Asks the user first; locally `--yes` |
| **allowed** | Every other `read` or `write` tool | Runs |

The meta-tools `list_toolsets` / `describe_toolsets` / `describe_tools` are allowed, and `call_tool` takes the tier of
the tool it names. **The editor-side block list** (`BlockedNames`, written by `create` / `adopt`) refuses the same
toolsets inside the editor, so they are refused for Claude Code over `.mcp.json` too. Over `.mcp.json` the other
tiers are Claude Code's own permission prompts — treat delete, overwrite and execute tools with the same care.

### Build a level and take a capture

1. `EditorToolset.LevelToolset.CreateLevel` (or `LoadLevel`) — levels under `/Game/Maps/`.
2. Place actors with `EditorToolset.LevelToolset.AddToSceneFromAsset` / `AddToSceneFromClass`; move and edit them with
   `EditorToolset.ActorToolset.*` (`SetActorTransform`, `SetLabel`, `AddComponent` …). The §8 rules still hold: Unreal
   units, no SkyAtmosphere, a level the game opens must be cooked (packaging does that for every level).
3. **`EditorToolset.LevelToolset.SaveCurrentLevel`** — packaging cooks what is on disk.
4. Look at it. **`SceneCaptureToolset.SceneCaptureToolset.Capture`** with an explicit size; its default is
   1024 × 1024, too large to relay. `ListWorlds`, `ListViews` and `ListModes` in the same toolset give valid values:

   ```json
   {
     "world": { "refPath": "/Game/Maps/Lvl_Start.Lvl_Start" },
     "camera": { "location": { "x": -1400, "y": -1400, "z": 900 }, "rotation": { "pitch": -25, "yaw": 45, "roll": 0 },
                 "projectionMode": "Perspective", "fOV": 90 },
     "mode": "Lit",
     "options": { "width": 640, "height": 360, "screenPercentage": 100, "visualizationSubMode": "" }
   }
   ```

   The bridge relays an image of at most 400,000 base64 characters (**391 KB**): **640 × 360 fits, 800 × 450 does
   not** — a larger one is replaced by a sentence asking for a smaller capture. `CaptureEditorViewport` takes no size
   (the viewport's own), so prefer `Capture`. Locally, `codewrx unreal call … --out shot.png` saves the image.

With the editor open, use the tools: a headless job on the same project is refused while it runs (one project, one
engine process).

### Package and serve

```bash
codewrx unreal package           # quick test: Development, desktop textures only, into <project>/Export/Wasm
codewrx unreal package --release # to publish, for computers: Shipping, desktop textures
codewrx unreal package --mobile  # to publish, for computers, phones and tablets: Shipping, both texture sets (§8)
codewrx unreal serve start       # serve it in place; stop | status
```

- **Publish a Shipping package:** `--release`, or `--mobile` when the project is for phones too (§8 has the cost; it fails
  when the page ends up without the phone set). The result names the devices: pass that line on to the user. The
  App Builder's `unreal_package` takes the same choices as `release: true` and `mobile: true`. An older `codewrx`
  without these switches makes only the quick package: run `codewrx update`.
- **Package** refuses up front when the engine has no Wasm platform (the §3 step 1 warning) or emscripten fails the
  SDK check (`RunUAT Turnkey -command=InstallSdk -platform=Wasm`; `WASM_EMSDK_ROOT` defaults to `~/emsdk`). Then it:
  - rewrites `MapsToCook` from every `.umap` under `Content/` — the start level (`GameDefaultMap`, else `Lvl_Start`)
    first;
  - gives every later level its own late chunk with a Map `PrimaryAssetRules` entry in
    `[/Script/Engine.AssetManagerSettings]`, `+PrimaryAssetRules=(PrimaryAssetId="Map:/Game/Maps/Lvl_Second",Rules=(ChunkId=1,bApplyRecursively=True,CookRule=AlwaysCook))`;
  - keeps the `DirectoriesToNeverCook` lines;
  - runs `BuildCookRun -platform=Wasm -clientconfig=Development … -archivedirectory=<project>/Export/Wasm` (log
    `Saved/Logs/BridgePackage.log`) — never inside the web app;
  - **audits the modules** on the link `.rsp`, the module folders and the `.target` receipt: it fails if any
    `ModelContextProtocol*`, `ToolsetRegistry*`, `*Toolset*`, `PythonScript*`, `AgentLook` or `AIAssistant` module
    reached the game (the inert engine defaults `MeshModelingToolset*`, `ToolsetCore` and `PythonScriptPluginPreload`
    are exempt).
- First package about **3.5 minutes** without the desktop SM5 renderer, warm about **1 minute** on this Mac; with all
  three renderers one took 8.5 minutes at low priority on a busy Mac. Save every changed level first.
- **Serve** runs `serve.py` on `Export/Wasm` in place — the project's UnrealToolkit copy
  (`Tools/serve.py`, which takes `--allow-origin`) when it has one, else the engine's — with every companion origin
  and, for a WebContainer pairing, the preview pattern as `--allow-origin`, on the first free port from
  **8900**, detached, recorded in `Saved/Bridge/serve.json` (the CLI and the helper share it; log
  `Saved/Logs/BridgeServe.log`).
- The package result names the web app's settings — the scene names are the level names without `Lvl_`:

  ```bash
  VITE_SCENE_BASE_URL=http://localhost:8900/index.html \
  VITE_SCENE_LIST="Start|/Game/Maps/Lvl_Start,Second|/Game/Maps/Lvl_Second" \
  npm run dev
  ```

- **Origins.** On a Nodepod App Builder the preview's parent page is the App Builder itself, so `AllowedOrigins`
  must name the **App Builder's own origin** — `http://localhost:5173` locally, the deployed origin in production. On a
  **WebContainer App Builder** the preview runs on its own `*.webcontainer-api.io` host, which changes between
  sessions: when the paired App Builder reports `webcontainer`, the helper also writes `https://*.webcontainer-api.io`
  into a new companion's origins (Development packages only — Shipping never trusts it) and passes it to `serve.py`.
  `create` writes every paired App Builder's origin; add others with `codewrx unreal origins <url>` (or
  `unreal_project` `origins`) and **package again** — the export reads them from its packaged config. An export
  packaged before the pattern existed stays silent in the preview; the template's console message names the page's
  origin and the re-package fix.

### On the App Builder — the Desktop Client Bridge tools

The same path, run by the paired helper on the user's computer. The bridge notes say whether a helper is paired and
which engine it found; with no helper, no usable engine or (for packaging) no Wasm platform, state the missing piece in
one message and start no job.

| Tool | Does |
|---|---|
| `unreal_project` | `list`, `status`, `create` (name, optional parent folder `path` — asks first; ends with the hidden editor), `open` (name, or the absolute `.uproject` `path` the user gives — asks first once, then the project is known by name), `adopt` (absolute `.uproject` path anywhere; asks first), `origins` (a list of origins), `build_level` (a `scene` object, headless; `overwrite: true` asks first), `run_script` (Python `source`, headless; `timeoutSeconds` 10–3600, default 600; needs Allow scripts) |
| `unreal_editor` | `status`, `start` (`window` `hidden` — the default — or `visible`), `switch` (`window`; only the bridge's own editor), `takeover` (any open project by `name`, or `path` for two same-named projects; asks first), `stop` (only the bridge's own editor) — a project's editor with its MCP server |
| `unreal_tools` | The editor's tools with exact names, schemas, access modes and tiers; filter with `toolset` |
| `unreal_call` | One editor tool by exact name with a JSON `arguments` object; returns text and, for a capture, the image in the chat |
| `blender_run_script` | Run a `bpy` script in headless Blender inside the Unreal project, to make its models (§8) |
| `unreal_package` | Package a project for Wasm, then the module audit. Without options: a quick test package for computers. `release: true` to publish for computers; `mobile: true` to publish for computers, phones and tablets (§8) — only when the user wants phones. Pass the result's `Devices:` line on to the user. An older Desktop Agent refuses both options and says how to update |
| `unreal_serve` | `start`, `stop`, `status` the export server |
| `bridge_job` | Wait on (up to 90 s per call), check or cancel a job — `create`, `build_level`, `run_script`, `editor start`, `switch`, `takeover` and `package` outlive the first wait |

Projects can live anywhere on the user's computer — when the user names one by its path, open it with that path once.
Every tool that works in a project takes its name as `project`, and works in this game's own companion without it.
Create the companion when the work first needs it, then build headless (`build_level`, `run_script`) or start the editor and
list, build, save, capture; then package, serve, set `VITE_SCENE_BASE_URL` / `VITE_SCENE_LIST` in the web app and play
`/play` in the preview.

## 15. Checklist

- [ ] The project is Unreal Engine WASM (§ markers above) and the export is packaged for the Wasm platform.
- [ ] The `UnrealToolkit` plugin was installed by the agent from https://github.com/codewrxai/UnrealToolkit (§3), is
      enabled, builds, and its automation tests pass (the two TestProject-bound Level tests excepted); `AllowedOrigins`
      names the web app's origins, quoted (never `*` in Shipping) — in the App Builder, the App Builder's own origin.
- [ ] Editor control runs through a companion project (§14): the MCP plugins are editor-only, `BlockedNames` lists the
      refused toolsets, `.mcp.json` sits in the local working folder only, and the package's module audit is clean.
- [ ] A published build is Shipping, and the user was told which devices it runs on and that phones are optional.
- [ ] Only when the project is for phones (§8, Phones and tablets): `ue-texture-sets` in its `index.html` names `bc` and
      `astc`, and it was checked once as a phone (`?tier=forward`, an Android identity, Safari).
- [ ] The web app sends COEP `require-corp`, never `credentialless` (§9): Safari on a Mac needs it too.
- [ ] No limit was reported to the user without searching `Engine/Platforms/Wasm/Docs` and `Skills` for it first.
- [ ] The export is served with the §9 headers, in place or from the web app's `public/`, as the user prefers.
- [ ] Unreal runs **headless by default** (§14): no editor window unless the user asks to watch or to use their open
      editor; the user is told in one line which way it runs, and a level is replaced only with `overwrite` (asks first).
- [ ] Levels are built headless from a scene file — `codewrx unreal build-level` / `unreal_project` `build_level` on a
      companion project, `build-level.sh` on any other (§8) — or through the editor's MCP tools when an editor holds
      the project (headless jobs are refused then, §14), and checked in the browser after packaging — never by asking
      the user to open the editor.
- [ ] Every level the game opens is in `MapsToCook`; scene URLs are `…/index.html?args=/Game/<level>`.
- [ ] React and the game talk only through `GameManager.EventBus` (`OnMessage`, `PostMessage`, `Request`) and the
      Blueprint nodes; the page never calls a Blueprint function by name.
- [ ] Menus are React (with `bridge:pointer-lock`); the HUD is UMG; no per-frame value crosses the bridge.
