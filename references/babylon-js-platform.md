# BabylonJS Game Platform (1.1.0)

**IMPORTANT. THIS DOCUMENT IS THE ENTRY POINT FOR THE BABYLONJS GAME PLATFORM — THE DEFAULT. READ IT FIRST ON ANY
BABYLONJS PROJECT, THEN FOLLOW ITS ROUTES. IT CHANGES NO RULE OF THE DOCUMENTS IT ROUTES TO.**

BabylonJS is the **default game platform** of the multi-platform stack: BabylonJS, ThreeJS, Unreal Engine WASM and
Unity WebGL. All four share the same React app shell, landing page, splash, overlay, navigation contract and message
contract; the only real difference is what renders on the `/play` route. On this game platform `/play` renders
`BabylonSceneViewer`, running the **Babylon Toolkit** runtime on BabylonJS, and the content is whole levels authored in
Unity and exported to interactive glTF by the Babylon Toolkit exporter.

Settle the game platform first (`reference.md` › **Which game platform is this project**). `@babylonjs/*` or
`@babylonjs-toolkit/*` in `package.json`, a `src/babylon/` folder, a Unity project with the Babylon Toolkit exporter
(`com.babylontoolkit.editor`), the words BabylonJS / Babylon Toolkit — **or nothing that names another game platform**
— means this game platform. Every BabylonJS rule in `reference.md` and the sub-documents below then applies exactly as
written.

---

## 1. Why BabylonJS is the default

| What you get | Where it is documented |
|---|---|
| **A Unity-like script component system.** Gameplay is TypeScript classes that extend `TOOLKIT.ScriptComponent` (game modes extend `SceneController`), attached to nodes in Unity or in code, with the Unity lifecycle (`awake`, `start`, `ready`, `update`, `late`, `fixed`, `after`, `destroy`) | `scene-components.md`, `node-esm.md` / `classic.md` |
| **Supplied components** for physics (Havok), animation state machines, character controllers, navigation, vehicles, audio, video, terrain and networking — added in Unity or in code, never rewritten by hand | `scene-components.md`, `networking.md` |
| **Whole levels authored in Unity** — meshes, materials, lightmaps, probes, animation, colliders, components and their properties — exported as **interactive glTF** that the runtime recreates in the browser | `unity-exporter-cli.md`, `unity-authoring-recipes.md`, `unity-exporter-internals.md` |
| **The Shader Graph transpiler** — Unity Shader Graph materials become BabylonJS shader materials | `shader-materials.md` |
| **The exported GUI** — Unity UI exported and drawn by the BabylonJS GUI, for in-game HUD and 3D-mesh GUI | `babylon-gui.md`, `ui-design-system.md` |
| **Content it already ships** — complete games such as Chompman and Babylon Karts, playgrounds and demo projects to learn from and start from | `training-reference.md` |
| **Unity as the asset editor, driven from the terminal** — create projects, author levels, export and serve, with no human in the loop | `unity-exporter-cli.md`, `unity-editor-commands.md`, `unity-cli-reference.md` |

The other three game platforms trade some of this for their engine: ThreeJS has the same component model from
`@threejs-toolkit/next` but no Unity export, and Unreal and Unity WebGL run a packaged engine in an iframe. Choose
another game platform only when the project or the request names it.

## 2. Unity's role here — the asset editor, never a player build

On this game platform Unity is the **3D asset editor**: it owns the levels and the Babylon Toolkit exporter turns them
into glTF. **The BabylonJS game platform never builds a Unity player** — no WebGL module, no `unity build`. Building a
Unity WebGL player is a different game platform (`unity-engine-platform.md`); never mix the two in one project.

The export is **served, never copied** into the web app: while developing, the exporter's dev server serves the export
folder and the game loads the scene straight from it (`reference.md` › **Unity Is The 3D Asset Project — Scenes Are
Served, Never Copied**, `unity-exporter-cli.md` §12). **The one exception is AppTemplate's own networked
sample:** its few-kilobyte Network Arena export ships in `public/samples/network-arena/` so the starter's
multiplayer sample and its dedicated server work with no Unity and no dev server (§10). A game's own levels are
still served, never copied.

## 3. Create a project

The starter is `StarterProjects/AppTemplate` (`codewrxai/AppTemplate`) — pick it with
`project-installer.md` and read that document to the end before scaffolding. The Unity side is scaffolded once and
reused (`unity-exporter-cli.md`).

## 4. The hybrid layout

| Layer | What it is | Where |
|---|---|---|
| React chrome | The app shell, landing page, router and navigation adapters, the preloader, `SplashScreen`, `CustomOverlay` — the same React code on all four game platforms | `src/chrome/`, `src/pages/`, `src/routing/` (`react-framework.md`, `ui-design-system.md`) |
| `/play` | `BabylonSceneViewer` (`src/babylon/system/babylon.tsx`) on `BaseSceneViewer` (`src/babylon/system/viewer.tsx`: canvas, engine, render loop, resize, teardown) | `src/babylon/system/` |
| Game code | Script components and game modes | `src/scripts/` (`react-framework.md`), `src/babylon/classes/` |
| Messages | `GameManager.EventBus` and `SceneManager.EventBus` | `src/babylon/globals.ts`, the toolkit runtime |

