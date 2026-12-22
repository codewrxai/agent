# Phaser Game Platform (1.2.0)

**IMPORTANT. THIS DOCUMENT IS THE REFERENCE FOR THE PHASER GAME PLATFORM. READ IT TO THE END BEFORE CREATING,
BUILDING OR CHANGING A PHASER GAME.**

Phaser is one of the six **game platforms** of the multi-platform stack: BabylonJS (the default), ThreeJS, Phaser,
Unity WebGL, Unreal Engine WASM and Generic Engine. All six share the same React app shell, landing page, splash,
overlay, navigation contract and message contract; the only real difference is what renders on the `/play` route. On
this game platform `/play` renders `PhaserSceneViewer`, which creates one **Phaser 4** game on a canvas in the page and
runs a **game mode** — a `SceneController` from **`@phaserjs-toolkit/next`**, written in TypeScript — that the agent
builds directly. It is the platform for 2D games written from scratch: sprites, Arcade Physics, tilemaps, cameras,
tweens, particles.

**Phaser renders with WebGL, never WebGPU.** The game is created with `type: Phaser.AUTO`: WebGL, with Phaser's Canvas
renderer as the fallback when WebGL cannot be created. Phaser 4 (4.3.0) has no WebGPU renderer; never say it has one,
and never try to turn one on.

Settle the game platform first (`reference.md` › **Which game platform is this project**). A project with a
`src/phaser/` folder (with `src/phaser/system/phaser.tsx`) and `phaser` in `package.json`, or a request for a new
project that says Phaser, is this game platform. A Phaser game inside a project with a `src/window/` folder is a
Generic Engine project (`generic-game-platform.md`), not this one.

| Read together with | For |
|---|---|
| `react-framework.md` | The React chrome every game platform shares (splash, overlay, router, navigation adapters) |
| `ui-design-system.md` | Where HUD and menus go, **Live HUD Values — ENFORCED**, **Per frame or not**, `useFrameLoop` |
| `three-js-platform.md` | The game platform this one is modeled on: the same toolkit classes, game-mode registry, navigation contract and networking |
| `PhaserToolkit/README.md`, `PhaserToolkit/docs/networking.md` | `@phaserjs-toolkit/next` itself: the Babylon / three → Phaser name table, the entry points and the networking API |
| `generic-game-platform.md` | Generic Engine: an HTML game (a Phaser export among them) played in an iframe, for games not written here |
| `project-installer.md` | Picking the starter by game platform (PhaserTemplate for Phaser) |
| `game-client.md` | The Discord Game Client (sign-in, saves, leaderboards, the shop), the same on every game platform |

---

## 1. What this game platform has — and what it does not

Phaser is a complete 2D game framework: scenes, a loader, input, Arcade and Matter physics, cameras, tilemaps, tweens,
particles, sound. Its game runtime is the library **`@phaserjs-toolkit/next`** (`PhaserToolkit/`): the Babylon Toolkit's
script components, scene controllers, `SceneManager` lookups, the message bus and networking, with the same class names
and lifecycle as on BabylonJS and ThreeJS, on Phaser 4. A **node** is any Phaser game object with a transform
(`ToolkitNode`: a `Container`, `Sprite`, `Image`, `Zone` …); everything inside a game mode is still plain Phaser 4
code (`this.scene.add`, `this.scene.physics`, `this.scene.tweens`).

| On ThreeJS | On Phaser |
|---|---|
| Game modes are `SceneController`s from `@threejs-toolkit/next`, registered with `SceneManager.RegisterClass` | **The same, from `@phaserjs-toolkit/next/scenemanager`**: a `SceneController` run by the toolkit's host scene `ToolkitScene`, with `loadAssets(load, data)` (in Phaser's `preload`) and `createScene(data)` (§5). A plain `Phaser.Scene` subclass registered the same way still works |
| Script components with the Babylon Toolkit lifecycle | **The same**: `ScriptComponent` with `awake`, `start`, `ready`, `reveal`, `update`, `late`, `step`, `fixed`, `after`, `reset`, `destroy`, attached in code to a game object (`new Klass(gameObject, scene, properties)`) |
| `Object3D`, `Vector3`, `Quaternion` | `ToolkitNode`; `x`, `y`, `rotation` (radians), `scaleX` / `scaleY`; `Phaser.Math.Vector2`; children are `Container.list` |
| A GLB scene exported from Blender, served at `/scenes/` | **No scene file.** The game mode's `loadAssets(load)` queues images, atlases, tilemaps and audio from `public/` on Phaser's loader |
| A Blender companion project through the Desktop Client Bridge | **No companion project** and no Desktop Client Bridge work: art is generated images and textures drawn in code |
| `@threejs-toolkit/next/networking` | **`@phaserjs-toolkit/next/networking`**, the same port in 2D: `NetworkRunner`, `NetworkObject`, `NetworkBehaviour`, `NetworkTransform` replicating `x`, `y` and `rotation`, on the same wire format and Discord Game Server (§5b) |
| `WindowMessageBus` over `window.postMessage` | **The same** `WindowMessageBus`, from `@phaserjs-toolkit/next/messaging` (§6) |

What is the same: the React chrome, `GameManager.EventBus` with the Babylon Toolkit EventBus API, the splash's
`OnLoadProgress` / `OnLoadComplete` messages, the navigation-state contract, `SceneLoad`, and the **Game UI
Performance — ENFORCED** rules. The toolkit here is `@phaserjs-toolkit/next`: never import `three`, `@babylonjs/*`,
`@babylonjs-toolkit/*` or `@threejs-toolkit/*` into a Phaser project (nor `@phaserjs-toolkit/*` into any other), and
never mix two game platforms in one project.

