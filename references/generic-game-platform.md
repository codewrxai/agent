# Generic Engine Game Platform (1.1.0)

**IMPORTANT. THIS DOCUMENT IS THE REFERENCE FOR THE GENERIC WINDOW GAME PLATFORM. READ IT TO THE END BEFORE BUILDING,
EMBEDDING OR BRIDGING AN HTML GAME IN THE GAME FRAME.**

Generic Engine is one of the six **game platforms** of the multi-platform stack: BabylonJS (the default), ThreeJS,
Phaser, Unity WebGL, Unreal Engine WASM and Generic Engine. All six share the same React app shell, landing page,
splash, overlay, navigation contract and message contract; the only real difference is what renders on the `/play`
route. On this game platform `/play` renders `WindowSceneViewer`, which plays **any HTML game** — a PixiJS game, a
Phaser game brought from elsewhere, another engine's web export, or plain canvas code — in an iframe, and the
**`public/codewrx-bridge.js` script** is the message bridge between that game page and React.

**A Phaser 2D game the agent writes from scratch belongs on the Phaser game platform** (`phaser-game-platform.md`):
there Phaser runs in the page itself, game modes are registered `SceneController`s from `@phaserjs-toolkit/next` and the
agent builds the game directly. Generic Engine is for any other HTML game, and for games that already exist as a web page.

| Read together with | For |
|---|---|
| `unity-engine-platform.md` §5, `unreal-engine-platform.md` §4 | The same message contract and handshake, seen from the engine platforms |
| `react-framework.md` | The React chrome every game platform shares (splash, overlay, router, navigation adapters) |
| `ui-design-system.md` | Where menus go, **Live HUD Values — ENFORCED**, **Per frame or not** |
| `phaser-game-platform.md` | The Phaser game platform, for Phaser 2D games written from scratch |
| `project-installer.md` | Picking the starter by game platform (WindowTemplate for Generic Engine) |
| `game-client.md` | The Discord Game Client the page runs for the game (§4, *Discord Game Client calls*) |

---

## 1. What Generic Engine is — and what it is not

- **The game is a web page.** It lives in the project, in `game/` (`game/index.html` + `game/main.ts`), and is built
  by the same `npm run build` as the host page. A game served somewhere else plays from its URL instead (§7).
- **No companion project.** There is no engine project, no Unity or Unreal editor, no class library and no scaffolded
  game class. In the App Builder a new Generic Engine project still needs the Desktop Client Bridge enabled and a
  helper online (no engine is checked); an existing project never waits on it.
- **The host page bundles no game engine.** Phaser, PixiJS or any other game library is installed with npm and imported
  only by the game page (`game/main.ts`); the engine-free chunk guard keeps it out of the host page's chunks (§6).
- **Phaser or PixiJS alone does not make a project Generic Engine.** The markers are a `src/window/` folder and
  `public/codewrx-bridge.js` (`reference.md` › **Which game platform is this project**). A `phaser` dependency with a
  `src/phaser/` folder is the Phaser game platform; Phaser or PixiJS inside a project with `src/window/` is
  Generic Engine.
- **Two different things are called `CodewrxBridge`.** `window.CodewrxBridge`, defined by `public/codewrx-bridge.js`,
  is the Generic Engine platform's own game-side bridge, a plain script for any HTML page. The `CodewrxBridge` **WebGL
  template** of the `com.codewrx.webmessagebus` package belongs to the Unity WebGL game platform
  (`unity-engine-platform.md` §4) and has nothing to do with this script beyond the name and the contract they both
  speak. Never install the Unity package for a Generic Engine game, and never copy this script into a Unity build.

In the App Builder the platform id is `generic` and its label is **Generic Engine**, last on the platform card (Phaser,
ThreeJS, BabylonJS, Unity Engine, Unreal Engine, Generic Engine). It is not the default: a project whose user picks no
platform is BabylonJS. `check_game` judges the game frame — the frame loaded and the bridge connected — exactly as it
does for Unreal Engine and Unity WebGL.

## 2. The pieces

