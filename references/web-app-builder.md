## Babylon Toolkit App Builder — Cloning Starter Project Installations

**IMPORTANT. THIS DOCUMENT PROVIDES CRUCIAL BABYLON TOOLKIT APP BUILDER PLATFORM INSTRUCTIONS. ALWAYS READ THIS ENTIRE DOCUMENT TO THE END OF FILE**

This platform runs inside a WebContainer, but it is **not** Bolt.new and **not** a generic app builder. When the Platform Detection Table resolves to this row, this document wins over every other platform reference.

### There is nothing to clone (BLOCKING — this replaces Step 0.3)

* The project is **already scaffolded before you run**. The platform mounts the official starter of the project's game platform: ThreeTemplate for ThreeJS (`src/three/`), PhaserTemplate for Phaser (`src/phaser/`, a Phaser 4 2D game written as registered `SceneController` game modes on `@phaserjs-toolkit/next`: no companion project, `phaser-game-platform.md`), AppTemplate for BabylonJS (`babylonjs` ES6 packages + React + Vite, the ReactFramework submodule already mounted at `src/babylon`, `strict mode` already removed), UnityTemplate for Unity Engine, UnrealTemplate for Unreal Engine and WindowTemplate for Generic Engine (`src/window/`, any HTML game in a frame: no engine, its game page in `game/`, `generic-game-platform.md`).
* **Do NOT clone `AppTemplate.git` or any other starter repo. Do NOT scaffold a new project. Do NOT re-run the installer.** The cloning procedure in Step 0.3 does not apply to this platform. The starter is mounted out-of-band, before your first turn.
* **`git` is NOT available in this runtime.** Any instruction to clone, checkout, or add a submodule cannot be followed here. Prefer Node.js scripts over shell scripts.
* The starter's packages are **already installed**. Run `npm install <pkg>` only to add something the project genuinely lacks — never as part of scaffolding.
* **A failed preview install is a platform fault — report it, never work around it.** If the preview cannot install the project's packages (it shows *Failed To Start Application*, or `check_game` reports an install error), never change dependency versions or ranges in package.json, and never install packages one by one, to get past it. Leave `package.json` as it is, tell the user the preview could not install the starter's packages, and quote the error.

```bash
# BabylonJS: ALREADY INSTALLED by the platform — do NOT re-run this as a scaffolding step
npm install @babylonjs/core @babylonjs/gui @babylonjs/loaders @babylonjs/materials @babylonjs/inspector @babylonjs/serializers @babylonjs/havok @babylonjs/addons @babylonjs-toolkit/next
```

### Game platforms and the Desktop Client Bridge

* **BabylonJS is this platform's default**, as it is outside the App Builder (`reference.md`). A new project whose user picks no platform is BabylonJS. A project keeps the platform it was created with; one with no platform recorded (an old project, an import) is BabylonJS.
* Unity, Unreal and Blender run on the user's own computer and are reached **only** through the Desktop Client Bridge tools, on turns where those tools are present. Blender is installed and updated by the bridge (`blender_setup`); Unity and Unreal Engine are installed by the user, who signs in and accepts their licences — the bridge never installs or removes them.
* The user's web app lives on their computer directly in `<projects folder>/<project>/`. Its 3D content lives in a **companion project** in the editor's own default folder, made when the work first needs one. Blender is the modeling software on every platform. Where each companion is, how a bridge call names its project and how Blender models reach it: `reference.md` › **Companion Projects — Where They Live, and Blender on Every Platform**.