In the App Builder the platform id is `phaser` and its label is **Phaser**, first on the platform card (Phaser,
ThreeJS, BabylonJS, Unity Engine, Unreal Engine, Generic Engine). It is not the default: a project whose user picks no
platform is BabylonJS. Its creation is never gated on the Desktop Client Bridge. The starting game mode is the registry
entry **Blank Canvas** (`gm_phaser_blank_v1`), copied from `src/phaser/classes/DefaultGameMode.ts` — the toolkit
`SceneController` sample with its `PlayerMover` script component.

## 2. Create a project

The starter is `StarterProjects/PhaserTemplate` (GitHub `codewrxai/PhaserTemplate`; a copy of ThreeTemplate's app shell
with its `src/three/` folder replaced by `src/phaser/`). Copy it to a new folder, then:

```bash
npm install
npm run dev        # http://localhost:5173 (set PORT to change it)
npm run build      # type-check and build into dist/
npm run lint
npm run game-server   # builds the dedicated session module, then runs the networked sample's local Discord Game Server; prints the play URLs (§5b)
```

Open the home page and choose **Play the sample game**: move with the arrow keys or WASD and collect the gems. In
development, `/play?mode=<GameMode>` starts any registered game mode. The template's `README.md`, `AGENTS.md` and
`SPEC.md` describe it too; keep `SPEC.md` true when you change the architecture.

## 3. Layout

| Path | What it is |
|---|---|
| `src/phaser/system/viewer.tsx` | `BasePhaserViewer`: ONE `Phaser.Game` per mount in its own host element (`Phaser.AUTO`, `Phaser.Scale.RESIZE`, Arcade Physics with no gravity, `scene: []`), destroyed with `game.destroy(true)` on teardown |
| `src/phaser/system/phaser.tsx` | `PhaserSceneViewer`, **the registration file**: reads the navigation state, adds the toolkit's `ToolkitScene` and every registered `Phaser.Scene` game mode, starts the named game mode, reports loading to the splash; imports each game mode and component file once |
| `node_modules/@phaserjs-toolkit/next` | **The toolkit** (never edit it): `/scenemanager` (`ScriptComponent`, `SceneController`, `SceneManager`, `ScriptComponentLoop`, `ToolkitNode`), `/toolkitscene` (`ToolkitScene`, the only module that loads Phaser at run time; the viewer uses it), `/messaging` (`WindowMessageBus`, `getSharedMessageBus()`, `BridgeMessage`), `/protocol` (the message contract), `/networking` (§5b) |
| `src/phaser/system/sceneload.ts` | `SceneLoad` → `/play` → generation bump (a game-mode restart remounts the viewer) |
| `src/phaser/system/platform.tsx` | The router-agnostic navigation context: `useUnifiedNavigation`, `NavigationProvider`, `readNavStateStore` |
| `src/phaser/classes/DefaultGameMode.ts` | The sample game and the Blank Canvas starting point: a top-down `SceneController` with Arcade Physics, gems, a following camera, a score, pause and `demo:ping` |
| `src/phaser/classes/PlayerMover.ts` | The sample `ScriptComponent`: moves its game object's Arcade body from the arrow keys or WASD (`speed` property) |
| `src/phaser/classes/NetworkGameMode.ts`, `NetworkPlayer.ts`, `NetworkSampleConfig.ts` | The networked sample (§5b) |
| `server/start-game-server.mjs`, `server/dedicated-session.ts`, `server/vite.server.config.ts` | **The game server's folder** — everything server-side lives in `server/`: the launcher (`npm run game-server`, the local Discord Game Server for the networked sample), the dedicated session module and its Node build (`npm run build:server`). Add server-side code here, never in `tools/` or `src/`. This `server/` layout and its launcher are shared with ThreeTemplate and AppTemplate (`networking.md` §11.2) |
| `src/phaser/globals.ts` | The engine-free `GameManager`: `EventBus` (the toolkit's shared bus), `GlobalState`, `NavigateTo`, `PostProgressStatus`, `DebugState` (development), storage helpers |
| `src/phaser/mount.tsx` | `PhaserMount`: the SSR-safe lazy mount for other hosts (Next.js, TanStack Start, Remix) |
| `src/routing/router.tsx`, `src/routing/adapter.tsx` | The `/play` route (`PlayRoute`, keyed by the `SceneLoad` generation) and the React Router navigation adapter |
| `src/app.tsx` | The router: Home eager, `/play` lazy-loaded so Phaser stays out of the landing page |
| `src/chrome/` | Splash screen, preloader and the React overlay (menus go here) |
| `src/scripts/` | **Your game modes and script components** |
| `public/` | **Your assets** (images, atlases, tilemaps, audio), queued in a game mode's `loadAssets(load)`; generated art lands in `public/assets/generated/` |
| `vite-engine-chunk-guard.ts` | Fails the build if a page-load chunk reaches Phaser (§9) |

**Read-only to the agent:** `src/phaser/classes/**` and `src/phaser/system/**` are the platform library, and
`src/routing/**` and `src/app.tsx` are the shell's wiring. Read them, copy from them, never edit them. The one
exception is the import line per game mode in `src/phaser/system/phaser.tsx` (§5). `DefaultGameMode.ts` (a
`SceneController`) and `PlayerMover.ts` (a `ScriptComponent`) are the reference implementations to copy from. Never
edit `node_modules/@phaserjs-toolkit/next`.

## 4. The viewer

`PhaserSceneViewer` keeps the other game platforms' viewer props — `fullPage`, `gameMode`, `auxiliaryData`,
`allowQueryParams`, `enableCustomOverlay` (`sceneUrl` and `scriptUrl` are accepted for parity and ignored: a game mode
loads its own assets, and Phaser games bundle their code) — and the navigation-state contract:

```typescript
navigate("/play", { gameMode: "DefaultGameMode" });
navigate("/play", { gameMode: "LevelGameMode", auxiliaryData: { level: 2 } });
```

On the game's `ready` event the viewer:

1. resolves the game mode — the prop, then the navigation state (router state first, the session-stored copy after a
   reload), then `?mode=<GameMode>` in development; a name that is not a registered game mode (a `SceneController` or
   `Phaser.Scene` subclass — script components are registered too) warns and starts `DefaultGameMode`;
2. adds the toolkit's host scene `ToolkitScene` and every registered `Phaser.Scene` class to the game, not started, so
   a running scene can switch to another by key;
3. starts the game mode. A **`SceneController`** starts as `game.scene.start("ToolkitScene", { gameMode,
   auxiliaryData })`: in Phaser's `preload` the host binds the component loop to the scene, makes a `Container` named
   `GameMode`, constructs the controller on it and calls its `loadAssets(load, auxiliaryData)`; in `create` it awaits
   `preCreateScene(auxiliaryData)`, which runs `createScene` with every component paused. A plain **`Phaser.Scene`**
   starts directly, with `auxiliaryData` (when it is an object) as its `init(data)` / `create(data)` data;
4. posts the loader's `progress` as `OnLoadProgress` `{ percent, message }` (0–95, only when the whole percent
   changes). The splash lifts on `OnLoadComplete`: a controller posts it itself through `SceneManager.HideSplashScreen`
   once the scene renders smoothly (no earlier than its `scenePrewarmDurationMs`; `DefaultGameMode` sets 0); for a
   plain scene the viewer posts it on the first frame drawn after its `create` ran.