| Piece | Where | What it is |
|---|---|---|
| WindowTemplate | `StarterProjects/WindowTemplate` (GitHub `codewrxai/WindowTemplate`) | The React web app: `WindowSceneViewer` in `/play`, `FrameMessageBus`, the scene list, the game page and its sample game |
| `WindowSceneViewer` | `src/window/system/window.tsx` | The `/play` viewer: bus, scene changer, splash, frame, overlay |
| `FrameMessageBus` | `src/messaging/FrameMessageBus.ts` | The host side of the bridge, identical in WindowTemplate, UnityTemplate and UnrealTemplate |
| The bridge script | `public/codewrx-bridge.js`, served at `/codewrx-bridge.js` | The game side of the bridge: a dependency-free classic script that defines `window.CodewrxBridge` (§5) |
| The sample game | `game/index.html`, `game/main.ts` | A small plain-canvas game (no library): collect the targets, with a score. It uses the bridge and posts `game:score` only when the score changes |

## 3. Create a project

Copy `StarterProjects/WindowTemplate` to a new folder, then:

```bash
npm install
npm run dev            # http://localhost:5173 — Home, then Play opens the sample game in the frame
npm run build          # type-check and build both pages (index.html and game/index.html) into dist/
npm run lint
```

### Layout

| Path | What it is |
|---|---|
| `src/window/system/viewer.tsx`, `src/window/system/frame.ts` | `BaseWindowViewer`: the iframe (class `game-frame`), its attributes and focus |
| `src/window/system/window.tsx` | `WindowSceneViewer`: bus, scene changer, splash, frame, overlay |
| `src/window/system/sceneload.ts` | Scene change rules (§4, *Levels are optional*): `SceneChanger`, `parseSceneUrl`, `withLevel`, `SCENE_LOAD_MESSAGE` |
| `src/window/system/platform.tsx` | The router-agnostic navigation context |
| `src/window/globals.ts` | The engine-free `GameManager`: `EventBus`, `GlobalState`, `NavigateTo`, `RequestScene`, `PostProgressStatus` |
| `src/messaging/protocol.ts` | The message contract, identical in every multi-platform template |
| `src/messaging/FrameMessageBus.ts`, `src/messaging/GameClientBridge.ts` | The host side of the bridge and the Discord Game Client bridge (identical in the three iframe starters) |
| `src/config/scenes.ts` | The one place scenes are listed |
| `src/chrome/` | Splash, preloader, overlay (menus go here) |
| `game/index.html`, `game/main.ts` | The game page and its entry — the game's own code and libraries live here |
| `public/codewrx-bridge.js` | The game-side bridge script |
| `vite.config.ts`, `vite-engine-chunk-guard.ts` | Two inputs (`index.html`, `game/index.html`), COOP / COEP headers, and the guard that keeps game libraries out of the host page |

`src/window/` is the framework folder: `src/window/system/` is read-only to the agent, like `src/unity/system/` on Unity
WebGL. `WindowSceneViewer` keeps `UnitySceneViewer`'s props (`fullPage`, `gameMode`, `sceneUrl`, `auxiliaryData`,
`allowQueryParams`, `enableCustomOverlay`), the navigation-state contract and the `key={generation}` remount.

### Multiplayer

Multiplayer on this game platform is whatever networking the game in `game/` bundles. The toolkit's networked game
server (`networking.md` §11.2) is not used here: WindowTemplate has no `server/` folder and no `npm run game-server`,
and none is to be added. Player services and the room hand-over still come from the Discord Game Client
(`game-client.md`), called through the bridge.

## 4. The message contract and the handshake

The contract is the one in `unity-engine-platform.md` §5 and `unreal-engine-platform.md` §4 — never a different one.
Every message, both ways, is the Babylon Toolkit EventBus envelope from `src/messaging/protocol.ts`:

```typescript
{ source: "eventbus", message: "game:score", data?: …, binary?: ArrayBuffer, requestId?: number, replyTo?: number }
```

On the web side, `GameManager.EventBus` (`src/window/globals.ts`) is a `FrameMessageBus` while a game is mounted, with
the toolkit EventBus API — `OnMessage`, `PostMessage`, `RemoveHandler`, `ResetHandlers`, `Dispose` — plus `Request`. It
posts only to the frame's window with the game's origin (from the scene URL) as the target — never `*` — and accepts
only messages whose `event.source` is that window at that origin.

