# ThreeJS Game Platform (1.0.0)

**IMPORTANT. THIS DOCUMENT IS THE REFERENCE FOR THE THREE.JS GAME PLATFORM. READ IT TO THE END BEFORE CREATING,
BUILDING OR CHANGING A THREE.JS GAME.**

ThreeJS is one of the four **game platforms** of the multi-platform stack: BabylonJS (the default),
ThreeJS, Unreal Engine WASM and Unity WebGL. All four share the same React app shell, landing page, splash, overlay, navigation
contract and message contract; the only real difference is what renders on the `/play` route. On this game platform
`/play` renders `ThreeSceneViewer`, which loads one GLB scene exported from headless Blender and runs a **game mode**
written in TypeScript against ThreeJS.

Settle the game platform first (`reference.md` › **Which game platform is this project**). A project with `three` in
`package.json`, a `src/three/` folder, or a request that says ThreeJS / threejs / R3F is this game platform.

| Read together with | For |
|---|---|
| `react-framework.md` | The React chrome every game platform shares (splash, overlay, router, navigation adapters) |
| `ui-design-system.md` | Where HUD and menus go, **Live HUD Values — ENFORCED**, **Per frame or not**, `useFrameLoop` |
| `unity-blender-cli.md` | Driving Blender headless: building and exporting the scene; which Blender, and how it is installed (§1) |
| `skills-repository.md` | The `bt-blender` skill (models) and `bt-optimize` (the Blender → ThreeJS pass) |
| `project-installer.md` | Picking the starter by game platform (ThreeTemplate for ThreeJS) |

---

## 1. What this game platform has — and what it does not

ThreeJS is a renderer and a scene graph, not a game engine with an editor. Its game runtime is the library
**`@threejs-toolkit/next`**: the Babylon Toolkit's script components, scene controllers, `SceneManager` lookups, the
message bus and networking, with the same class names and lifecycle, on three.js. Never import `@babylonjs/*` or
`@babylonjs-toolkit/*` into a ThreeJS project, nor `phaser` or `@phaserjs-toolkit/*` (the same classes ported to Phaser
for the Phaser game platform, `phaser-game-platform.md`), and never mix two game platforms in one project.

| On BabylonJS | On ThreeJS |
|---|---|
| `TOOLKIT.ScriptComponent` classes attached to nodes, with Unity-like lifecycle | **The same, from `@threejs-toolkit/next`**: `ScriptComponent` / `SceneController` with `awake`, `start`, `ready`, `reveal`, `update`, `late`, `step`, `fixed`, `after`, `destroy`; attached in code or authored in Blender as glTF extras (§5) |
| Supplied components (physics, animation state machines, character controllers, navigation, vehicles, networking) | **Networking is supplied** (the Babylon Toolkit Networking port, §5b). Physics, animation state machines, character controllers and navigation are not: add a library and record it in `SPEC.md` › Dependencies |
| Unity levels exported to interactive glTF by the Babylon Toolkit exporter | **No Unity export.** The scene is a GLB built and exported in headless Blender |
| Shader Graph transpiler, `TOOLKIT.ShaderGlobals` | three's own materials and node materials (TSL), written in code |
| The exported Babylon GUI | ThreeJS-drawn UI (sprites, meshes) or DOM, see §8 |
| The content installer and its service worker | Not present; the browser cache serves the GLB |

What is the same: the React chrome, `GameManager.EventBus` with the toolkit EventBus API, the splash's
`OnLoadProgress` / `OnLoadComplete` messages, the navigation-state contract and the **Game UI Performance — ENFORCED**
rules.

## 2. Create a project

The starter is `StarterProjects/ThreeTemplate` (a copy of AppTemplate with its BabylonJS folder replaced by `src/three/`).
Copy it to a new folder, then:

```bash
npm install        # also copies the Draco and KTX2 decoders into public/scripts/ (postinstall)
npm run dev        # http://localhost:5173 (set PORT to change it)
npm run build      # type-check and build into dist/
npm run lint
```