The route renders it with `key={generation}`, so a `SceneLoad` remounts it: the old game is destroyed and a new one
starts behind the splash. Never two games alive.

## 5. Game modes and script components — where gameplay lives

A game mode is a **`SceneController`** from `@phaserjs-toolkit/next/scenemanager`, in its own file in `src/scripts/`,
registered on import with `SceneManager.RegisterClass("<Name>", <Name>);` and picked by name: the prop, then the
navigation state, then `?mode=` in development, else `DefaultGameMode`. **The class name, the file name and the
registered name are identical.** Register it by adding `import "../../scripts/<Name>";` after the last import line of
`src/phaser/system/phaser.tsx` (the library's own line is `import "../classes/DefaultGameMode";`). In the App Builder
the project's first game mode is already copied into `src/scripts/` and imported there.

- Its constructor is `(transform: ToolkitNode, scene: Phaser.Scene, properties: ScriptComponentProperties = {},
  alias: string = "<Name>")`: `transform` is the host's `GameMode` container, `scene` is the host scene
  (`ToolkitScene`), so all Phaser work goes through `this.scene` (`this.scene.add`, `this.scene.physics`,
  `this.scene.cameras.main`, `this.scene.input`, `this.scene.tweens`).
- `loadAssets(load, data)` (optional) runs in Phaser's `preload`: queue files on `load` (the splash shows their
  progress). `createScene(data)` runs in `create` while every component is paused (`data` is the navigation state's
  `auxiliaryData`). Play then resumes, and the splash lifts through `SceneManager.HideSplashScreen` once the scene
  renders smoothly, no earlier than `scenePrewarmDurationMs` (default 2500 ms; a 2D game sets it to 0 in its
  constructor, as `DefaultGameMode` does). `autoHideSplashScreen = false` keeps the splash up until the game calls
  `SceneManager.HideSplashScreen(this.scene)` itself.
- **Script components** (`ScriptComponent`) have the Babylon Toolkit lifecycle — `awake`, `start`, `ready`, `reveal`,
  `update`, `late`, `step` / `fixed` on a 0.02 s fixed step fed by Phaser's `delta`, `after`, `reset`, `destroy` — on
  the scene's own `update` / `postupdate` events; a paused or sleeping scene ticks nothing, and neither does a
  component on an invisible game object. A component is attached in code to any game object with a transform:
  `new PlayerMover(sprite, this.scene, { speed: 320 })`. `destroy` runs when the component, its game object or its
  scene goes. A game mode is itself a script component, so it has the same lifecycle and helpers
  (`this.getDeltaSeconds()`, `this.getProperty(name, defaultValue)`, `this.transform`, `this.scene`).
- Lookups: `SceneManager.FindScriptComponent(node, "PlayerMover")`, `FindTransformWithScript(scene, klass)`,
  `this.getComponent(klass)`, `this.getChildNode(name)` (by `GameObject.name`, through `Container.list`); copies with
  `SceneManager.InstantiateGameObject(node, scene)` through a registered `GameObjectFactory`;
  `SceneManager.DestroyGameObject(node)`. The host: `SceneManager.GetGame`, `GetActiveCamera`, `GetRenderCanvas`,
  `GetAuxiliaryData`, `GetRootUrl`, each taking the scene. `PhaserToolkit/README.md` maps every Babylon and three name
  to its Phaser one.
- `DefaultGameMode` draws its textures in `loadAssets`, builds a tiled field, a player moved by its `PlayerMover`
  component, pulsing gems and a following camera, posts `game:score` when the score changes, pauses on `game:pause`
  and answers `demo:ping` with `{ pong: true }`.