**Handshake.** `CodewrxBridge.start()` posts `bridge:ready` `{ protocol: 1 }` to the parent frame every 500 ms, at most
20 times, until the host answers `bridge:hello` `{ protocol, gameMode, auxiliaryData }`. That first `bridge:hello` pins
the host's origin in the game: from then on the script accepts messages only from `window.parent` at that origin and
posts only to that origin, never `"*"`. Posts made on either side before the answer are held and sent in order after
it. A late `bridge:ready` still connects.

**Load events.** The game reports its own loading: `CodewrxBridge.progress(percent, message)` posts `OnLoadProgress`
`{ progress, message }` (clamped to 0–100) and `CodewrxBridge.complete()` posts `OnLoadComplete`, which lifts the React
splash. The game page draws no splash of its own — the React splash is the only splash.

| Message | Direction | Data |
|---|---|---|
| `bridge:ready` | game → host | `{ protocol: 1 }`, repeated until answered |
| `bridge:hello` | host → game | `{ protocol: 1, gameMode, auxiliaryData }`; pins the host's origin, then held posts flush |
| `OnLoadProgress` / `OnLoadComplete` | game → host | `{ progress, message }` / none |
| `bridge:exit` | game → host | `{ code, message }` |
| `bridge:pointer-lock` | host → game | `{ wanted }` (§9) |
| `bridge:open-level` | host → game | `{ level }` — optional, only for a game with levels |
| `bridge:level-changed` | game → host | `{ level }` — optional, after a level the host asked for has loaded |
| `gameClient:call` / `gameClient:result` / `gameClient:event` | game → host / host → game / host → game | JSON text; see *Discord Game Client calls* below |

The script owns `bridge:ready`, `bridge:hello` and `bridge:pointer-lock`; game code uses `start()`, `progress()`,
`complete()`, `exit()` and `onPointerLock()` for them and never posts those names itself.

**Levels are optional.** A scene URL is a game page, optionally with a start level:
`…/game/index.html?level=<LevelName>`. `src/window/system/sceneload.ts` (`SceneChanger`) changes scene:

- **A level of the page the frame already shows, bridge connected:** the frame stays. The host posts `bridge:open-level`
  `{ level }`, and the splash shows until the game posts `bridge:level-changed` `{ level }`. A game with levels handles
  it with `CodewrxBridge.on("bridge:open-level", …)`, loads the level and answers with
  `CodewrxBridge.post("bridge:level-changed", { level })`; a change not answered within 30 seconds
  (`LEVEL_CHANGE_TIMEOUT_MILLISECONDS`) remounts the frame instead.
- **A scene URL with no level, another page, or a game without the bridge:** the frame is created again with the new
  scene URL. A game without levels needs no code for this.

From the game, post `SceneLoad` with `{ level }` or `{ sceneUrl }`; from React code, call
`GameManager.RequestScene(url)`.

**Discord Game Client calls.** The Discord Game Client runs in the host page (`src/config/gameClient.ts`), started on
the frame's bus by `startGameClientBridge(bus, gameClient)` (`src/messaging/GameClientBridge.ts`); the game never talks
to Supabase itself. Each message carries JSON **text**: the game posts `gameClient:call` with
`{ "callId", "part", "method", "arguments" }`, the page answers `gameClient:result` with `{ "callId", "result" }`, and
the client's events reach the game as `gameClient:event` with `{ "name", "data" }`. Without a Game Backend every call
answers `refused` `notConfigured`. The parts and methods are in `game-client.md`.

```javascript
/** Calls waiting for their `gameClient:result`, by call id. */
const pendingGameClientCalls = new Map();
let nextGameClientCallId = 1;

CodewrxBridge.on("gameClient:result", (text) => {
    const answer = JSON.parse(text);
    const settle = pendingGameClientCalls.get(answer.callId);
    if (settle == null) return;
    pendingGameClientCalls.delete(answer.callId);
    settle(answer.result);
});

/**
 * Runs one Discord Game Client call in the host page.
 * @param {string} part The client part, for example `"leaderboards"`.
 * @param {string} method The part's method, for example `"post"`.
 * @param {unknown[]} callArguments The method's arguments, exactly as the page would pass them.
 * @returns {Promise<unknown>} The call's result.
 */
function callGameClient(part, method, ...callArguments) {
    const callId = nextGameClientCallId++;
    return new Promise((resolve) => {
        pendingGameClientCalls.set(callId, resolve);
        CodewrxBridge.post("gameClient:call", JSON.stringify({ callId, part, method, arguments: callArguments }));
    });
}
```