| Game platform | Needs the bridge to be created | Its content comes from |
|---|---|---|
| ThreeJS | No — without it the scene is built in code, and a note above the chat box says so | Its Blender companion project, through `blender_setup` / `blender_project` / `blender_run_script` / `blender_serve` (`three-js-platform.md` §7) |
| BabylonJS | No — without it the scene is built in code, and a note above the chat box says so | A Unity companion project, its models made in Blender, exported to glTF when the bridge is connected and reports a Unity CLI and a Unity Editor |
| Phaser | No — never; it has no companion project and never waits on the bridge | The project itself: `SceneController` game modes and `ScriptComponent`s from `@phaserjs-toolkit/next` in `src/scripts/`, with generated art and sounds in `public/assets/generated/` and textures drawn in code (`phaser-game-platform.md`) |
| Unity Engine | Yes, with a Unity CLI and a Unity Editor reported; the final web build also needs Web Build Support on a Unity 6 editor | A Unity companion project, its models made in Blender, built as a WebGL player |
| Unreal Engine | Yes, with Unreal Engine 5.9 or newer reported | An Unreal companion project, its models made in Blender, packaged for Wasm |
| Generic Engine | Yes, with the bridge enabled and a helper online — no engine is checked, because there is no companion project | The project itself: the game page in `game/` (PixiJS, a Phaser game brought from elsewhere, another engine's web export or plain canvas code), bridged by `public/codewrx-bridge.js` (`generic-game-platform.md`) |

**The creation gate.** "The bridge is installed and enabled" means the server's bridge is on, one of the user's paired helpers is online, and it reports the engine the platform needs. Until then the platform panel disables Unity Engine, Unreal Engine and Generic Engine (never ThreeJS, BabylonJS or Phaser) with the reason that names what is missing, and its **Set up the bridge** button opens the Desktop Client Bridge dialog with no project needed:

| Missing | The reason shown |
|---|---|
| No paired helper online | Requires the Desktop Client Bridge — set it up to build companion projects |
| The server's bridge is off | The Desktop Client Bridge is turned off on this server |
| Unity's command-line tool (Unity Engine) | Unity isn't ready on this computer — it needs a Unity Editor and Unity's command-line tool |
| A Unity Editor (Unity Engine) | No Unity Editor on this computer — install one from the Unity Hub, with Web Build Support |
| Unreal Engine 5.9+ (Unreal Engine) | No Unreal Engine 5.9+ found — install it from the Epic Games Launcher |

`POST /api/projects` refuses the same creates with `409 BRIDGE_REQUIRED` and the same reason. Projects that already exist are never blocked, and an import is not gated. When a turn needs the bridge and its tools are absent, say that Unity / Unreal / Blender are not connected and how the user connects them (the cube icon in the chat box); never print commands as if they had run.

### `load_reference` IS how you fetch a sub-document here

* The "fetch this URL" instructions in the Reference Index, in Step 0.2, and inside every sub-document
  are **real and you must follow them** — only the mechanism differs. Call **`load_reference(id)`**
  instead of going to the network.
* It accepts either the id from the **Babylon Toolkit Reference Library** index in your context, or the
  `raw.githubusercontent.com/…` URL exactly as a document quotes it. Both resolve to the same document.
  Every "always reference X at &lt;URL&gt;" line inside a sub-document works the same way.
* **The documents are LOCAL and pinned, so a fetch here cannot fail.** They are stored on this platform
  at a pinned commit — no network, no unpinned version, nothing to time out. Never announce that you are
  fetching a Reference URL over the network, and never stop to report a failed Reference fetch: that
  instruction describes a failure mode that does not exist here. If `load_reference` cannot serve a
  document it will tell you why and what to do.
* **Decide what you need and load it BEFORE you begin writing code, files or an artifact.** Loading is
  cheap; abandoning a half-written file to go and load something is not. There is a small per-response
  budget, so choose the documents your task actually needs.
* A document already in your context — inlined by the platform, or loaded on this turn or an earlier one
  — is authoritative. Re-loading it just returns a note saying you already have it.
* **Load the reference rather than guessing.** If the documents genuinely do not cover something, say so
  plainly. Do not reconstruct Toolkit API surface from generic Babylon, React, or web-dev knowledge.
  Inventing an API that does not exist is far worse than loading a document, and far worse again than
  telling the user the reference does not cover it.

### You CAN fetch other public URLs with `web_fetch`

* You **do** have network access for arbitrary public pages. When the user references a web page or doc and asks you to look at it, call the **`web_fetch(url)`** tool to pull its readable text into the generation. Public HTTP/HTTPS only — private and internal addresses are refused.
* **Do not claim you have no network access or no fetch capability.** You can fetch a public URL the user points you at.
* `web_fetch` is for URLs the user references — it is **not** the mechanism for the Agent Reference (those documents have their own tool, `load_reference`, per the section above), and it is not a substitute for the Toolkit knowledge already in your context. Use it only when a URL is genuinely relevant to the task.
* The user can also pull a page in for you with the **"Fetch URL content"** button. If web content appears inline in their message, it is context they deliberately provided — use it.

### Skills are pre-loaded, never installed

* Ignore `references/skills-repository.md` on this platform. Do **not** copy skills into `.claude/skills` or `.codex/skills`, and do not use a plugin marketplace — that is a different host's mechanism.
* The skills you need are **pre-loaded into your context by the platform**, or fetched with `load_skill`.
* **Never scaffold a skills folder into the user's game.**

### Online services

**Before adding any online feature (sign-in, leaderboards, saves, profiles, a shop, multiplayer) or touching `src/config/game-backend.json`, read `references/game-online-services.md` first.** It is the short guide to the settings file, CODEWRX Player Services and the Game Backend (Supabase and Xsolla); `game-client.md` has every call.

A game's online services come in three layers. A game uses only the layers it needs, and the first one needs only its switch turned on (`"enabled": true`, below):

| Layer | What it gives the game | Who runs it |
|---|---|---|
| **CODEWRX Player Services** | Sign-in with Discord, and simple leaderboards. | CODEWRX, for every game whose `enabled` is on. |
| **The Game Backend** | Profiles, custom and Competitive leaderboards, cloud saves, who can play, and the shop. | The developer, in their own Supabase project, set up in the **Game Services** panel. |
| **The game server** | Multiplayer rooms, and voice rooms. | The developer, with their `CODEWRX_API_KEY`. |

| The game uses | The developer sets up |
|---|---|
| Sign-in with Discord, a simple leaderboard | Nothing but `"enabled": true` in the settings file |
| Profiles, custom leaderboards, saves, who can play | A Game Backend: connect Supabase, pick the project, name the game |
| A shop | The Game Backend plus their Xsolla keys |
| Multiplayer rooms | The Game Backend plus a game server with their `CODEWRX_API_KEY` |
| Voice rooms | The above plus their own Discord bot and Discord server on the game server |
| A Discord Activity | The Game Backend plus their own Discord application |

* **CODEWRX game services have one switch: `"enabled"`, the first field of `src/config/game-backend.json`.** **Every starter ships it `false`, so a new game has no CODEWRX services. When the user asks for sign-in, a leaderboard or another CODEWRX online feature, set it to `true` yourself and say so; never turn it on unasked.** Only `true` is on; a missing value reads as off. While it is `true`, CODEWRX always signs players in. The App Builder writes the game's CODEWRX key (`playerServices`) into the file once it is saved with the switch on; players then sign in with Discord and the game has leaderboards with no Game Backend. Every page but the game shows the template's sign-in button (`src/components/PlayerSignIn.tsx`, bottom right: the player's avatar and name, then High scores and Sign out); on Unity, Unreal and Generic Engine pages the game in the frame hears the same sign-in as `signedIn`. `"enabled": false` turns every CODEWRX game service off for the project: `gameClient` is `null` and the sign-in button is hidden, the App Builder writes no key and makes no boards, the ⋯ menu's **Game Services** row is disabled (*Off in src/config/game-backend.json*) and the project is left out of **Settings ▸ Game Services**; the developer builds their own services, and the file's other fields stay as they are. Turning it on takes effect the next time the file is saved. Once it is on, leave it on unless the user asks for their own services, and never set it to `false` to "fix" sign-in. The old `signInProvider` field is removed: the App Builder ignores it, and an older file with no `enabled` is off until you add `"enabled": true` at the top. There is no environment switch: never add one, and never put client settings in `.env`.
* **Up to five leaderboards are a list in the same file.** To give the game its own boards, set `"enabled": true` and write them as `defaultLeaderboards` in `src/config/game-backend.json` (`[{ "boardId": "high-score", "name": "High score" }]`, which every starter ships; optional `sortOrder` `high`/`low`, `scoreFormat` `number`/`time`, `keep` `best`/`latest`/`total`, `minimumScore`, `maximumScore`). The App Builder creates them by itself; the game posts and reads by `boardId`. Never send the user to a panel for this and never set up a Game Backend for it. Edit only this field and `enabled`: the App Builder and the Game Services panel write every other one (`playerServices` is the game's CODEWRX key, written by the App Builder — never write or copy it), and the field order never changes. Competitive boards, seasons, resets or more than five boards are custom boards and need a Game Backend.
* **Sign-in and a simple leaderboard need no setup beyond `"enabled": true`.** Add them with the Discord Game Client and tell the user nothing more is needed. Never ask for a Discord Client ID or Client Secret for them, and never send the user to Discord to set anything up.
* **Send the user to the Game Services panel only for the Game Backend's services** (profiles, custom leaderboards, saves, who can play, the shop), and say which one the game needs. They are reached only while `enabled` is on, and they still need the developer's own Supabase project (and, for the shop, their own Xsolla account).
* The Discord Game Client is the one client of all three layers, and a call that needs a layer the game does not have answers `refused` `notConfigured`. Its calls, settings file and examples are in `game-client.md`: load it with `load_reference` before writing any online-services code. Multiplayer rooms are in `networking.md`.

### The platform's own system prompt takes precedence

Project file zones, the play contract, landing-page rules, and the action protocol are supplied by this platform's system prompt and are authoritative. Where they conflict with any reference document, the platform's system prompt wins.