```typescript
import Phaser from "phaser";
import { SceneController, SceneManager } from "@phaserjs-toolkit/next/scenemanager";
import type { ScriptComponentProperties, ToolkitNode } from "@phaserjs-toolkit/next/scenemanager";
import type { MessageData } from "@phaserjs-toolkit/next/messaging";
import { ShipSteering } from "./ShipSteering";

/** Posted when the score changes. Data: `{ score: number }`. */
const GAME_SCORE_MESSAGE = "game:score";
/** Posted by the overlay to pause or resume. Data: `{ paused: boolean }`. */
const GAME_PAUSE_MESSAGE = "game:pause";
/** The ship's turn rate, in degrees per second. */
const SHIP_TURN_RATE = 180;
/** A 2D game lifts the splash as soon as the scene renders: no shaders to pre-warm. */
const SCENE_PREWARM_MILLISECONDS = 0;

/** A ship that the arrow keys turn, on a starfield loaded from public/. */
export class SpaceGameMode extends SceneController {
    /** Pauses or resumes the host scene (physics, tweens and every script component) when the overlay asks. */
    private readonly pauseHandler = (data: MessageData): void => {
        const isPaused: boolean = (data as { paused?: boolean })?.paused === true;
        if (isPaused) this.scene.scene.pause();
        else this.scene.scene.resume();
    };

    /**
     * Creates the game mode on the host's `GameMode` container.
     * @param transform The container the game mode lives on.
     * @param scene The host scene (`ToolkitScene`).
     * @param properties Host-given properties.
     * @param alias The registered name.
     */
    constructor(transform: ToolkitNode, scene: Phaser.Scene, properties: ScriptComponentProperties = {}, alias: string = "SpaceGameMode") {
        super(transform, scene, properties, alias);
        this.scenePrewarmDurationMs = SCENE_PREWARM_MILLISECONDS;
    }

    /**
     * Queues the art from public/, in Phaser's `preload`; the splash shows the progress.
     * @param load The host scene's loader.
     */
    protected loadAssets(load: Phaser.Loader.LoaderPlugin): void {
        load.image("ship", "assets/generated/ship.png");
        load.image("stars", "assets/generated/stars.png");
    }

    /** Places the starfield and the ship with its steering, and listens to the overlay. Components are paused here. */
    protected async createScene(): Promise<void> {
        const { width, height } = this.scene.scale;
        this.scene.add.tileSprite(0, 0, width, height, "stars").setOrigin(0, 0);
        const ship: Phaser.GameObjects.Image = this.scene.add.image(width / 2, height / 2, "ship");
        new ShipSteering(ship, this.scene, { turnRate: SHIP_TURN_RATE });
        SceneManager.EventBus.OnMessage(GAME_PAUSE_MESSAGE, this.pauseHandler);
        SceneManager.EventBus.PostMessage(GAME_SCORE_MESSAGE, { score: 0 });
    }

    /** Stops listening when the game mode goes (its scene shuts down or the game is destroyed). */
    protected destroy(): void {
        SceneManager.EventBus.RemoveHandler(GAME_PAUSE_MESSAGE, this.pauseHandler);
    }
}

SceneManager.RegisterClass("SpaceGameMode", SpaceGameMode);
```

The component it attaches, `src/scripts/ShipSteering.ts` — a script component looks the same with `ScriptComponent`
as the base class and no `loadAssets` / `createScene`:

```typescript
import Phaser from "phaser";
import { ScriptComponent, SceneManager } from "@phaserjs-toolkit/next/scenemanager";
import type { ScriptComponentProperties, ToolkitNode } from "@phaserjs-toolkit/next/scenemanager";

/** The turn rate when the properties give none, in degrees per second. */
const DEFAULT_TURN_RATE = 180;

/** Turns its game object from the left and right arrow keys. Properties: `turnRate` in degrees per second. */
export class ShipSteering extends ScriptComponent {
    /** The arrow keys; null before `awake` or when the page has no keyboard. */
    private cursors: Phaser.Types.Input.Keyboard.CursorKeys | null = null;
    /** Turn rate, in degrees per second. */
    private turnRate: number = DEFAULT_TURN_RATE;

    /**
     * Creates the component and attaches it to its game object.
     * @param transform The game object it turns.
     * @param scene The scene the game object is in.
     * @param properties `{ turnRate?: number }`, in degrees per second.
     * @param alias The registered name.
     */
    constructor(transform: ToolkitNode, scene: Phaser.Scene, properties: ScriptComponentProperties = {}, alias: string = "ShipSteering") {
        super(transform, scene, properties, alias);
    }

    /** Reads the property and the arrow keys, the first frame the component ticks. */
    protected awake(): void {
        this.turnRate = this.getProperty<number>("turnRate", DEFAULT_TURN_RATE);
        this.cursors = this.scene.input.keyboard?.createCursorKeys() ?? null;
    }

    /** Turns the game object from the held keys, every frame. */
    protected update(): void {
        if (this.cursors == null) return;
        const turnDirection: number = Number(this.cursors.right.isDown) - Number(this.cursors.left.isDown);
        this.transform.angle += turnDirection * this.turnRate * this.getDeltaSeconds();
    }

    /** Forgets the keys when the component, its game object or its scene goes. */
    protected destroy(): void {
        this.cursors = null;
    }
}

SceneManager.RegisterClass("ShipSteering", ShipSteering);
```

Import both files in `src/phaser/system/phaser.tsx` (one import line per file), then open the game mode with
`navigate('/play', { gameMode: 'SpaceGameMode' })` or `/play?mode=SpaceGameMode` in development. To port a Babylon
Toolkit or ThreeToolkit script, change the imports and the node and math types (`PhaserToolkit/README.md` has the
table).