`BabylonSceneViewer` takes `fullPage`, `gameMode`, `sceneUrl`, `scriptUrl`, `auxiliaryData`, `allowQueryParams` and
`enableCustomOverlay`, and reads `gameMode` / `sceneUrl` / `scriptUrl` / `auxiliaryData` from the navigation state:

```typescript
navigate("/play", { gameMode: "DefaultGameMode", sceneUrl: "https://localhost:4444/scenes/Level01.gltf" });
```

It instantiates the game mode (a class registered with `SceneManager.RegisterClass`), loads the scene and posts
`OnLoadProgress`, `OnAssetDependency`, `OnAssetComplete` and `OnLoadComplete` on `GameManager.EventBus` for the splash.
The router renders it with `key={generation}`, so a scene change remounts it; a scene asking for another scene posts
`SceneLoad` (`SceneChange.MessageName`) on `SceneManager.EventBus`, and `src/babylon/system/sceneload.ts` navigates
`/play` to it. The other three game platforms keep these props, this navigation-state contract and this remount.

## 5. The two message buses

| Bus | Type | Carries | Use it for |
|---|---|---|---|
| `GameManager.EventBus` | `TOOLKIT.LocalMessageBus`, in the page | `OnMessage(messageName, handler)`, `PostMessage(messageName, data)`, `RemoveHandler`, `ResetHandlers`, `Dispose`; handlers are called in the page with `data` as posted | React ↔ game: the splash, the overlay, menus, discrete game events |
| `SceneManager.EventBus` | `TOOLKIT.GlobalMessageBus`, over `window.postMessage` | The envelope `{ source: "eventbus", message, data }`; `PostMessage(message, data, target, transfer)` takes a target origin and a transfer list; handlers get the `MessageEvent` for an origin check | Toolkit runtime messages such as `SceneLoad`, and messages to or from another window |

This envelope and API are the **one message contract** of the multi-platform stack: the three other game platforms use
the same names (`OnMessage`, `PostMessage`, `RemoveHandler`, `ResetHandlers`, `Dispose`) and extend the envelope with
`binary`, `requestId` and `replyTo`, and add `Request`. React chrome written against `GameManager.EventBus` therefore
reads the same on every game platform. The toolkit buses on BabylonJS are not changed and have no `Request`.

```typescript
// What SceneManager.EventBus puts on the window for a scene change (the toolkit's SceneChange message):
{ source: "eventbus", message: "SceneLoad", data: { sceneUrl: "https://localhost:4444/scenes/Level02.gltf" } }
```

### Game → host

```typescript
// In a script component: post a discrete event once, on the frame it happens.
GameManager.EventBus.PostMessage("game:score", { score: 1200, lap: 2 });
```

```tsx
// In the React overlay: keep only discrete state.
useEffect(() => {
    const handleScore = (data: { score: number }): void => setScore(data.score);
    GameManager.EventBus.OnMessage("game:score", handleScore);
    return () => GameManager.EventBus.RemoveHandler("game:score", handleScore);
}, []);
```

### Host → game

```typescript
// React's menu pauses the game.
GameManager.EventBus.PostMessage("game:pause", { paused: true });

// In the game mode's start(): listen for it.
GameManager.EventBus.OnMessage<{ paused: boolean }>("game:pause", (data) => this.setPaused(data.paused));
```

### Questions and binary

`GameManager.EventBus` calls handlers in the same page, so a question is two message names — post `profile:get` and
answer with `profile:got` — and binary data is simply passed in `data` (an `ArrayBuffer` or typed array, by
reference). Across windows, `SceneManager.EventBus.PostMessage` transfers buffers named in its `transfer` list.

**Discrete events only.** Per-frame values never go on either bus (§6).

## 6. UI — where HUD and menus go

- **Menus, dialogs, screens, the splash and the pause menu** are React (`CustomOverlay`), as on every game platform.
- **The in-game HUD and any 3D-mesh GUI** are the Unity / BabylonJS GUI export (`babylon-gui.md`), or a React HUD
  that follows the rules below.
- **Per-frame HUD values never go through React state and never on the EventBus.** The HUD renders once; one frame
  loop reads `GameManager.GlobalState` or the component's getters and writes through refs, only when the shown value
  changes. This is **Game UI Performance — ENFORCED** in `reference.md` and **Live HUD Values — ENFORCED** in
  `ui-design-system.md`.

## 7. Headers and serving