Open the home page and choose **Play the sample scene**. In development, `/play?scene=<url>&mode=<GameMode>` loads any
GLB with any registered game mode. The template's `README.md` and `SPEC.md` describe it too; keep `SPEC.md` true when
you change the architecture.

## 3. Layout

| Path | What it is |
|---|---|
| `src/three/system/viewer.tsx` | `BaseThreeViewer`: its own canvas per mount, `WebGPURenderer` (falls back to its WebGL 2 backend by itself), resize, render loop, teardown |
| `src/three/system/three.tsx` | `ThreeSceneViewer`: reads the navigation state, loads the GLB behind the splash, starts the game mode |
| `src/three/classes/DefaultGameMode.ts` | The default `SceneController`: lights and frames the scene with an orbit camera; answers the `demo:ping` request |
| `src/three/classes/Spinner.ts` | A script component authored in Blender |
| `src/three/classes/NetworkGameMode.ts` | The networked sample (Shared mode) |
| `src/three/globals.ts` | The engine-free `GameManager`: `EventBus`, `GlobalState`, `NavigateTo`, `PostProgressStatus`, `DebugState` (development) |
| `src/three/system/platform.tsx` | The router-agnostic navigation context |
| `src/three/system/sceneload.ts` | `SceneLoad` → `/play` → generation bump (a scene change remounts the viewer) |
| `ThreeToolkit/src/messaging/protocol.ts` | The message contract (the library's copy), identical in every multi-platform template — change it in all of them or none |
| `ThreeToolkit/src/messaging/WindowMessageBus.ts` | The bus the game and the chrome share, over `window.postMessage` |
| `src/chrome/` | Splash screen, preloader and the React overlay (menus go here) |
| `content/` | `sample-scene.blend`, its generator `build_sample_scene.py`, and the GLB exports in `content/export/` |
| `vite-scene-content.ts` | Serves `content/export/` at `/scenes/` in development and preview |
| `scripts/copy-decoders.mjs`, `vite-three-decoders.ts` | The decoders, §7 |

Home and everything it imports stay ThreeJS-free: the engine loads only with the `/play` chunk, and
`vite-engine-chunk-guard.ts` fails the build if a page-load chunk imports the `three` chunk.

## 4. The viewer

`ThreeSceneViewer` keeps `BabylonSceneViewer`'s props — `fullPage`, `gameMode`, `sceneUrl`, `auxiliaryData`,
`allowQueryParams`, `enableCustomOverlay` (`scriptUrl` is accepted and unused: ThreeJS games bundle their code) — and
the navigation-state contract:

```typescript
navigate("/play", { gameMode: "DefaultGameMode", sceneUrl: "/scenes/sample-scene.glb" });
```

It reads the navigation state (router state first, the session-stored copy after a reload), loads the scene with
`GLTFLoader` (Draco, KTX2 and meshopt wired in) and posts `OnLoadProgress` while downloading. It hands the renderer,
canvas, camera, loaded glTF and `auxiliaryData` to the library as the scene host, drives the library's component loop
from its frame callbacks, attaches the GLB's authored components and calls the game mode's `preCreateScene`. The splash
lifts through `SceneManager.HideSplashScreen` (it posts `OnLoadComplete`); on a failed load or a missing game mode the
viewer calls it itself, so the splash never stays up. The router renders it with
`key={generation}`, so a scene change remounts it. On teardown it disposes the scene's geometries, materials and
textures.

## 5. Game modes and script components — where gameplay lives

A game mode is a `SceneController` from `@threejs-toolkit/next`, registered with `SceneManager.RegisterClass` and
picked by name: the prop, then the navigation state, then `?mode=` in development, else `DefaultGameMode`. An unknown
name falls back to `DefaultGameMode` with a warning.

- Its `createScene(data)` runs while every component is paused (`data` is the navigation state's `auxiliaryData`).
  Play then resumes, and the splash lifts through `SceneManager.HideSplashScreen` once the scene renders smoothly.
- Script components (`ScriptComponent`) have the Babylon Toolkit lifecycle (`awake`, `start`, `ready`, `reveal`,
  `update`, `late`, `step` / `fixed` on a 0.02 s fixed step, `after`, `destroy`) and are found with
  `SceneManager.FindScriptComponent` and its family. A game mode is itself a script component, so it has the same
  lifecycle and helpers (`this.getDeltaSeconds()`, `this.getProperty(name)`, `this.transform`, `this.scene`).
- Components are attached in code (`new Klass(object, scene, properties)`) or authored in Blender as the custom
  property `toolkit` (glTF extras, below).
- The host is reached through `SceneManager`: `GetRenderer`, `GetActiveCamera` / `SetActiveCamera`, `GetRenderCanvas`,
  `GetLoadedGltf`, `GetAuxiliaryData` and `GetRootUrl`, each taking the scene.
- `DefaultGameMode` lights and frames the scene with an orbit camera and answers `demo:ping` with `{ pong: true }`.
  The sample scene's FountainOrb carries an authored `Spinner`.

```typescript
import { Object3D, Scene } from "three";
import { SceneController, SceneManager } from "@threejs-toolkit/next/scenemanager";
import type { ScriptComponentProperties } from "@threejs-toolkit/next/scenemanager";

/** Spins the tower of the sample scene and pauses when the React menu asks it to. */
export class TowerGameMode extends SceneController {
    /** Turn rate of the tower, in radians per second. */
    private static readonly TURN_RATE: number = 0.5;
    /** The tower node from the GLB, found by its Blender object name. */
    private tower: Object3D | null = null;
    /** True while the menu has paused the game. */
    private isPaused: boolean = false;

    constructor(transform: Object3D, scene: Scene, properties: ScriptComponentProperties = {}, alias: string = "TowerGameMode") {
        super(transform, scene, properties, alias);
    }

    /** Finds the tower and listens for pause requests from the React chrome. */
    protected async createScene(): Promise<void> {
        this.tower = this.scene.getObjectByName("Tower") ?? null;
        SceneManager.EventBus.OnMessage<{ paused: boolean }>("game:pause", (data) => {
            this.isPaused = data.paused;
        });
    }

    /** Turns the tower while the game runs. */
    protected update(): void {
        if (this.isPaused || this.tower == null) return;
        this.tower.rotateY(TowerGameMode.TURN_RATE * this.getDeltaSeconds());
    }
}

SceneManager.RegisterClass("TowerGameMode", TowerGameMode);
```

Import the file once in `src/three/system/three.tsx` beside `DefaultGameMode` (the registration runs on import), then
open it with `navigate("/play", { gameMode: "TowerGameMode", sceneUrl: "/scenes/sample-scene.glb" })`. Object names in
the GLB are the Blender object names, so name objects in Blender for the code that finds them. A script component
looks the same with `ScriptComponent` as the base class and no `createScene`. To port a Babylon Toolkit script, change
the imports and the math types (`ThreeToolkit/README.md` has the tables).

### Script components authored in Blender

A component is content: one string custom property `toolkit` on the Blender object, exported as glTF extras, which
`GLTFLoader` puts on `Object3D.userData.toolkit`. The viewer attaches them after the load. The sample's
`content/build_sample_scene.py` authors the `Spinner` this way:

```python
fountain_orb = finish_object(bpy.context.active_object, "FountainOrb", materials["gold"], smooth=True)
fountain_orb["toolkit"] = json.dumps({
    "components": [
        {"klass": "PROJECT.Spinner", "order": 0,
         "properties": {"auto__degreesPerSecond": 60, "auto__bobHeight": 0.2, "auto__bobFrequency": 0.5}}
    ]
})
# ... and the export passes export_extras=True:
bpy.ops.export_scene.gltf(filepath=GLB_PATH, export_format="GLB", export_apply=True, export_lights=False,
                          export_cameras=False, export_yup=True, export_extras=True)
```

An `auto__<field>` property sets the component's field of that name before `awake`; any other property is read with
`getProperty`. `SceneManager.FindScriptComponent(node, "Spinner")` finds it; `getProperty("bobHeight")` reads an
authored value; clone with `SceneManager.InstantiateGameObject` to get fresh components (`Object3D.clone()` copies the
authored data, never live components).

## 5b. Networking

`@threejs-toolkit/next/networking` is a one-to-one port of the Babylon Toolkit Networking (`networking.md` in
`ThreeToolkit/docs/` documents the API; positions and rotations are `THREE.Vector3` / `THREE.Quaternion`, nodes are
`Object3D`). It talks to the same Discord Game Server. NetworkRigidbody drives a `NetworkPhysicsAdapter` the game
provides, NetworkMecanimAnimator an `AnimationMixer`. The networked sample: `npm run game-server`, then open the two printed
`/play?mode=NetworkGameMode&token=…` URLs (Shared) or the two with `&net=dedicated` (dedicated server). Load the
Colyseus client with `ColyseusTransport.ClientModule = await import("@colyseus/sdk")`.

The sample's `NetworkGameMode` (a `DefaultGameMode` subclass) creates a `NetworkRunner`, starts a Shared session with
`runner.startGame({ gameMode: GameMode.Shared, … })` and spawns a `NetworkPlayer` capsule: a `NetworkBehaviour`
moved in `fixedUpdateNetwork` from network input (WASD or the arrow keys, filled in `onInput`, read with `getInput`),
so Shared and Server mode move it the same way; `NetworkTransform` replicates it.

**Dedicated server (Server mode).** A three.js game can run authoritative on the Discord Game Server: the dedicated
scene's `sessionModule` names a local ES module whose `startDedicatedSession(context)` calls `startDedicatedServerSession`
from `@threejs-toolkit/next/headless` (Node only), which loads the `.glb` headless (textures stripped) and starts a
`GameMode.Server` runner; browsers join as `GameMode.Client`. In the template: `/play?mode=NetworkGameMode&net=dedicated`
joins the dedicated session (without `net=dedicated` it stays Shared), `npm run game-server` first runs
`npm run build:server` (`server/vite.server.config.ts` bundles `server/dedicated-session.ts` into the git-ignored
dist-server folder) and then starts the server (`server/start-game-server.mjs`) with the on-demand scene `three-sample`.
Everything server-side lives in `server/`; add server code there, never in `tools/` or `src/`. The launcher is
shared with PhaserTemplate and AppTemplate, identical outside its template settings block (`networking.md` §11.2).
The module and the page share `src/three/classes/NetworkSampleConfig.ts`
(input definition, runtime prefabs, classes), so their prefab tables match. Limits — local module files only, `.glb`
only, no physics engine on the server unless the module supplies a `NetworkPhysicsAdapter` — and the context contract
are in `networking.md` §11.1.

**Player services.** Sign-in, saves, profiles, leaderboards, the shop, invites and joining a room with the player's
sign-in go through the Discord Game Client (`@codewrx/discord-game-client`), the same client every game platform uses; it loads
without the engine or a network session. The ThreeJS template already carries it. Read the Agent Reference's
[game-client.md](https://raw.githubusercontent.com/codewrxai/agent/main/references/game-client.md) before writing any of
them, and `networking.md` §16 for the one rule: player services through the Discord Game Client, gameplay over the network
through the toolkit. The toolkit's older `LeaderboardClient` and `PaymentsClient` are gone (ThreeToolkit 2.0.0); its
*Moving from the older clients* page ports a game that used them.

## 6. The message bus

`GameManager.EventBus` (`src/three/globals.ts`) and `SceneManager.EventBus` are one `WindowMessageBus`, the
library's shared bus (`getSharedMessageBus()` from `@threejs-toolkit/next/messaging`). It implements the contract in
`ThreeToolkit/src/messaging/protocol.ts`: the Babylon Toolkit EventBus API — `OnMessage`,
`PostMessage`, `RemoveHandler`, `ResetHandlers`, `Dispose` — plus `Request` (and `Reply` to answer one), over
`window.postMessage` in the envelope:

```typescript
{ source: "eventbus", message: "game:paused", data?: …, binary?: ArrayBuffer, requestId?: number, replyTo?: number }
```

- `source` is always `"eventbus"` (`MESSAGE_SOURCE_TAG`); unrelated window messages are ignored.
- The game and the chrome share one window, so the bus posts to `window` with the page's own origin and delivers only
  messages whose `event.source` is this window, whose origin is this page's origin and that carry the tag.
- `binary` is **transferred**, never encoded as text: the sender's `ArrayBuffer` is detached after `PostMessage`.
- A `Request` gets a `requestId`; the answer repeats it in `replyTo`. Replies settle their request and never reach
  handlers. `Request` rejects after its timeout (default 5000 ms, `DEFAULT_REQUEST_TIMEOUT_MILLISECONDS`) or when the
  bus is disposed.
- The bridge's own names are in `BridgeMessage` (`OnLoadProgress`, `OnLoadComplete`, …); game code never posts the
  `bridge:*` names. On this game platform there is no frame and no handshake, so `bridge:ready` / `bridge:hello` are not
  used.

### Game → host (the game tells React something)

```typescript
// In the game mode: post a discrete event once, on the frame it happens.
SceneManager.EventBus.PostMessage("game:score", { score: 1200, lap: 2 });
```

```tsx
// In the React overlay (src/chrome/overlay.tsx): keep only discrete state.
useEffect(() => {
    const handleScore = (data: MessageData): void => setScore((data as { score: number }).score);
    GameManager.EventBus.OnMessage("game:score", handleScore);
    return () => GameManager.EventBus.RemoveHandler("game:score", handleScore);
}, []);
```

### Host → game (React tells the game something)

```typescript
// The menu pauses the game; TowerGameMode's OnMessage handler above receives it.
GameManager.EventBus.PostMessage("game:pause", { paused: true });
```

### Requests — a question that needs an answer

The overlay's **Ping** button does this against `DefaultGameMode`:

```typescript
// Game side: answer the request with Reply (the envelope carries the requestId).
SceneManager.EventBus.OnMessage("demo:ping", (data, envelope) => SceneManager.EventBus.Reply(envelope, { pong: true }));

// React side: await the reply's data, or catch the timeout.
const reply = await GameManager.EventBus.Request<{ pong: boolean }>("demo:ping", null, 3000);
```

### Binary

```typescript
// Sender: the buffer is transferred and detached here.
const snapshot: ArrayBuffer = new Uint8Array([1, 2, 3, 4]).buffer;
GameManager.EventBus.PostMessage("save:snapshot", { slot: 1 }, snapshot);

// Receiver: the bytes arrive on the envelope, not in data.
GameManager.EventBus.OnMessage("save:snapshot", (data, envelope) => {
    const bytes: Uint8Array = new Uint8Array(envelope.binary ?? new ArrayBuffer(0));
});
```

**Discrete events only.** Per-frame values (speed, timers, bars, positions) never cross the bus (§8).

## 7. Content — a Blender scene becomes the served GLB

A ThreeJS game's scene is **a GLB exported from Blender**. By default it is served from `content/export/`; it can also
live in `public/` when the user wants that (below).

1. **Build or change the scene in headless Blender 5.3 or newer** (`unity-blender-cli.md`; the `bt-blender` skill for
   models). `codewrx blender status` names the Blender the desktop agent uses; `codewrx blender install` adds one when
   none is usable (`unity-blender-cli.md` §1). The sample is rebuilt from code:

   ```bash
   /Applications/Blender.app/Contents/MacOS/Blender --background --factory-startup --python-exit-code 1 \
       --python content/build_sample_scene.py
   ```

   It writes `content/sample-scene.blend` and `content/export/sample-scene.glb`. Export your own scenes into
   `content/export/` the same way (`bpy.ops.export_scene.gltf(filepath=…, export_format="GLB")`).
2. **Development and preview:** `vite-scene-content.ts` serves `content/export/` at `/scenes/` (content types for
   `.glb`, `.gltf`, `.bin`, textures, KTX2 and HDR; paths that leave the folder are refused). Load
   `/scenes/<file>.glb`. Re-export in Blender and reload the page; nothing is copied.
3. **Production:** host the exports anywhere (a CDN, object storage, the same host under a path) and set
   `VITE_SCENE_BASE_URL` to that base, with a trailing slash. `src/pages/Home.tsx` builds scene URLs from it and falls
   back to `/scenes/`.

**Keeping GLBs in `public/`:** where the content lives is the user's choice. Put the GLBs in a folder such as
`public/content/` and set `VITE_SCENE_BASE_URL` to `/content/`; the build then carries them. Do not use `public/scenes/`
in development, because `vite-scene-content.ts` answers `/scenes/` first. Copy again after each export, and tell the user
what the files add to the build.

### In the App Builder — Blender through the Desktop Client Bridge

In the codewrx.ai App Builder, a new project is ThreeJS only when the user picks it: **BabylonJS is the default**. A
project that already exists keeps its platform, and one with no platform recorded (an old project, an import) is
BabylonJS. There is no terminal there: Blender runs on the user's own computer, reached only through the Desktop Client
Bridge tools, and only on turns where those tools are present.

A ThreeJS project never needs the bridge to be created. While the bridge is not connected, a note above the chat box
says so (*Blender content creation is off; scenes will be built in code*) with a **Set up** button; while it is
connected but its Blender is missing or too old, the note says the agent will install or update Blender when it is
first needed. The scene's content then comes from Blender in four steps:

1. **Blender — `blender_setup`.** `status` reports the Blender the bridge uses and whether it is usable (5.3 or newer).
   `install` adds the newest stable official release, SHA-256 checked, into the computer's Applications location
   (`unity-blender-cli.md` §1), and does nothing when a usable Blender is already there, including one the user
   installed. `update` moves the bridge's own install to the newest release. Replacing a Blender the user installed
   (`replaceUserInstall`) and removing the bridge's install ask the user first; a Blender the user installed is never
   removed. Install and update take minutes: wait on the job (`bridge_job`).
2. **The companion — `blender_project`.** Blender is a ThreeJS game's only modeling software, and its Blender project is
   the game's companion project (`reference.md` › **Companion Projects — Where They Live, and Blender on Every
   Platform**). Make it when the game first needs a model. `create` makes `~/Documents/Blender Projects/<Name>/` — or,
   with a parent folder `path` the user named, `<path>/<Name>/` (asks first): the `.blend` sources, an `export` folder
   for the GLBs, and the helper's `.bridge` folder. `select` finds an existing one — by name, or anywhere on the
   computer by the absolute folder `path` the user gives (asks first once, then the project is known by name), `list`
   shows them, and `adopt` turns a folder the user made into one — by name in the default folder, or by its absolute
   `path` anywhere (it asks first). A name is a letter, then at most 19 letters or digits. The answer gives the name to
   pass as `project` in the next two steps; without it they work in this game's own companion.
3. **Build and export — `blender_run_script`.** A bpy script, run in the Blender project `project` names: declared
   inputs and outputs are relative to it, so a GLB is an output such as `export/<Name>.glb`, and every declared output
   must be written or the run fails. It runs only while **Allow scripts** is on for that computer.
4. **Serve — `blender_serve`.** `start` serves that project's `export` folder at `http://localhost:<port>/` (the first
   free port from 8950, recorded in `serve.json` in the project's `.bridge` folder) to the App Builder's preview and any
   local page; `status` and `stop` do what they say. Several projects can be served at once, each on its own port. Set
   `VITE_SCENE_BASE_URL` in the game's `.env` to that URL (with its trailing slash) and
   load `<VITE_SCENE_BASE_URL><file>.glb`. Re-export and reload: nothing needs copying.
   For production, host the exports and point `VITE_SCENE_BASE_URL` at that host, or keep the GLBs in `public/` (§7).

**No bridge, no Blender:** build the scene in code — three geometry, materials and lights created by the game mode —
and tell the user that Blender content needs the Desktop Client Bridge (the **Set up** button, or the cube icon in the
chat box). A helper too old for the App Builder is replaced by running the install command from the Desktop Client Bridge
dialog again. Never print Blender commands as if they had run.

### Decoders

`scripts/copy-decoders.mjs` runs on `postinstall` and copies the Draco and Basis (KTX2) decoders from the installed
`three` package into `public/scripts/draco/` and `public/scripts/basis/`, so they always match the installed version
and never load from a CDN. `vite-three-decoders.ts` points three's default decoder URLs at those copies, so each
decoder ships once. The meshopt decoder is an ES module the viewer imports, so it needs no copy. A GLB exported with
Draco, `EXT_meshopt_compression` or KTX2 textures therefore loads with no extra set-up.

## 8. UI — where HUD and menus go

- **Menus, dialogs, screens, the splash and the pause menu** are React: `src/chrome/overlay.tsx` (`CustomOverlay`) and
  the shared splash, exactly as on every game platform.
- **The in-game HUD and any UI that lives in the 3D world** (name plates, markers, world-space labels) are drawn by
  ThreeJS (sprites, meshes, a render-target texture) or are DOM elements positioned above the canvas.
- **Per-frame HUD values never go through React state and never cross the bus.** A DOM HUD renders once; one frame loop
  (`useFrameLoop`, `ui-design-system.md`) reads the values from the game — `GameManager.GlobalState`, or a getter the
  game mode exposes — and writes them through refs, only when the shown value changes. React keeps only discrete state
  (screens, pause, score, lap). This is **Game UI Performance — ENFORCED** in `reference.md`; UI that breaks it is not
  finished.

## 9. Headers and hosting

`vite.config.ts` sends `Cross-Origin-Opener-Policy: same-origin` and `Cross-Origin-Embedder-Policy: credentialless` in
development and preview (the same isolation as AppTemplate), and `vite-scene-content.ts` serves the scenes with
`Cross-Origin-Resource-Policy: same-origin`. When production scenes live on another origin, that host must send
`Access-Control-Allow-Origin` for the page (the loader fetches with CORS). Every build output path is lowercase
(`vite-lowercase-output.ts` fails the build otherwise).

## 10. Making it fast — `bt-optimize`

`bt-optimize`'s Blender → ThreeJS pass (`UniversalSkills/skills/bt-optimize/platforms/blender-three.md`) measures the
running `/play` page, surveys the `.blend`, tunes a working copy (`<scene>_optimized.blend`, never the source),
exports it with bt-blender's web settings (instancing, meshopt, WebP, texture caps) and measures again at the same
camera poses. In development builds `GameManager.DebugState` (`window.GameManager.DebugState.renderer.info`) exposes
the renderer statistics it reads. Point `sceneUrl` at the optimized export (`/scenes/<scene>_optimized.glb`) once the
report shows the gain.

## 11. Checklist

- [ ] The project is ThreeJS (§1 markers) — no `@babylonjs/*`, `@babylonjs-toolkit/*`, `phaser` or `@phaserjs-toolkit/*`
      import; the toolkit is `@threejs-toolkit/next`.
- [ ] Gameplay is a registered `SceneController` plus script components, each class imported once in
      `src/three/system/three.tsx`.
- [ ] React and the game talk only through `GameManager.EventBus` (`OnMessage`, `PostMessage`, `Request`, `Reply`).
- [ ] The scene is a Blender GLB in `content/export/`, served at `/scenes/` (or `VITE_SCENE_BASE_URL`), or is in `public/` because
      the user wants it there.
      In the App Builder it is in the companion's `export` folder, served by `blender_serve`, or built in code with no bridge.
- [ ] Menus are React; the HUD is ThreeJS-drawn or DOM, fed by one frame loop through refs; no per-frame value on the
      bus or in React state.