- **Data:** `navigate('/play', { gameMode, auxiliaryData: { level: 2 } })` hands `{ level: 2 }` to the controller's
  `loadAssets` and `createScene`.
- **Physics:** Arcade Physics is on for every scene with no gravity (top-down): `this.scene.physics.add …`. A
  platformer sets the world's gravity in `createScene` (`this.scene.physics.world.gravity.y = 900`), or is written as a
  plain scene with its own config (below).
- **Bus handlers belong to the game mode:** add them in `createScene`, remove them in `destroy`, as `DefaultGameMode`
  does — a game mode that restarts otherwise answers every message twice.
- **The library classes ship no binary assets.** `DefaultGameMode` draws its textures with Graphics in `loadAssets`;
  anything a game loads goes in `public/`.

**Plain `Phaser.Scene` game modes still work.** A `Phaser.Scene` subclass with `super("<Name>")` (or
`super({ key: "<Name>", physics: { arcade: { gravity: { x: 0, y: 900 } } } })`) and the same
`SceneManager.RegisterClass("<Name>", <Name>);` line is a game mode too: `SceneManager.IsPhaserSceneClass` tells the
two kinds apart and the viewer starts it directly, with Phaser's own `init(data)`, `preload()`, `create(data)`,
`update(time, delta)`, so projects written before the toolkit run unchanged. **Script components attached inside a
plain scene tick only if that scene calls `ScriptComponentLoop.Bind(this)`** (from
`@phaserjs-toolkit/next/scenemanager`) in `preload` or `create`; `ToolkitScene` does this for every controller. A plain
scene removes its bus handlers on `Phaser.Scenes.Events.SHUTDOWN` / `DESTROY`. New game modes are `SceneController`s.

### Switching scenes and restarting

- **Inside the running game:** a controller switches to another controller with
  `this.scene.scene.start("ToolkitScene", { gameMode: "GameOverMode", auxiliaryData: { score } })` (the host restarts
  with it; no splash), and a plain scene with `this.scene.start("GameOverScene", { score })`. A HUD or pause scene runs
  beside the game with `this.scene.scene.launch("HudScene")` (a registered plain `Phaser.Scene`). No message, no splash.
- **A full restart behind the splash:** post `SceneLoad` `{ gameMode, auxiliaryData?, title?, color? }` on
  `SceneManager.EventBus` (`SCENE_LOAD_MESSAGE` in `src/phaser/system/sceneload.ts`). `useSceneLoadRequests` navigates
  to `/play` with that game mode and bumps the generation, so the viewer remounts: the game is destroyed and a new one
  starts the destination.
- **From React:** `navigate('/play', { gameMode })` from `useUnifiedNavigation`, or `GameManager.NavigateTo("/play",
  { gameMode })` from code with no hook.

## 5b. Networking

`@phaserjs-toolkit/next/networking` is the Babylon Toolkit Networking in 2D: a module-by-module copy of
`@threejs-toolkit/next/networking` with the same class names (`NetworkRunner`, `NetworkObject`, `NetworkBehaviour`,
`SimulationBehaviour`, `NetworkTransform`, `Networked.*`, `Rpc.define`, `NetworkInput`, `ChangeDetector`,
`NetworkStats`), talking to the same Discord Game Server on the same wire format (network protocol 2).
`PhaserToolkit/docs/networking.md` documents the API and maps every original member to its toolkit name. What is 2D:

- A networked node is a `ToolkitNode` — usually a `Container` holding the sprites. Positions are `PlanarPosition`
  (`{ x, y }`, pixels), rotations are radians (Phaser's `rotation`), distances are pixels; times are seconds.
- `NetworkTransform` replicates `x`, `y` and `rotation` (and `scaleX` / `scaleY` with `syncScale: true`); remote poses
  interpolate along the shortest arc, and `interpolationTarget` names a child that draws the smooth pose.
- `runner.spawn(prefab, { x, y }, angle, inputAuthority)` spawns a runtime prefab: register a factory
  `(runner, position, rotation) => ToolkitNode` in `StartGameArgs.config.runtimePrefabs` that builds the node and
  constructs its `NetworkObject`, `NetworkTransform` and `NetworkBehaviour`s. It runs synchronously on every peer, so
  queue its textures in the game mode's `loadAssets`. Every peer registers the same prefab GUIDs.
- Load the Colyseus client at run time, before `startGame`: `ColyseusTransport.ClientModule = await
  import("@colyseus/sdk")` (`@colyseus/sdk` is an optional peer dependency, so the landing page never loads it).
- Browser peers play `Single`, `Shared`, or `Host` / `Client` (and `AutoHostOrClient`); a `Server` runner runs only in
  Node, on the Discord Game Server (dedicated server, below).

```typescript
// In a SceneController's createScene: join a Shared session and spawn this peer's player.
ColyseusTransport.ClientModule = await import("@colyseus/sdk");
const runner: NetworkRunner = new NetworkRunner(this.scene);
runner.addCallbacks({ onInput: (_runner: NetworkRunner, input: NetworkInput) => input.set<PlayerInput>(this.readInput()) });
const result: StartGameResult = await runner.startGame({
    gameMode: GameMode.Shared,
    sessionName: SESSION_NAME,
    gameId: GAME_ID,
    inputDefinition: PLAYER_INPUT_DEFINITION,
    config: { runtimePrefabs: { [PLAYER_PREFAB_GUID]: buildPlayer } },
});
if (result.ok) runner.spawn(PLAYER_PREFAB_GUID, SPAWN_POSITION, 0, runner.localPlayer);
```

The networked sample: `npm run game-server` (`server/start-game-server.mjs`) runs the Discord Game Server locally
with a test sign-in for the game id `phaser-template` and prints two `/play?mode=NetworkGameMode&token=…` URLs (Shared)
and two with `&net=dedicated` (dedicated server), on `http://localhost:5173` (set `PLAY_ORIGIN`
when the dev server runs elsewhere); open both, each in a visible tab — a hidden tab stops its game loop. `NetworkGameMode` (a `DefaultGameMode` subclass) creates a `NetworkRunner` and starts a **Shared** session, or
Host / Client with `&net=host` in the first tab and `&net=client` in the second, and spawns a `NetworkPlayer`: a
`NetworkBehaviour` with a `NetworkTransform`, moved in `fixedUpdateNetwork` from network input (WASD or the arrow
keys, filled in `onInput`, read with `getInput`), with a networked `score` (`Networked.int()`) posted as `game:score`
only when it changes. F8 toggles `NetworkStats`. `src/phaser/classes/NetworkSampleConfig.ts` holds the input
definition, the runtime prefabs and the classes every peer registers.

**Dedicated server (Server mode).** A Phaser game can run authoritative on the Discord Game Server, exactly as a
three.js one does: the dedicated scene's `sessionModule` names a local ES module whose `startDedicatedSession(context)`
calls `startDedicatedServerSession(context, { gameMode, registerGame, startArguments, onRunnerStarted })` from
`@phaserjs-toolkit/next/headless` (Node only — never import it from browser code, it reaches jsdom). It installs a jsdom
DOM shim once per process, boots a real `Phaser.HEADLESS` game (Arcade physics, Phaser's own loop stopped and stepped by
`HeadlessFrameClock` at 60 fps), runs the registered `SceneController` game mode in a `ToolkitScene` and starts a
`GameMode.Server` runner on it; browsers join as `GameMode.Client`. The handle is `{ runner, game, scene, stop() }`.
The same game mode runs in both places, so its `createScene` follows the headless rules:

- **No art on the server.** `SceneManager.IsHeadless(this.scene)` is true there and the toolkit skips `loadAssets`;
  draw sprites, text and tile layers only when `!SceneManager.IsHeadless(this.scene)`, and give every Arcade body an
  explicit size (there are no textures to size it).
- **Data files come from the scene folder.** The server's `sceneFile` is a map JSON (Tiled), never opened by the server
  itself: on the server read it with `await SceneManager.ReadSceneFile(this.scene)` (or a path relative to the scene
  folder) and add it with `this.scene.cache.tilemap.add(key, { format: Phaser.Tilemaps.Formats.TILED_JSON, data })`;
  in the browser queue it with `load.tilemapTiledJSON` in `loadAssets`. Build colliding layers on both sides.
- **Gameplay moves on the authority, in `fixedUpdateNetwork`**, so Shared, Host and Server mode move a player the same
  way and `NetworkTransform` replicates the result.

In the template: `/play?mode=NetworkGameMode&net=dedicated` joins the dedicated session `phaser-template-dedicated`
(without `net=dedicated` it stays Shared); `npm run game-server` first runs `npm run build:server` (`server/vite.server.config.ts`: Vite bundles
`server/dedicated-session.ts` into the git-ignored `dist-server/`, with `jsdom` and `phaser` left external — `jsdom` is
a development dependency) and then starts the server with the on-demand scene `phaser-sample` (`sceneRoot`
`public/maps/`, `sceneFile` `sample-arena.json`, a walled arena the browser draws and the server collides against). The
session module calls `installHeadlessEnvironment()` before it imports the sample classes (they import Phaser), and
shares `NetworkSampleConfig.ts` with the page, so their prefab tables match. The contract and limits are in
`PhaserToolkit/docs/networking.md` › Dedicated server.

**Not in 1.0.0** (follow-ups, `PhaserToolkit/docs/networking.md` › Not in 1.0.0): `NetworkRigidbody` (an Arcade
physics adapter; meanwhile a `NetworkTransform` replicates a body the game moves itself), lag compensation and
hitboxes, the animator (replicate an animation key with `Networked.string()`), networked scene loading, and components
authored in Tiled object properties.

**Player services.** Sign-in, saves, profiles, leaderboards, the shop, invites and joining a room with the player's
sign-in go through the Discord Game Client (`@codewrx/discord-game-client`), the same client every game platform uses;
it loads without the engine or a network session, and the Phaser template already carries it. Read `game-client.md`
before writing any of them, and `networking.md` §16 for the one rule: player services through the Discord Game
Client, gameplay over the network through the toolkit.

## 6. The message bus

`GameManager.EventBus` (`src/phaser/globals.ts`) and `SceneManager.EventBus` are one `WindowMessageBus`, the
toolkit's shared bus (`getSharedMessageBus()` from `@phaserjs-toolkit/next/messaging`, a page-wide singleton). It
implements the contract of `@phaserjs-toolkit/next/protocol` (byte-identical to the other toolkits' and templates'
`protocol.ts`): the Babylon Toolkit EventBus API — `OnMessage`, `PostMessage`, `RemoveHandler`, `ResetHandlers`,
`Dispose` — plus `Request` (and `Reply` to answer one), over `window.postMessage` in the envelope
`{ source: "eventbus", message, data?, binary?, requestId?, replyTo? }`.

- **Delivery is asynchronous** (`window.postMessage`), as on ThreeJS: a handler runs on a later task, never inside
  `PostMessage`. Phaser runs in the host page itself — no frame — so the bus posts to `window` with the page's own
  origin and delivers only messages from this window and origin that carry the `"eventbus"` tag.
- `binary` is **transferred**: the sender's `ArrayBuffer` is detached after `PostMessage`.
- A `Request` gets a `requestId`; the answer repeats it in `replyTo`. Replies settle their request and never reach
  handlers. `Request` rejects after its timeout (default 5000 ms, `DEFAULT_REQUEST_TIMEOUT_MILLISECONDS`) or when the
  bus is disposed.
- The bridge's own names are in `BridgeMessage` (`OnLoadProgress`, `OnLoadComplete`, …); game code never posts the
  `bridge:*` names, and `bridge:ready` / `bridge:hello` / `bridge:pointer-lock` are not used (no frame, no handshake).

| Message | Direction | Data |
|---|---|---|
| `OnLoadProgress` (`BridgeMessage.LoadProgress`) | viewer / game → splash | `{ percent, message }`; `GameManager.PostProgressStatus(status)` posts a status line with no percent |
| `OnLoadComplete` (`BridgeMessage.LoadComplete`) | game mode / viewer → splash | none; lifts the splash (`SceneManager.HideSplashScreen` posts it once) |
| `game:score` | game → overlay | `{ score }`, posted at start and then only when the score changes |
| `game:pause` | overlay → game | `{ paused }`; the game mode calls `this.scene.scene.pause()` / `resume()` |
| `demo:ping` | overlay → game, request | answered with `{ pong: true }` |
| `SceneLoad` | game → host | `{ gameMode, auxiliaryData?, title?, color? }`; restarts the game with that game mode (§5) |

The game's own messages follow the same pattern: a `domain:event` name, a small JSON payload, posted once on the frame
the event happens.

```typescript
// Game → overlay: in the game mode, a discrete event on the frame it happens.
SceneManager.EventBus.PostMessage("game:score", { score: this.score });
```

```tsx
// In the React overlay (src/chrome/overlay.tsx): keep only discrete state.
useEffect(() => {
    const handleScore = (data: MessageData): void => setScore((data as { score: number }).score);
    GameManager.EventBus.OnMessage("game:score", handleScore);
    return () => GameManager.EventBus.RemoveHandler("game:score", handleScore);
}, []);
```

```typescript
// Requests: the game answers with Reply (the envelope carries the requestId) ...
SceneManager.EventBus.OnMessage("demo:ping", (_data, envelope) => SceneManager.EventBus.Reply(envelope, { pong: true }));
// ... and React awaits the reply's data, or catches the timeout.
const reply = await GameManager.EventBus.Request<{ pong: boolean }>("demo:ping", null, 3000);
```

**Discrete events only.** Per-frame values (speed, timers, bars, positions) never cross the bus (§8).

## 7. Loading and assets

- **Assets live in `public/`** and are queued in the game mode's `loadAssets(load)` (a plain scene's `preload()`) on
  Phaser's loader, by a path relative to the page: `load.image("hero", "assets/hero.png")`, `load.spritesheet(…)`,
  `load.atlas(…)`, `load.tilemapTiledJSON(…)`, `load.audio(…)`. The build uses a relative base, so never start the path with
  `/`.