AppTemplate's `vite.config.ts` sends `Cross-Origin-Opener-Policy: same-origin` and `Cross-Origin-Embedder-Policy:
credentialless`. The exported scene is served by the exporter's dev server while developing and from your own host in
production (`reference.md` › **Unity Is The 3D Asset Project**, `unity-exporter-cli.md` §12, `prewarming-content.md`
for the first-visit shader warm-up).

## 8. Making it fast — `bt-optimize`

`bt-optimize`'s Unity → BabylonJS pass is the one this game platform uses: it measures the exported scene in the
browser, fixes a copy of the Unity scene, re-exports and proves the gain (`skills-repository.md`). `bt-profile` finds
what makes the page itself slow.

## 9. Routes

Read the document for the task; each keeps its own rules unchanged.

| Task | Document |
|---|---|
| Gameplay code, script components, supplied components | `scene-components.md` |
| ES modules vs UMD globals | `node-esm.md`, `classic.md` |
| Creating, authoring and exporting Unity levels; the dev server | `unity-exporter-cli.md`, `unity-authoring-recipes.md`, `unity-editor-commands.md`, `unity-exporter-internals.md`, `unity-exporter-licensing.md` |
| The `unity` binary (editors, modules, projects, tests) | `unity-cli-reference.md` |
| Shaders and the Shader Graph transpiler | `shader-materials.md` |
| In-game GUI | `babylon-gui.md` |
| React chrome, routing, the play route | `react-framework.md` |
| UI design, HUD, menus | `ui-design-system.md` |
| Multiplayer | `networking.md` |
| The starter's networked sample and game server | §10, `networking.md` §11.2 |
| Shader pre-warm, first-visit stutter | `prewarming-content.md` |
| Gamepads | `html-gamepad.md` |
| Examples, demos, starting points | `training-reference.md` |
| Scaffolding a new project | `project-installer.md` |

## 10. Networking in AppTemplate — the Network Arena and the game server

AppTemplate ships the same game server setup as the three.js and Phaser starters (`networking.md` §11.2):
`server/start-game-server.mjs`, `npm run game-server`, and a networked sample two tabs play together.

- **The sample.** `/play?mode=NetworkGameMode` (development) or the online menu's **Join a room** opens
  `src/babylon/classes/NetworkGameMode.ts`. It loads `public/samples/network-arena/arenalevel.gltf`; the scene's project
  bundle (`networkarena.js`) auto-loads from beside it. It waits for `SceneManager.WhenSceneReady(scene)`, loads
  `@colyseus/sdk` only now, starts the `NetworkRunner`
  (Shared; `&net=host|client`; `&net=dedicated`; `&token=` is read in development builds only), hides the stats
  overlay until F8, and shows a lost or refused connection on the notice banner (`NetworkNoticeBanner`). The arena's
  `ArenaLauncher` adopts that runner, sends WASD / arrow keys as input, spawns the players and despawns leavers;
  `ArenaPlayer` moves them in `fixedUpdateNetwork`, and `NetworkTransform` replicates them.
- **The dedicated server** is the game server's built-in Babylon path: the same scene, bundle and player container on
  `NullEngine` with Havok. There is no session module and no `build:server`.
- **The Unity source** is the exporter's **Network Arena** sample (`Samples~/NetworkArena` in
  `com.babylontoolkit.editor`): import it (Package Manager › Babylon Toolkit › Samples › Network Arena › Import), run
  **Babylon Toolkit › Samples › Build Network Arena** (`BuildNetworkArena.Build()` from a terminal), export the level
  (`bt export_level`) and the player container (`bt export_prefab`), and replace every file in
  `public/samples/network-arena/` together (`arenalevel.gltf`, `arenaplayer.gltf`, their `.bin` files and
  `networkarena.js`), so the browser and the game server never run different versions. The 9.40.0 exporter needs
  Unity 6000.7 or later to export the components (an older editor silently drops them), and the exporter package must
  be installed normally or embedded: a `file:` reference to a package outside the project breaks the export's
  TypeScript step (its typings are not found).
- **Start the runner after the scene's components exist.** When game code loads the level itself, `await
  SceneManager.WhenSceneReady(scene)` between the import and `runner.startGame`. The import (and `scene.whenReadyAsync()`)
  can resolve before the toolkit has created the level's `NetworkSettings`; the runner then has an empty prefab table and
  the first spawn throws `prefab … is not in NetworkSettings.prefabContainers`, on about one load in sixteen.
- **End the session with the scene.** Leaving `/play` inside the app disposes the scene without calling the game mode's
  `destroy`, so a runner shut down only there keeps playing and its player stays on everyone else's screen. At the start
  of `createScene`, return if `scene.isDisposed`, then `scene.onDisposeObservable.addOnce(() => this.leaveSession())`;
  keep a `pagehide` listener for a closed tab. A player can also leave while `runner.startGame` is still joining, and a
  `shutdown()` during the join leaves the runner playing: shut down only a runner whose `isRunning` is true, and after
  `await runner.startGame(...)` call `await runner.shutdown()` if the player left meanwhile.
- **Production builds** keep the page globals a script bundle reads (`window.TOOLKIT`, `window.BABYLON`,
  `window.PROJECT`) through `vite-toolkit-globals.ts` in `vite.config.ts`. A project without that plugin plays exported
  scenes in development but fails to load them once built: copy the file from AppTemplate and add
  `toolkitGlobalsPlugin()` to its plugins.
- **Building your own:** author the networked level and prefabs in your companion project (`networking.md` §4.1),
  keep your launcher adopting the session's runner (§11), and serve the export — never copy it (§2).