## 5. The `CodewrxBridge` API

Include the script with one classic script tag before the game's own code, then call `start()`:

```html
<script src="/codewrx-bridge.js"></script>
```

It is dependency-free and needs no build step, so the same file works for the Vite-built `game/` page, a hand-written
page and a game that loads its library from a CDN. It defines one object, `window.CodewrxBridge`:

| Member | Purpose |
|---|---|
| `start(options?)` → `Promise<boolean>` | Starts the handshake (§4). Resolves `true` once the host answers, `false` with no host or when it never answers. `options.onConnected(bridge)` runs once connected. Calling it again returns the same answer |
| `progress(percent, message?)` | Posts `OnLoadProgress` `{ progress, message }`, the percent clamped to 0–100 |
| `complete()` | Posts `OnLoadComplete`; the host lifts its splash |
| `post(message, data?, binary?)` | Posts any message; an `ArrayBuffer` in `binary` is transferred, never encoded. Held until the handshake |
| `on(message, handler)` / `off(message, handler)` | Per-name handlers; `handler(data, envelope)` receives the data and the whole envelope |
| `reply(requestEnvelope, data?, binary?)` | Answers a request the host made with `GameManager.EventBus.Request` (the envelope's `requestId` goes back as `replyTo`) |
| `request(message, data?, timeoutMilliseconds = 5000)` → `Promise` | Asks the host; resolves with the reply's data (matched by `requestId` / `replyTo`), rejects on timeout |
| `gameMode`, `auxiliaryData` | What the host sent in `bridge:hello` (`null` before it, or with no host) |
| `isConnected`, `pointerLockWanted` | Handshake state; whether the host lets the game hold the pointer and keyboard |
| `onPointerLock(handler)` → remover | Calls `handler(wanted)` on every `bridge:pointer-lock` (§9) |
| `exit(code, message)` | Posts `bridge:exit` `{ code, message }` |

**No host, no problem.** Opened on its own (no parent frame), every call is a no-op — `start()` resolves `false` and
`request()` rejects — and the game still runs, so a game page can be developed and tested by itself.

### Worked example — game → host

The game posts the score once, on the frame it changes (a discrete event):

```javascript
CodewrxBridge.start();

/**
 * Adds points and tells the web app the new score.
 * @param {number} points The points the player just won.
 */
function addScore(points) {
    score += points;
    CodewrxBridge.post("game:score", { score });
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

```javascript
CodewrxBridge.on("game:pause", (data) => {
    isPaused = data != null && data.paused === true;
});
```

### Requests

Host asks, game answers — the overlay's **Ping** button calls `demo:ping`:

```javascript
CodewrxBridge.on("demo:ping", (data, envelope) => CodewrxBridge.reply(envelope, { pong: true }));
```

```typescript
const reply = await GameManager.EventBus.Request<{ pong: boolean }>("demo:ping");   // rejects after 5000 ms
```

Game asks, host answers: `const profile = await CodewrxBridge.request("profile:get");` (rejects after 5000 ms, or the
timeout given). The host answers from a handler with the envelope's `requestId`; the reply carries it back in
`replyTo`.

## 6. Bringing a PixiJS, Phaser or hand-written game

The game page is `game/index.html` with its entry `game/main.ts`, a second Vite input next to `index.html`:

1. **Install the library** in the project — `npm install phaser` or `npm install pixi.js` — and import it in
   `game/main.ts` (or in modules it imports). Never import it from `src/`: the host page bundles no game engine, and the
   engine-free chunk guard fails the build if the host entry pulls a game or engine library in. The guard checks only the
   host page's chunks; the game page may bundle anything.
2. **Include the bridge** in `game/index.html` before the game's entry:

   ```html
   <script src="/codewrx-bridge.js"></script>
   <script type="module" src="./main.ts"></script>
   ```

3. **Start, report, complete.** Call `CodewrxBridge.start()` first, `progress()` while assets load (a Phaser loader's
   `progress` event, PixiJS `Assets.load`'s progress callback, or your own steps), and `complete()` once the game is
   playable.
4. **Give the pointer and keyboard back** on `onPointerLock` (§9).
5. **Post discrete events only** (§10).

Replace the sample game rather than adding a second page next to it; `src/config/scenes.ts` already points at
`/game/index.html`. A hand-written game needs no library at all — the sample game is plain canvas code.

## 7. Where the game is served — same origin or an external URL

`src/config/scenes.ts` is the one place scenes are listed. Each entry is `{ id, label, url }`; Home shows one button per
scene and the overlay menu lists them, each opened through `sceneUrlOf(entry)`.

- **Same origin (the default).** With no `VITE_SCENE_BASE_URL`, the single default entry is the project's own `game/index.html` (resolved against the app's base, so
  `/game/index.html` in dev), served by the same dev server and built into the same `dist/`. Nothing else is needed.
- **An external game.** `VITE_SCENE_BASE_URL` points the frame at a game served somewhere else, and `VITE_SCENE_LIST`
  (`Label|url,Label|url`, each URL relative to `VITE_SCENE_BASE_URL` or absolute) names several of its pages. That server must send
  `Cross-Origin-Resource-Policy: cross-origin` on every file, and the game page itself must send
  `Cross-Origin-Embedder-Policy: require-corp` (or `credentialless`), because the host page is cross-origin isolated (it
  sends COOP `same-origin` and COEP `credentialless`) and a frame inside it must opt in to isolation too. Without both
  headers the browser blocks the frame ("refused to connect") and the game never loads. The external
  game page includes its own copy of `codewrx-bridge.js`.

## 8. A game without the bridge

The bridge is not required. When the frame has loaded and no `bridge:ready` arrives within 4 seconds
(`DEFAULT_READY_TIMEOUT_MILLISECONDS`), the viewer lifts the React splash, leaves the bus disconnected and logs one
console warning naming the fix: include `/codewrx-bridge.js` and call `CodewrxBridge.start()`. The game still shows and
plays. Posts stay queued and `Request` calls time out; scene changes remount the frame. A late `bridge:ready` still
connects.

## 9. Pointer lock with React menus

The overlay posts `bridge:pointer-lock` `{ wanted: false }` when its menu opens and `{ wanted: true }` when it closes.
The script lets go of a held pointer lock when it is not wanted and calls every `onPointerLock` hook; the hook is where
the game stops handling keys, and where it takes them back:

```javascript
CodewrxBridge.onPointerLock((wanted) => {
    acceptsInput = wanted;
});
```

## 10. UI — where HUD and menus go

- **Menus, dialogs, screens, Home, the splash, the loading screen and the pause menu over the game** are React:
  `src/chrome/overlay.tsx` and the shared splash, exactly as on every game platform.
- **The in-game HUD is the game's own** — drawn in its canvas, or DOM inside the game page, by the game's own code.
- **Per-frame HUD values never cross the bridge** — positions, timers, bars and speeds stay in the game and its HUD.
  The bridge carries discrete events only (a score change, a level end), posted once on the frame they change. This is
  **Game UI Performance — ENFORCED** in `reference.md`.

## 11. Checklist

- [ ] This is the Generic Engine game platform (`src/window/`, `public/codewrx-bridge.js`) — not a project that only
      has `phaser` or `pixi.js` in its `package.json`, and not a Phaser project (`src/phaser/`), which is the Phaser
      game platform.
- [ ] The game page includes `/codewrx-bridge.js` and calls `CodewrxBridge.start()`, `progress()` and `complete()`;
      the window `CodewrxBridge` script is not confused with the Unity WebGL template of the same name.
- [ ] Game libraries are installed with npm and imported only by `game/`; the host page bundles no game engine and
      `npm run build` passes the engine-free guard.
- [ ] The game is in `game/` (same origin), or an external URL through `VITE_SCENE_BASE_URL` served with
      `Cross-Origin-Resource-Policy: cross-origin` on every file and `Cross-Origin-Embedder-Policy: require-corp` (or
      `credentialless`) on the game page.
- [ ] React and the game talk only through `GameManager.EventBus` (`OnMessage`, `PostMessage`, `Request`) and
      `CodewrxBridge`; the bridge's posts go to the host's pinned origin, never `"*"`.
- [ ] Menus are React (with `bridge:pointer-lock` answered by `onPointerLock`); the HUD is drawn by the game; no
      per-frame value crosses the bridge.
- [ ] No companion engine project was created, and nothing waited on the Desktop Client Bridge.