- **Generated art and sounds** (the App Builder's `generate_image` / sound generation, or the KIE / Higgsfield backends
  in a terminal host) land in `public/assets/generated/`; load them by the path they were saved at
  (`assets/generated/<file>`).
- **Lowercase file names.** Every build output path must be lowercase (`vite-lowercase-output.ts`), `public/` included:
  name new files and their references in lowercase.
- **The splash shows the loader's progress.** The viewer forwards the loader's progress as `OnLoadProgress`; the splash
  lifts once `createScene` has run and the scene renders (§4). Long work in `createScene` can add status lines with
  `GameManager.PostProgressStatus("Building the level ...")`. The game draws no loading screen of its own.
- **Textures drawn in code** (Graphics → `generateTexture`, as `DefaultGameMode` does) need no file at all; prefer them
  for simple shapes and placeholders.

## 8. UI — where HUD and menus go

- **Menus, dialogs, screens, the splash and the pause menu** are React: `src/chrome/overlay.tsx` (`CustomOverlay`) and
  the shared splash, exactly as on every game platform. The overlay talks to the game only through
  `GameManager.EventBus`.
- **The in-game HUD** is drawn by Phaser — a HUD scene launched beside the game mode, or text and images with
  `setScrollFactor(0)` — or is DOM above the canvas.
- **Per-frame values never go through React state and never cross the bus.** Draw them in the game, or render a DOM
  HUD once and let one frame loop (`useFrameLoop`, `ui-design-system.md`) read the values from the game
  (`GameManager.GlobalState`, or a getter the game mode exposes) and write them through refs, only when the shown
  value changes. React keeps only discrete state (screens, pause, score, lives). This is **Game UI Performance —
  ENFORCED** in `reference.md`; UI that breaks it is not finished.
- **Pause:** the overlay posts `game:pause` `{ paused: true }` when its menu opens and `{ paused: false }` when it
  closes; the game mode pauses its host scene (`this.scene.scene.pause()` in a controller, `this.scene.pause()` in a plain
  scene), which stops physics, tweens and every script component, so nothing reads keys while the menu is up.

## 9. The landing page never loads Phaser

Home and everything it imports stay Phaser-free: the engine loads only with the `/play` chunk. `src/app.tsx`
lazy-loads `src/routing/router.tsx`; `vite.config.ts` puts `node_modules/phaser` in the `phaser` chunk; and
`vite-engine-chunk-guard.ts` fails the build if a page-load chunk imports the `phaser` chunk or bundles any Phaser
module itself. `src/pages/**`, `src/components/**` and `src/chrome/**` never import `phaser` at run time; the chrome
imports `GameManager` from `../phaser/globals`, which imports Phaser with `import type` only and the bus from
`@phaserjs-toolkit/next/messaging`, which loads no Phaser. `@phaserjs-toolkit/next/toolkitscene` is the toolkit's only
module that loads Phaser at run time, and only the viewer imports it. Import Phaser as `import Phaser from "phaser";`
in game modes and components only.

`vite.config.ts` sends `Cross-Origin-Opener-Policy: same-origin` and `Cross-Origin-Embedder-Policy: credentialless` in
development and preview, the same isolation as the other starters.

## 10. Checking the game — `check_game` and `DebugState`

In the App Builder, verify every build with **`check_game`, passing the game mode's registered name**. It opens
`/play` with that game mode and reads, inside the page:

```javascript
const state = window.GameManager?.DebugState;          // development builds only
const running = state?.game?.isRunning === true && !!state.scene;
const ready = running && (state.game.loop?.frame ?? 0) > 1;
const objects = state?.scene?.children?.list?.length ?? 0;   // display-list objects of the scene created last
```

`DebugState` is `{ game: Phaser.Game; scene: Phaser.Scene | null }`, set by the viewer through
`GameManager.SetDebugState` in development only (`window.GameManager` is exposed then too): `scene` is null until a
registered scene's `create` runs, then the scene created last — `ToolkitScene` for a `SceneController` game mode, the
game mode's own scene for a plain one; the whole state is null after teardown. Without it the
check falls back to "a canvas with a size exists". In a terminal host, drive `/play?mode=<GameMode>` with `bt-cdp.mjs`
and read the same values; `bt-profile` reads `window.GameManager.DebugState.game.loop` too.

## 11. Phaser 4 — where the API is

Phaser 4 changed some Phaser 3 APIs: filters instead of FX pipelines, `setTint(...).setTintMode(...)` instead of
`setTintFill`, `Phaser.Math.Vector2` instead of `Geom.Point`, and more. Most tutorials and most training data are
Phaser 3. Before using an API from memory or a tutorial, check the installed package:

- **`node_modules/phaser/types/phaser.d.ts`** — the full type declarations. Search it; never read it whole.
- **`node_modules/phaser/skills/`** — Phaser's own task guides for Phaser 4.3.0, one folder per topic with a
  `SKILL.md`. Start with `phaser4-core` (the rules for all Phaser 4 code and which guide covers each task), then
  `v3-to-v4-migration` when porting Phaser 3 code; others include `scenes`, `loading-assets`, `physics-arcade`,
  `tilemaps`, `cameras`, `tweens`, `particles`, `input-keyboard-mouse-touch`, `text-and-bitmaptext`,
  `filters-and-postfx` and `scale-and-responsive`.
- Phaser's API documentation: https://docs.phaser.io.

## 12. Checklist

- [ ] The project is Phaser (`src/phaser/` with `src/phaser/system/phaser.tsx`, `phaser` in `package.json`); the
      toolkit is `@phaserjs-toolkit/next` — no `three`, `@babylonjs/*`, `@babylonjs-toolkit/*` or `@threejs-toolkit/*`
      import.
- [ ] Gameplay is a `SceneController` from `@phaserjs-toolkit/next/scenemanager` in `src/scripts/<Name>.ts` (constructor
      alias `"<Name>"`, `loadAssets` / `createScene`) plus `ScriptComponent`s attached to game objects, each ending in
      `SceneManager.RegisterClass("<Name>", <Name>);` — class, file and registered name identical — and imported once
      in `src/phaser/system/phaser.tsx`. Nothing else in `src/phaser/classes/**`, `src/phaser/system/**`,
      `src/routing/**`, `src/app.tsx` or `node_modules/@phaserjs-toolkit/next` was edited.
- [ ] A plain `Phaser.Scene` game mode, if any, calls `ScriptComponentLoop.Bind(this)` before it attaches components.
- [ ] Play starts only through `navigate('/play', { gameMode: '<Name>' })`; game modes switch with
      `this.scene.scene.start("ToolkitScene", { gameMode })`, and a full restart posts `SceneLoad`.
- [ ] Assets are queued in `loadAssets(load)` from `public/` (generated art from `public/assets/generated/`), with
      lowercase names.
- [ ] React and the game talk only through `GameManager.EventBus` / `SceneManager.EventBus` (`OnMessage`,
      `PostMessage`, `Request`, `Reply`; asynchronous), with discrete events; each game mode removes its handlers in
      `destroy`.
- [ ] Networked play uses `@phaserjs-toolkit/next/networking` (`NetworkRunner`, `NetworkBehaviour`, `NetworkTransform`)
      with the Colyseus client loaded at run time; player services go through the Discord Game Client.
- [ ] Menus are React; the HUD is Phaser-drawn or DOM fed by one frame loop through refs; no per-frame value on the bus
      or in React state; the overlay's `game:pause` pauses the scene.
- [ ] The landing page and the chrome never import Phaser; `npm run build` passes the engine-chunk guard.
- [ ] Phaser 4 APIs were checked against `node_modules/phaser/types/phaser.d.ts` or `node_modules/phaser/skills/`,
      not Phaser 3 memory; nothing claims a WebGPU renderer.
- [ ] `check_game` passes with the game mode's registered name.
