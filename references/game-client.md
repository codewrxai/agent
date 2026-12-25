# Discord Game Client

> Generated from Runtime/CLI/docs by `npm run docs:sync`; edit the source, not this file.

<a id="game-client-index"></a>

## Discord Game Client docs

The Discord Game Client (`@codewrx/discord-game-client`) connects a browser game to its online services: Discord sign-in
and simple leaderboards on CODEWRX Player Services, which every game has from the first day, and its own Game Backend
for who may play, player profiles, cloud saves, friends and invites, custom leaderboards, a shop, and the hand-over to
multiplayer and voice on the game's server. It works with any engine — BabylonJS, ThreeJS, Unity WebGL, Unreal WASM — because it never
touches the engine.

- [Start here](#game-client-start-here) — install the client, create it from the game's settings and sign a player in.
- [Sign-in](#game-client-sign-in) — Discord sign-in in a browser or a Discord Activity, sign-out, and who is playing.
- [Access](#game-client-access) — who may play the game, and signing in first when the game needs it.
- [Recipe: a Discord Invite Only game](#game-client-recipe-invite-only-game) — let in only the Discord accounts on the game's list.
- [Profile](#game-client-profile) — the player's profile, the game's own data for the player, and deleting an account.
- [Multiplayer](#game-client-multiplayer) — the hand-over to the game's networking, joining checks, who is online, and invites.
- [Voice](#game-client-voice) — a game room's Discord voice channel: read it, start it as the host, open it in Discord.
- [Saves](#game-client-saves) — the player's saved games in named slots, the same on every device, with conflicts caught.
- [Recipe: cloud saves](#game-client-recipe-cloud-saves) — a load screen, a save after every race, and settling a conflict.
- [Friends and invites](#game-client-friends-and-invites) — invite links into a game room, and Discord friends inside an Activity.
- [Recipe: a lobby with invites](#game-client-recipe-lobby-with-invites) — host a private room and bring friends in with a link.
- [Leaderboards](#game-client-leaderboards) — the game's boards, the best scores, the player's own, and posting Casual scores (kept while offline).
- [Recipe: a leaderboard screen](#game-client-recipe-leaderboard-screen) — post a lap time, show the top and the times around the player's.
- [Recipe: a leaderboard page without a game](#game-client-recipe-web-page-without-a-game) — the game's boards on its website, with only the leaderboards part.
- [Shop](#game-client-shop) — the game's products, buying on Xsolla's Pay Station over the game, and what the player owns.
- [Recipe: a shop screen](#game-client-recipe-shop-screen) — list products, buy, and unlock a purchase the moment it is granted.
- [Testing purchases](#game-client-testing-purchases) — test mode, Xsolla's test cards, refunds, and when a test purchase does not arrive.
- [Go-live checklist](#game-client-go-live-checklist) — what to check before turning on real payments.
- [Common problems](#game-client-common-problems) — sign-in windows in the preview, `signInDeclined`, an address that is not on the sign-in list, Activity URL Mappings, legacy keys, `backendOffline`, `updateRequired`, blocked popups and Invite Only refusals.
- [Moving from the older clients](#game-client-moving-from-older-clients) — every call of the toolkits' old `LeaderboardClient` and `PaymentsClient`, moved to the Discord Game Client.

### Platforms

- [BabylonJS games](#game-client-platform-babylonjs) — the BabylonJS template's Discord Game Client, its sample online menu, and joining a room with the Babylon Toolkit.
- [ThreeJS games](#game-client-platform-threejs) — the ThreeJS template's Discord Game Client, its sample online menu, and the networked sample joining with the client's hand-over.
- [Web pages](#game-client-platform-web) — the script-tag build on a plain HTML page: sign in, a leaderboard, saves, scores and a test purchase.
- [Unity games](#game-client-platform-unity) — a Unity WebGL game calls the page's Discord Game Client with `CodewrxGameClient.Call`, with a sample menu that signs in, saves, posts a score, buys and joins a room.
- [Unreal games](#game-client-platform-unreal) — an Unreal Wasm game calls the page's Discord Game Client through the `UCodewrxGameClient` subsystem's Call node, with the sample level's Blueprint calls.

### Every call

- [Reference](#game-client-reference) — every call the client exports, generated from the code.

<a id="game-client-start-here"></a>

## Start here

This page takes a browser game from nothing to a signed-in player: install the Discord Game Client, create it from the game's
settings, sign the player in with Discord and read who is playing.

### Three layers

A game's online services come in three layers. A game uses only the layers it needs, and the first one needs
only its switch, [`"enabled": true`](#the-games-settings):

| Layer | What it gives the game | Who runs it |
|---|---|---|
| **CODEWRX Player Services** | Sign-in with Discord, and simple leaderboards. | CODEWRX, for every game that turns it on. |
| **The Game Backend** | Profiles, custom and Competitive leaderboards, cloud saves, who can play, and the shop. | You, in your own Supabase project, set up in the App Builder's **Game Services** panel. |
| **The game server** | Multiplayer rooms, and voice rooms. | You, with your `CODEWRX_API_KEY`. |

What you set up depends on what the game uses:

| The game uses | The developer sets up |
|---|---|
| Sign-in with Discord, a simple leaderboard | Nothing but `"enabled": true` in the settings file |
| Profiles, custom leaderboards, saves, who can play | A Game Backend: connect Supabase, pick the project, name the game |
| A shop | The Game Backend plus their Xsolla keys |
| Multiplayer rooms | The Game Backend plus a game server with their `CODEWRX_API_KEY` |
| Voice rooms | The above plus their own Discord bot and Discord server on the game server |
| A Discord Activity | The Game Backend plus their own Discord application |

The Discord Game Client is the one client of all three layers, and its calls are the same whichever layers a game has.
A call that needs a layer the game does not have answers `refused` `notConfigured`.

### Install

```sh
npm install @codewrx/discord-game-client
```

Without a bundler, load the script-tag build instead. It puts the client and every part on
`window.CodewrxGameClient` (`CodewrxGameClient.createGameClient`, `CodewrxGameClient.signIn` …):

```html
<script src="https://unpkg.com/@codewrx/discord-game-client/dist/codewrx-discord-game-client.iife.js"></script>
```

Each part has its own import, so a page bundles only the parts it uses:

| Part | Import |
|---|---|
| The client | `import { createGameClient } from '@codewrx/discord-game-client'` |
| [Sign-in](#game-client-sign-in) | `import { signIn } from '@codewrx/discord-game-client/sign-in'` |
| [Access](#game-client-access) | `import { access } from '@codewrx/discord-game-client/access'` |
| [Profile](#game-client-profile) | `import { profile } from '@codewrx/discord-game-client/profile'` |
| [Saves](#game-client-saves) | `import { saves } from '@codewrx/discord-game-client/saves'` |
| [Friends and invites](#game-client-friends-and-invites) | `import { friendsAndInvites } from '@codewrx/discord-game-client/friends-and-invites'` |
| [Leaderboards](#game-client-leaderboards) | `import { leaderboards } from '@codewrx/discord-game-client/leaderboards'` |
| [Shop](#game-client-shop) | `import { shop } from '@codewrx/discord-game-client/shop'` |

### The game's settings

The App Builder writes the game's public settings to `src/config/game-backend.json` and keeps the file in the
project. It holds nothing secret. Once `enabled` is `true` it names CODEWRX Player Services, and once you set
up a Game Backend it names that too:

```json
{
  "enabled": true,
  "version": 1,
  "gameId": "my-kart-racer",
  "supabaseRef": "abcdefghijklmnop",
  "supabaseUrl": "https://abcdefghijklmnop.supabase.co",
  "publishableKey": "sb_publishable_0123456789abcdef",
  "gameServerUrl": null,
  "services": ["signIn", "access", "profiles"],
  "kitVersion": 9,
  "playerServices": { "gameKey": "cwx-0a1b2c3d4e5f6g7h8i9j", "url": "https://codewrx.ai" },
  "defaultLeaderboards": [
    { "boardId": "arcade-high", "name": "Arcade" },
    { "boardId": "fastest-clear", "name": "Fastest clear", "sortOrder": "low", "scoreFormat": "time" }
  ]
}
```

`enabled` is the first field and the one switch for every CODEWRX game service. Only `true` turns them on. Without it the App
Builder stamps no game key, syncs no boards and leaves the project out of Game Services, and a codewrx template
makes no client, so you build your own services. A missing field reads as off. **A new project starts with it off**: every
codewrx template ships `"enabled": false`. Set it to `true` and save the file to start sign-in and the leaderboards. While it is on, CODEWRX always signs
players in.

Before a Game Backend is set up, `gameId`, `supabaseRef`, `supabaseUrl` and `publishableKey` are `null`. A game
with no Game Backend at all still has, while `enabled` is on, CODEWRX sign-in (`playerServices`) and up to five leaderboards
(`defaultLeaderboards`): nothing to set up but the list.

The client reads `gameId`, `supabaseUrl`, `publishableKey`, `gameServerUrl` and `playerServices`; the other fields are
for the App Builder and the templates. You can also write the settings by hand:

| Setting | What it is |
|---|---|
| `enabled` | The one switch for CODEWRX game services: only `true` turns them on; missing reads as off; the templates ship `false`. The App Builder and the templates read it; the client does not. |
| `gameId` | The game ID: lowercase letters and digits joined by single dashes, at most 64 characters (`my-kart-racer`). |
| `supabaseUrl` | The Game Backend's Supabase address. Missing → the parts that need a Game Backend answer `refused` `notConfigured`. |
| `publishableKey` | The Supabase project's publishable key. It is public. Missing → the same as a missing `supabaseUrl`. |
| `gameServerUrl` | The game server's address, when the game plays online with others; otherwise `null`. |
| `playerServices` | `{ gameKey, url }`: the game's key on CODEWRX (`cwx-` and 20 lowercase letters and digits) and the address that serves CODEWRX Player Services. Missing or `null` → sign-in and leaderboards need a Game Backend, and the client never contacts CODEWRX. |
| `defaultLeaderboards` | Up to five simple leaderboards the App Builder makes for the game on CODEWRX Player Services, with no Game Backend (see [Leaderboards](#game-client-leaderboards)). Missing → the game keeps the boards it has. A game made from a starter lists one, `high-score` (*High score*); a game with no list has the automatic `high-scores`. The App Builder reads this field; the client does not. |
| `redirectUrl` | Where a Discord sign-in returns. Default: the current page's address. |
| `requestTimeoutMs` | How long one call may take, in milliseconds. Default `8000`. |
| `fetchFunction` | The `fetch` the client uses, for tests and hosts without a global `fetch`. Default `globalThis.fetch`. |

### Create the client once

```ts
import { createGameClient, type GameClientSettings } from '@codewrx/discord-game-client';
import gameBackend from './config/game-backend.json';

const client = createGameClient(gameBackend as GameClientSettings);
```

Importing the JSON file needs `resolveJsonModule`, which Vite projects have. The cast covers the file before the
backend is set up, when `gameId` is still `null`.

`createGameClient` never throws. Calling it again with the same `supabaseUrl`, `gameId` and Player Services game key
returns the same client, so every part shares one sign-in. Without a Game Backend, sign-in and simple leaderboards
work through CODEWRX Player Services and every other part answers `refused` with `notConfigured`. With neither, every
call answers `notConfigured`, so the game still runs, offline.

The client itself gives:

| Call | What it does |
|---|---|
| `client.player` | The signed-in player (`{ playerId, displayName, avatarUrl }`), or `null`. `playerId` is `discord:<Discord id>`. |
| `client.settings` | The settings the client was created with. |
| `client.services()` | Which services the game can use: `signIn`, `access`, `profiles`, `saves`, `leaderboards`, `shop` and `multiplayer`, each `'ready'`, `'notConfigured'` or `'offline'`. Without a Game Backend, `signIn` and `leaderboards` are `'ready'` through CODEWRX Player Services and the rest are `'notConfigured'`. |
| `client.on(eventName, listener)` | Listens to `signedIn` (`{ player }`) or `signedOut`, here or in another tab of the game. Returns a function that stops listening. |
| `client.accessToken()` | The player's access token for the game server, or `null`. |
| `client.dispose()` | Stops the client; the next `createGameClient` makes a new one. |

### Every call answers one of three ways

Every call of a part resolves to one of three answers. It never throws and never rejects:

```ts
{ status: 'ok', value }                  // it worked
{ status: 'refused', reason, message }   // the backend answered no, and why
{ status: 'notSent', cause, message }    // no answer: 'offline', 'timeout' or 'serverError'
```

`message` is always one plain sentence you can show to the player. Check `status` first, then `reason` when the game
does something special for one reason. These reasons can come from any call:

| Reason | When | Message |
|---|---|---|
| `notConfigured` | The game has no layer that gives this service: no Game Backend settings, a backend without this service, or no CODEWRX Player Services. | *This online feature is not set up for this game.* |
| `backendOffline` | The game's online services are offline: the developer's plan ended, or they paused them. | *Online features are unavailable right now.* |
| `signInRequired` | The call needs a signed-in player. | *Sign in to use this.* |
| `rateLimited` | Too many calls in a short time. | *Too many requests. Wait a moment and try again.* |
| `updateRequired` | The backend's kit is older than the client needs. | *The game's online services need an update. Try again later.* |
| `serverRefused` | The backend refused for a reason the client does not know. | *The server refused the request.* |

| Not sent | When | Message |
|---|---|---|
| `offline` | No network, or the backend could not be reached. | *The game's online services cannot be reached. Check the connection and try again.* |
| `timeout` | No answer within `requestTimeoutMs`. | *The game's online services took too long to answer. Try again.* |
| `serverError` | The backend failed or answered something broken. | *The game's online services had a problem. Try again later.* |

The messages are exported as `REASON_MESSAGES` and `NOT_SENT_MESSAGES` from `@codewrx/discord-game-client`.

### From nothing to a signed-in player

The start screen labels its Play button with who may play. On Play, `requirePlay()` signs the player in with Discord
when the game needs it, then the game greets the player. Who may play is a Game Backend service: without a Game
Backend the game starts at once, as a guest, and a sign-in button (`signIn(client).withDiscord()`, see
[Sign-in](#game-client-sign-in)) still signs the player in through CODEWRX.

```ts
// start-here.ts — from nothing to a signed-in player: create the client from the game's settings, label the Play
// button with who may play, then on Play make sure the player may play (signing in with Discord when the game needs
// it) and greet them.

import { createGameClient, type GameClient, type GameClientResult, type GameClientSettings, type PlayerIdentity } from "@codewrx/discord-game-client";
import { access, type PlayCheck } from "@codewrx/discord-game-client/access";
import { signIn } from "@codewrx/discord-game-client/sign-in";

/**
 * The game's public settings. In a project, import them instead:
 * `import gameBackend from "./config/game-backend.json";` — the App Builder writes that file.
 */
const gameBackend: GameClientSettings = {
    gameId: "my-kart-racer",
    supabaseUrl: "https://abcdefghijklmnop.supabase.co",
    publishableKey: "sb_publishable_0123456789abcdef",
    gameServerUrl: null,
};

/** The game's one client. Create it once; every part shares its sign-in. */
const client: GameClient = createGameClient(gameBackend);

/** The Play button of the start screen. */
const playButton: HTMLButtonElement = document.querySelector<HTMLButtonElement>("#play") ?? document.createElement("button");

/** The line under the Play button that tells the player what is happening. */
const statusLine: HTMLElement = document.querySelector<HTMLElement>("#status") ?? document.createElement("p");

/**
 * Labels the Play button with what pressing it will do.
 * @returns Nothing; the label changes when the check answers.
 */
async function labelPlayButton(): Promise<void> {
    const playCheck: GameClientResult<PlayCheck> = await access(client).canPlay();
    const needsSignIn: boolean = playCheck.status === "ok" && playCheck.value.reason === "signInRequired";
    playButton.textContent = needsSignIn ? "Sign in with Discord to play" : "Play";
}

/**
 * Gets the player into the game when they press Play.
 * @returns Nothing; the game starts, or the status line says why not.
 */
async function startGame(): Promise<void> {
    const playAnswer: GameClientResult<void> = await access(client).requirePlay();
    // Without a Game Backend the game still runs: it plays offline, as a guest.
    const isOffline: boolean = playAnswer.status === "refused" && playAnswer.reason === "notConfigured";
    if (playAnswer.status !== "ok" && !isOffline) {
        statusLine.textContent = playAnswer.message;
        return;
    }
    const player: PlayerIdentity | null = client.player;
    statusLine.textContent = player === null ? "Playing as a guest." : `Welcome, ${player.displayName}!`;
    // Start the game's scene here.
}

client.on("signedIn", ({ player }) => {
    statusLine.textContent = `Signed in as ${player.displayName}.`;
});
client.on("signedOut", () => {
    statusLine.textContent = "Signed out.";
    void labelPlayButton();
});

playButton.addEventListener("click", () => void startGame());
void labelPlayButton();
```

### Next

- [Sign-in](#game-client-sign-in) — sign-in and sign-out buttons, popups, and Discord Activities.
- [Access](#game-client-access) — the game's play modes and the invite list.
- [Profile](#game-client-profile) — keep a little data for each player.
- [Reference](#game-client-reference) — every call.

<a id="game-client-sign-in"></a>

## Sign-in

The sign-in part signs the player in with their Discord account, signs them out, and tells who is playing. A player's
ID is `discord:<Discord id>`, the same in every game and on the game server.

```ts
import { signIn } from '@codewrx/discord-game-client/sign-in';
```

The sign-in is kept in the browser: a player who reloads the page, or opens the game in another tab, is still signed
in, and every tab of the game hears a sign-in or a sign-out (the `signedIn` and `signedOut` events of
`client.on`).

Sign-in works as soon as `enabled` is on (below), through **CODEWRX Player Services**: CODEWRX signs players in to every game with its
own connection to Discord, so there is nothing else to set up, with or without a Game Backend. It is the only browser
sign-in: since 3.2.0 every game signs players in through CODEWRX.

CODEWRX game services have one switch: `enabled`, the first field of `src/config/game-backend.json`. Only
`"enabled": true` turns them on — without it the App Builder stamps no game key and syncs no boards, and a codewrx
template makes no client and shows no sign-in button, so you build your own services. A missing field reads as off.
The templates ship `"enabled": false`, so a new project shows no sign-in button until you set it to `true` and save.

### What you set up

| The game uses | The developer sets up |
|---|---|
| Sign-in with Discord, a simple leaderboard | Nothing but `"enabled": true` in the settings file |
| Profiles, custom leaderboards, saves, who can play | A Game Backend: connect Supabase, pick the project, name the game |
| A shop | The Game Backend plus their Xsolla keys |
| Multiplayer rooms | The Game Backend plus a game server with their `CODEWRX_API_KEY` |
| Voice rooms | The above plus their own Discord bot and Discord server on the game server |
| A Discord Activity | The Game Backend plus their own Discord application |

Sign-in is the first of the three layers a game can use — CODEWRX Player Services, then the Game Backend, then the
game server ([Start here](#game-client-start-here)).

### CODEWRX sign-in

`signIn(client).withDiscord()` sends the player to CODEWRX's sign-in page, which sends them on to Discord. CODEWRX asks
Discord only who the player is — their Discord ID, username, display name and avatar. It never asks for an email
address.

**The question, once per game.** The first time a player signs in to a game, CODEWRX asks them whether to share their
Discord name with it, naming the game and its developer. *Continue* returns to the game signed in; *Not now* returns
without signing anyone in, and a popup sign-in answers `refused` `signInDeclined`. The answer is kept for that game
only: another game asks again, even one by the same developer. A player who removes their account
(`profile(client).deleteMyAccount()`, see [Profile](#game-client-profile)) is asked again the next time.

**Where a sign-in may return.** CODEWRX returns a player only to an address on the game's list:

- the App Builder's preview, for the game's own developer;
- `http://localhost:5173` and `http://localhost:4173`, for a local server;
- the game's published address on `codewrx.games`;
- every address you add in the App Builder's **Game Services ▸ Sign-in** section — your own domain, for one. At most 50.

An address is matched by its origin (`https://play.example.com`), so every page of a site you added is allowed. From
an address that is not on the list the player sees a CODEWRX page that says so, and is not sent back.

**With a Game Backend.** Players still sign in through CODEWRX, and end up signed in to the Game Backend, exactly as
before: the same `playerId` (`discord:<Discord id>`), so their saves,
scores, purchases and place on an invite list are untouched. It needs the Game Backend's kit at version 9; an older
one answers `refused` `updateRequired` before anything opens (update it from the panel's **Overview**).

### `signIn(client).withDiscord(options?)`

Signs the player in with Discord in a browser.

| Option | What it does |
|---|---|
| `mode: 'redirect'` | The page moves to Discord and back. When the game loads again, `createGameClient` finishes the sign-in and `signedIn` fires. The default on a normal page. |
| `mode: 'popup'` | Discord opens in a popup and the page stays. The default inside a frame, such as the App Builder's preview or an embed, where a redirect cannot work. |

The page returns to the `redirectUrl` setting, or by default to the address it left from.

| Answer | When |
|---|---|
| `ok` with the player | The player signed in. A player who is already signed in is answered at once. |
| `refused` `popupBlocked` | The browser blocked the popup. Ask the player to allow pop-ups and press the button again. |
| `refused` `signInDeclined` | CODEWRX sign-in, in a popup: the player chose *Not now* on the question. |
| `refused` `signInCancelled` | The player closed the popup or left Discord's page, Discord refused (the message carries its words), or a redirect did not leave the page. |
| `refused` `backendOffline` | CODEWRX cannot sign anyone in to this game right now — for one, because the developer's plan has ended. |
| `refused` `updateRequired` | CODEWRX sign-in with a Game Backend whose kit is older than version 9. |
| `refused` `invalidRequest` | There is no browser window. |
| `refused` `notConfigured` | The settings have no CODEWRX Player Services link (`playerServices`). Game Backend settings alone do not sign players in. |
| `notSent` | CODEWRX could not be reached. Nothing opened and the page did not move. |

With a redirect the page normally leaves before the call answers; the `signedIn` event, or `signIn(client).current()`
after the game loads again, tells the result. A player who chose *Not now* after a redirect simply comes back signed
out.

A player who is already signed in to the Game Backend stays signed in while CODEWRX cannot be reached.

### Upgrading from 3.1: `signInProvider` is ignored

Before 3.2.0 a game with a Game Backend could sign players in in a browser with a Discord application of its own
(`"signInProvider": "developer"`). That sign-in is gone: the `signInProvider` setting and the `SignInProvider` type are
deprecated and ignored, so code that still passes them compiles and signs in through CODEWRX. Players keep their
accounts, saves and scores, because the player ID (`discord:<Discord id>`) is the same. The Game Backend's kit must be
at version 9 for CODEWRX sign-in (`refused` `updateRequired` otherwise; update it from the panel's **Overview**).

You need your own Discord application for one thing only: a
[Discord Activity](#signinclientwithdiscordactivitycode).

### `signIn(client).withDiscordActivity(code)`

Signs the player in inside a Discord Activity. Pass the `code` that the Discord Embedded App SDK's `authorize`
returned; the Game Backend exchanges it with Discord and the client turns the answer into a session. The game brings
its own Embedded App SDK — the Discord Game Client does not include it. An Activity always runs under your own Discord
application and needs a Game Backend; CODEWRX sign-in is never used inside one.

To set one up, create your own Discord application in the Discord Developer Portal, then paste its Client ID and Client
Secret, and map the Activity's URL, under **Advanced: Discord Activity** in the App Builder's **Game Services** panel.

| Answer | When |
|---|---|
| `ok` with the player and `discordAccessToken` | The player signed in. |
| `refused` `invalidRequest` | The code is missing. |
| `refused` `signInCancelled` | The backend's one-time sign-in token was refused. |
| `refused` with the backend's reason | The backend refused the code, e.g. `backendOffline` or `rateLimited`; an unknown reason, or an account without a Discord player ID, is `serverRefused`. |
| `refused` `notConfigured` | The client has no Game Backend settings. |
| `notSent` | The backend could not be reached in time (`offline`, `timeout`, `serverError`). |

**Discord's own token for the SDK.** Some Embedded App SDK commands — `setActivity` (the player's "Playing" status),
for one — work only after the game calls `discordSdk.commands.authenticate({ access_token })` with Discord's access
token. The answer's `discordAccessToken` is that token, from the same code exchange as the sign-in:

```ts
const answer = await signIn(client).withDiscordActivity(code);
if (answer.status === 'ok' && answer.value.discordAccessToken !== null) {
  await discordSdk.commands.authenticate({ access_token: answer.value.discordAccessToken });
}
```

It is `null` when the Game Backend's Activity sign-in sends no token: the sign-in
still works, and only the SDK commands that need `authenticate` are unavailable. The client keeps the token in this
answer only — it is never stored and never on `client.player` — so ask Discord again (`authorize`, then
`withDiscordActivity`) on each new page. Never store, log or send it anywhere but the SDK. To use `setActivity`, add
`rpc.activities.write` to the scopes the Activity's `authorize` asks for.

### `signIn(client).signOut()`

Signs the player out of this game on this device. Every tab of the game hears it, and `signedOut` fires.

| Answer | When |
|---|---|
| `ok` | The player is signed out, of the Game Backend and of CODEWRX. |
| `refused` `notConfigured` | The client has neither CODEWRX Player Services nor Game Backend settings. |
| `notSent` `timeout` | The sign-out did not finish within `requestTimeoutMs`. |

### `signIn(client).current()`

Answers who is playing, waiting first for a sign-in that is still finishing (the return from Discord, or a session
read from the browser's storage). `client.player` gives the same player at once, without waiting.

| Answer | When |
|---|---|
| `ok` with the player, or `null` | `null` means nobody is signed in. |
| `refused` `notConfigured` | The client has neither CODEWRX Player Services nor Game Backend settings. |
| `notSent` `timeout` | The sign-in did not finish within `requestTimeoutMs`. |

### Reasons

| Reason | Message |
|---|---|
| `popupBlocked` | *The browser blocked the window. Allow pop-ups for this page and try again.* |
| `signInDeclined` | *You chose not to share your Discord name with this game.* |
| `signInCancelled` | *Sign-in was cancelled.* (or Discord's or Supabase's own words) |
| `backendOffline` | *Online features are unavailable right now.* |
| `updateRequired` | *The game's online services need an update. Try again later.* |
| `invalidRequest` | *The game sent a request the server could not use.* (or a sentence naming what is missing) |
| `serverRefused` | *The server refused the request.* |
| `notConfigured` | *This online feature is not set up for this game.* |

### Example

A sign-in button and a sign-out button, the answers the player can get, the events, and a Discord Activity sign-in:

```ts
// sign-in.ts — a sign-in button and a sign-out button: Discord sign-in (a redirect on a normal page, a popup inside a
// frame), the answers the player can get, the signed-in and signed-out events, and Discord Activity sign-in.

import { createGameClient, type GameClient, type GameClientResult, type PlayerIdentity } from "@codewrx/discord-game-client";
import { signIn } from "@codewrx/discord-game-client/sign-in";

/** The game's one client, made from its public settings (`src/config/game-backend.json`). */
const client: GameClient = createGameClient({
    gameId: "my-kart-racer",
    supabaseUrl: "https://abcdefghijklmnop.supabase.co",
    publishableKey: "sb_publishable_0123456789abcdef",
});

/** The button that signs the player in. */
const signInButton: HTMLButtonElement = document.querySelector<HTMLButtonElement>("#sign-in") ?? document.createElement("button");

/** The button that signs the player out. */
const signOutButton: HTMLButtonElement = document.querySelector<HTMLButtonElement>("#sign-out") ?? document.createElement("button");

/** Where the player's name, or a problem, is shown. */
const playerLine: HTMLElement = document.querySelector<HTMLElement>("#player") ?? document.createElement("p");

/**
 * Shows who is playing and which button makes sense.
 * @param player The signed-in player, or `null` for a guest.
 */
function showPlayer(player: PlayerIdentity | null): void {
    playerLine.textContent = player === null ? "Not signed in." : `Signed in as ${player.displayName}.`;
    signInButton.hidden = player !== null;
    signOutButton.hidden = player === null;
}

/**
 * Signs the player in with Discord. On a normal page the page moves to Discord and back, and the client finishes
 * the sign-in when the game loads again; inside a frame (the App Builder's preview) Discord opens in a popup.
 * @returns Nothing; the `signedIn` event updates the page.
 */
async function signInWithDiscord(): Promise<void> {
    const answer: GameClientResult<PlayerIdentity> = await signIn(client).withDiscord();
    if (answer.status === "ok") return;
    if (answer.status === "refused" && answer.reason === "popupBlocked") {
        playerLine.textContent = "Allow pop-ups for this page, then press Sign in again.";
        return;
    }
    playerLine.textContent = answer.message;
}

/**
 * Signs the player out on this device; every open tab of the game hears it.
 * @returns Nothing; the `signedOut` event updates the page.
 */
async function signOutOfGame(): Promise<void> {
    const answer: GameClientResult<void> = await signIn(client).signOut();
    if (answer.status !== "ok") playerLine.textContent = answer.message;
}

/**
 * Signs the player in inside a Discord Activity, with the `code` the Embedded App SDK's `authorize` returned.
 * @param activityCode The `code` from `discordSdk.commands.authorize(...)`.
 * @returns The player, or `null` when the sign-in did not work (the reason is shown).
 */
export async function signInInsideActivity(activityCode: string): Promise<PlayerIdentity | null> {
    const answer: GameClientResult<PlayerIdentity> = await signIn(client).withDiscordActivity(activityCode);
    if (answer.status === "ok") return answer.value;
    playerLine.textContent = answer.message;
    return null;
}

/**
 * Shows the player once the page has loaded, after a sign-in that is still finishing (a return from Discord).
 * @returns Nothing.
 */
async function showCurrentPlayer(): Promise<void> {
    const answer: GameClientResult<PlayerIdentity | null> = await signIn(client).current();
    showPlayer(answer.status === "ok" ? answer.value : null);
}

client.on("signedIn", ({ player }) => showPlayer(player));
client.on("signedOut", () => showPlayer(null));
signInButton.addEventListener("click", () => void signInWithDiscord());
signOutButton.addEventListener("click", () => void signOutOfGame());
void showCurrentPlayer();
```

<a id="game-client-access"></a>

## Access

The access part answers one question: may this player play this game? The developer picks the game's play mode in
the App Builder's Game Services panel (*Who can play*), and the backend checks it on every call.

```ts
import { access } from '@codewrx/discord-game-client/access';
```

| Play mode | Who may play |
|---|---|
| `anyone` | Everybody, signed in or not. |
| `discord_player` | Players signed in with Discord. A guest is refused `signInRequired`. |
| `discord_invite_only` | Players signed in with Discord whose Discord username is on the game's invite list. When the list cannot be checked, nobody gets in (`cannotCheckPlayList`). |

A backend set up before the play modes existed answers as `anyone`.

In the panel the modes are called **Anyone** (the default), **Discord Player** and **Discord Invite Only**. The two
sign-in modes can be picked only once the game's Discord sign-in is Ready, and they take effect at once. Each game
has its own Discord Invite Only list, with a note per entry; a person's first sign-in locks their entry to their
Discord account, and the developer can free it again. Picking another mode keeps the list. See
[Recipe: a Discord Invite Only game](#game-client-recipe-invite-only-game).

### `access(client).canPlay()`

Asks whether the current player, or a guest, may play. It never signs anybody in, so it suits a start screen that
labels its Play button. A refusal to play is still an `ok` answer, with `allowed: false`:

| Field | What it is |
|---|---|
| `allowed` | `true` when the player may play. |
| `mode` | The game's play mode: `anyone`, `discord_player` or `discord_invite_only`. |
| `reason` | Why not, or `null` when allowed: `signInRequired`, `notAllowedToPlay`, `notOnInviteList` or `cannotCheckPlayList`. |
| `triedUsername` | The Discord username the invite list did not have, or `null`. |

| Answer | When |
|---|---|
| `ok` with the check | The backend answered. |
| `refused` `notConfigured` | The client has no Game Backend settings. |
| `refused` `backendOffline` | The developer paused the game's online services. |
| `notSent` | The backend could not be reached in time (`offline`, `timeout`, `serverError`). |

### `access(client).requirePlay()`

Makes sure the player may play before the game starts. When the play mode needs a signed-in player and nobody is
signed in, it first signs the player in with Discord (as `signIn(client).withDiscord()` does: a redirect, or a popup
inside a frame), then checks again.

| Answer | When |
|---|---|
| `ok` | The player may play. |
| `refused` `notOnInviteList` | The game is invite only and the player is not on the list. The message names the Discord username that was tried. |
| `refused` `notAllowedToPlay` | The game is not open to this player. |
| `refused` `cannotCheckPlayList` | The game is invite only and the list cannot be checked right now. |
| `refused` `popupBlocked`, `signInCancelled` | The sign-in it started did not finish (see [Sign-in](#game-client-sign-in)). |
| `refused` `notConfigured` | The client has no Game Backend settings. The game can still run offline. |
| `refused` `backendOffline` | The developer paused the game's online services. |
| `notSent` | The backend could not be reached in time (`offline`, `timeout`, `serverError`). |

### Reasons

| Reason | Message |
|---|---|
| `signInRequired` | *Sign in to use this.* |
| `notAllowedToPlay` | *This game is not open to you.* |
| `notOnInviteList` | *This game is invite only, and your Discord account is not on the list.* — from `requirePlay()`, *This game is invite only, and `<username>` is not on the list.* |
| `cannotCheckPlayList` | *The game cannot check who may play right now. Try again soon.* |
| `backendOffline` | *Online features are unavailable right now.* |
| `notConfigured` | *This online feature is not set up for this game.* |

### Example

The start screen from [Start here](#game-client-start-here): `canPlay()` labels the Play button, and `requirePlay()` lets the
player in, signing them in first when the game needs it.

```ts
// start-here.ts — from nothing to a signed-in player: create the client from the game's settings, label the Play
// button with who may play, then on Play make sure the player may play (signing in with Discord when the game needs
// it) and greet them.

import { createGameClient, type GameClient, type GameClientResult, type GameClientSettings, type PlayerIdentity } from "@codewrx/discord-game-client";
import { access, type PlayCheck } from "@codewrx/discord-game-client/access";
import { signIn } from "@codewrx/discord-game-client/sign-in";

/**
 * The game's public settings. In a project, import them instead:
 * `import gameBackend from "./config/game-backend.json";` — the App Builder writes that file.
 */
const gameBackend: GameClientSettings = {
    gameId: "my-kart-racer",
    supabaseUrl: "https://abcdefghijklmnop.supabase.co",
    publishableKey: "sb_publishable_0123456789abcdef",
    gameServerUrl: null,
};

/** The game's one client. Create it once; every part shares its sign-in. */
const client: GameClient = createGameClient(gameBackend);

/** The Play button of the start screen. */
const playButton: HTMLButtonElement = document.querySelector<HTMLButtonElement>("#play") ?? document.createElement("button");

/** The line under the Play button that tells the player what is happening. */
const statusLine: HTMLElement = document.querySelector<HTMLElement>("#status") ?? document.createElement("p");

/**
 * Labels the Play button with what pressing it will do.
 * @returns Nothing; the label changes when the check answers.
 */
async function labelPlayButton(): Promise<void> {
    const playCheck: GameClientResult<PlayCheck> = await access(client).canPlay();
    const needsSignIn: boolean = playCheck.status === "ok" && playCheck.value.reason === "signInRequired";
    playButton.textContent = needsSignIn ? "Sign in with Discord to play" : "Play";
}

/**
 * Gets the player into the game when they press Play.
 * @returns Nothing; the game starts, or the status line says why not.
 */
async function startGame(): Promise<void> {
    const playAnswer: GameClientResult<void> = await access(client).requirePlay();
    // Without a Game Backend the game still runs: it plays offline, as a guest.
    const isOffline: boolean = playAnswer.status === "refused" && playAnswer.reason === "notConfigured";
    if (playAnswer.status !== "ok" && !isOffline) {
        statusLine.textContent = playAnswer.message;
        return;
    }
    const player: PlayerIdentity | null = client.player;
    statusLine.textContent = player === null ? "Playing as a guest." : `Welcome, ${player.displayName}!`;
    // Start the game's scene here.
}

client.on("signedIn", ({ player }) => {
    statusLine.textContent = `Signed in as ${player.displayName}.`;
});
client.on("signedOut", () => {
    statusLine.textContent = "Signed out.";
    void labelPlayButton();
});

playButton.addEventListener("click", () => void startGame());
void labelPlayButton();
```

<a id="game-client-recipe-invite-only-game"></a>

## Recipe: a Discord Invite Only game

A Discord Invite Only game lets in only the Discord accounts on its own list: playtesters, a closed beta, a
group of friends. This recipe sets the game up in the App Builder, then gates the game's main menu with
[`access(client).requirePlay()`](#game-client-access).

### 1. Set it up in the App Builder

1. Open the project, choose **Game Services** in the ⋯ project menu and set up Discord sign-in in **Sign-in**. Until it is Ready, **Discord
   Player** and **Discord Invite Only** cannot be picked.
2. In **Who can play**, add the Discord usernames of the people who may play, each with a note (*Playtester*,
   *Artist*). There are no exceptions: you need an entry too — type your own Discord username and press **Add me**.
3. Pick **Discord Invite Only**. It takes effect at once, without restarting anything. While the list is empty,
   the panel warns that nobody can play.

Each game has its own list; another project's list never lets anyone in here. A person's first sign-in locks
their entry to their Discord account, so a later rename keeps their place, and someone else who takes the old name
is refused. **Free** unlocks an entry, for when a player moves to a new Discord account. Picking another mode keeps
the list for later.

The mode holds everywhere, not only on a screen in the game: someone not on the list cannot play, save, post scores,
buy or join a room. It does not hide the game's files from someone determined.

### 2. Gate the main menu

Call `requirePlay()` before the main menu shows. It signs the player in with Discord when nobody is signed in, then
checks the list:

| Answer | Show |
|---|---|
| `ok` | The main menu. |
| `refused` `notOnInviteList` | The message, which names the Discord username that was tried — *This game is invite only, and `<username>` is not on the list.* — and a way to sign in with another Discord account. |
| `refused` `cannotCheckPlayList` | The message and **Try again**. The list could not be checked, so nobody is let in; never offer a way around it. |
| anything else | The message and **Try again** (a cancelled or blocked sign-in, the backend paused or unreachable). |

```ts
// invite-only.ts — a Discord Invite Only game: before the main menu shows, `requirePlay()` signs the player in with
// Discord and checks the game's list. A listed player gets the menu; anyone else is told so, with the Discord
// username that was tried, and can sign in with another account. When the list cannot be checked, nobody gets in.

import { createGameClient, type GameClient, type GameClientResult, type GameClientSettings } from "@codewrx/discord-game-client";
import { access } from "@codewrx/discord-game-client/access";
import { signIn } from "@codewrx/discord-game-client/sign-in";

/**
 * The game's public settings. In a project, import them instead:
 * `import gameBackend from "./config/game-backend.json";` — the App Builder writes that file.
 */
const gameBackend: GameClientSettings = {
    gameId: "my-kart-racer",
    supabaseUrl: "https://abcdefghijklmnop.supabase.co",
    publishableKey: "sb_publishable_0123456789abcdef",
    gameServerUrl: null,
};

/** The game's one client. */
const client: GameClient = createGameClient(gameBackend);

/** The main menu, hidden until the player may play. */
const mainMenu: HTMLElement = document.querySelector<HTMLElement>("#main-menu") ?? document.createElement("nav");

/** The screen shown instead of the menu when the player may not play. */
const gateScreen: HTMLElement = document.querySelector<HTMLElement>("#gate") ?? document.createElement("section");

/** The gate screen's message. */
const gateMessage: HTMLElement = gateScreen.querySelector<HTMLElement>("p") ?? document.createElement("p");

/** The gate screen's button: try again, or sign in with another Discord account. */
const gateButton: HTMLButtonElement = gateScreen.querySelector<HTMLButtonElement>("button") ?? document.createElement("button");

/** What the gate button does next. */
let gateAction: () => Promise<void> = openGame;

/**
 * Shows the gate screen with a message and one button.
 * @param message What to tell the player.
 * @param buttonLabel The button's label.
 * @param action What the button does.
 */
function showGate(message: string, buttonLabel: string, action: () => Promise<void>): void {
    mainMenu.hidden = true;
    gateScreen.hidden = false;
    gateMessage.textContent = message;
    gateButton.textContent = buttonLabel;
    gateAction = action;
}

/**
 * Signs the player out, so the next `requirePlay()` asks Discord again and they can pick another account.
 * @returns Nothing; the gate opens again.
 */
async function switchAccount(): Promise<void> {
    await signIn(client).signOut();
    await openGame();
}

/**
 * Lets the player in before the menu shows: signs in with Discord when needed, then checks the invite list.
 * @returns Nothing; the menu shows, or the gate says why not.
 */
async function openGame(): Promise<void> {
    const playAnswer: GameClientResult<void> = await access(client).requirePlay();

    if (playAnswer.status === "ok") {
        gateScreen.hidden = true;
        mainMenu.hidden = false;
        return;
    }

    if (playAnswer.status === "refused" && playAnswer.reason === "notOnInviteList") {
        // The message names the Discord username that was tried, e.g. "… and kartfan is not on the list."
        showGate(playAnswer.message, "Sign in with another Discord account", switchAccount);
        return;
    }

    if (playAnswer.status === "refused" && playAnswer.reason === "cannotCheckPlayList") {
        // The list could not be checked, so nobody is let in: offer a retry, never a way around it.
        showGate(`${playAnswer.message} Nobody can play until it can.`, "Try again", openGame);
        return;
    }

    // A cancelled or blocked sign-in, the backend paused or unreachable: say so and let the player try again.
    showGate(playAnswer.message, "Try again", openGame);
}

gateButton.addEventListener("click", () => void gateAction());
void openGame();
```

### Testing it

- Signed in with an account on the list, the menu shows.
- Signed in with an account that is not on the list, the gate names that account's username. **Sign in with another
  Discord account** signs out and asks Discord again.
- Remove an entry in the panel and that player is refused at their next check; a match already running is not
  interrupted.

<a id="game-client-profile"></a>

## Profile

The profile part reads the signed-in player's profile in this game, keeps a little of the game's own data for the
player, and lets the player delete their account. Reading and writing a profile need the Game Backend's **Profiles**
service and a signed-in player; a guest is refused `signInRequired`. Deleting the account works without a Game Backend
too.

```ts
import { profile } from '@codewrx/discord-game-client/profile';
```

A profile is:

| Field | What it is |
|---|---|
| `playerId` | `discord:<Discord id>`. |
| `displayName` | The name to show for the player. |
| `avatarUrl` | The player's Discord avatar address, or `null`. |
| `gameData` | The game's own small data for this player: a plain JSON object, `{}` for a new player. |

### `profile(client).read()`

Reads the player's profile in this game.

| Answer | When |
|---|---|
| `ok` with the profile | The player is signed in. |
| `refused` `signInRequired` | Nobody is signed in. |
| `refused` `notConfigured` | The client has no Game Backend settings, or the backend has no profiles. |
| `refused` `backendOffline` | The developer paused the game's online services. |
| `notSent` | The backend could not be reached in time (`offline`, `timeout`, `serverError`). |

### `profile(client).writeGameData(data)`

Replaces the game's data for the player with `data`, a plain JSON object of at most 16 KB, and answers the profile
with the new data. The whole object is replaced, so write every field the game keeps. Saved games, larger or in
several slots, belong in [Saves](#game-client-saves).

| Answer | When |
|---|---|
| `ok` with the profile | The data was kept. |
| `refused` `invalidRequest` | `data` is not a plain object (an array, `null`, a number …). |
| `refused` `limitReached` | `data` is more than 16 KB as JSON. |
| `refused` `signInRequired` | Nobody is signed in. |
| `refused` `notConfigured`, `backendOffline` | As for `read()`. |
| `notSent` | The backend could not be reached in time. |

### `profile(client).deleteMyAccount()`

Deletes the player's account and everything the game keeps about them, then signs the player out on this device
(`signedOut` fires). It works even while the developer has paused the game's online services, so a player can always
leave. Ask the player to confirm first: nothing can be restored.

It works with or without a Game Backend, and removes the player from every layer the game uses:

| Layer | What is removed |
|---|---|
| CODEWRX Player Services | The player's agreement to share their Discord name with this game, their sign-ins to it, and their scores on its simple leaderboards. Their next sign-in to the game asks the question again. Other games are not touched. |
| The Game Backend | The player's account in this game's backend and everything the game keeps there about them. |
| The game server | Nothing is kept there about a player. |

With a Game Backend, its answer is the call's answer: once the backend's account is gone the call answers `ok`, and
CODEWRX is asked next. Without one, CODEWRX's answer is the call's answer.

| Answer | When |
|---|---|
| `ok` | The account is deleted and the player is signed out. |
| `refused` `signInRequired` | Nobody is signed in. |
| `refused` `notConfigured` | The client has neither CODEWRX Player Services nor Game Backend settings. |
| `notSent` | The backend (or, without one, CODEWRX) could not be reached in time; the account was not deleted. |

### Reasons

| Reason | Message |
|---|---|
| `signInRequired` | *Sign in to use this.* |
| `invalidRequest` | *The game data must be a plain object.* |
| `limitReached` | *That is more than this game allows.* |
| `backendOffline` | *Online features are unavailable right now.* |
| `notConfigured` | *This online feature is not set up for this game.* |

### Example

The player's kart colour kept in the profile, and a button that deletes the account:

```ts
// profile.ts — the player's profile: read it, keep the game's own small data for the player (here, the chosen kart
// colour), and let the player delete their account.

import { createGameClient, type GameClient, type GameClientResult, type PlayerProfile } from "@codewrx/discord-game-client";
import { profile } from "@codewrx/discord-game-client/profile";

/** The game's one client, made from its public settings (`src/config/game-backend.json`). */
const client: GameClient = createGameClient({
    gameId: "my-kart-racer",
    supabaseUrl: "https://abcdefghijklmnop.supabase.co",
    publishableKey: "sb_publishable_0123456789abcdef",
});

/** The kart colour a new player starts with. */
const DEFAULT_KART_COLOUR: string = "red";

/** Where the profile, or a problem, is shown. */
const profileLine: HTMLElement = document.querySelector<HTMLElement>("#profile") ?? document.createElement("p");

/**
 * Reads the kart colour the player chose last time.
 * @returns The colour, or the default for a new player, a guest, or when the backend cannot be reached.
 */
async function loadKartColour(): Promise<string> {
    const answer: GameClientResult<PlayerProfile> = await profile(client).read();
    if (answer.status !== "ok") return DEFAULT_KART_COLOUR;
    const savedColour: unknown = answer.value.gameData.kartColour;
    profileLine.textContent = `${answer.value.displayName}'s kart`;
    return typeof savedColour === "string" ? savedColour : DEFAULT_KART_COLOUR;
}

/**
 * Keeps the player's kart colour. The game data is replaced as a whole, so every field the game keeps is written.
 * @param kartColour The colour the player picked.
 * @returns True when it was kept.
 */
async function saveKartColour(kartColour: string): Promise<boolean> {
    const answer: GameClientResult<PlayerProfile> = await profile(client).writeGameData({ kartColour });
    if (answer.status === "ok") return true;
    // `signInRequired` for a guest, `limitReached` past 16 KB, `notSent` when the backend cannot be reached.
    profileLine.textContent = answer.message;
    return false;
}

/**
 * Deletes the player's account after they confirm; the client then signs out and emits `signedOut`.
 * @returns Nothing; the profile line says what happened.
 */
async function deleteAccount(): Promise<void> {
    if (!window.confirm("Delete your account and everything this game keeps about you?")) return;
    const answer: GameClientResult<void> = await profile(client).deleteMyAccount();
    profileLine.textContent = answer.status === "ok" ? "Your account was deleted." : answer.message;
}

document.querySelector<HTMLButtonElement>("#delete-account")?.addEventListener("click", () => void deleteAccount());
document.querySelector<HTMLSelectElement>("#kart-colour")?.addEventListener("change", (changeEvent: Event) => {
    const colourPicker: HTMLSelectElement = changeEvent.currentTarget as HTMLSelectElement;
    void saveKartColour(colourPicker.value);
});
void loadKartColour().then((kartColour: string) => {
    profileLine.dataset.kartColour = kartColour;
});
```

<a id="game-client-multiplayer"></a>

## Multiplayer

The multiplayer part prepares a game for a network session on the codewrx game server: it hands the game's networking
(the toolkit's `NetworkRunner`) the server address, the player's token and the game ID, checks a session before a join,
counts who is online, lists a session's players, and turns an invite into join options. The client never connects to
the game server itself — the game's networking does, with what the client hands over.

```ts
import { multiplayer } from '@codewrx/discord-game-client/multiplayer';
```

The part needs `gameServerUrl` in the game's settings (`src/config/game-backend.json`). It may be a `wss://` or
`https://` address; the client reaches the server's web routes at the same host. Without it every call is refused
`notConfigured`.

### `multiplayer(client).connection()`

Gives what the game's networking needs to join the game server, in one call:

| Field | What it is |
|---|---|
| `serverUrl` | The game server's address, as configured (`gameServerUrl`). |
| `authToken` | The signed-in player's Game Backend token. |
| `gameId` | The game ID. |

Hand it to the toolkit unchanged: `runner.startGame({ authToken, gameId, config: { serverUrl }, … })`. The game server
checks the token against the game's Game Backend, so a player signed in to one game cannot join another. It does not
matter how the player signed in — through CODEWRX sign-in or inside a Discord Activity — the token is the Game
Backend's either way.

Without a Game Backend the hand-over carries an empty token. A game server run with CODEWRX_API_KEY refuses it:
online play needs a Game Backend session.

| Answer | When |
|---|---|
| `ok` with the hand-over | The game has a game server and a signed-in player. (Without a Game Backend the hand-over is answered with an empty token, which the game server refuses.) |
| `refused` `signInRequired` | The game has a Game Backend and nobody is signed in. |
| `refused` `notConfigured` | No `gameServerUrl`, a bad game ID, or incomplete Game Backend settings. |

### `multiplayer(client).online()`

Reads `{ players, publicRooms }`: how many players are in the game's sessions, and how many sessions anyone can find
and join. Anyone may ask; no sign-in needed.

### `multiplayer(client).session(sessionName)`

Reads `{ exists, isOpen, isFull }` for one session. Anyone may ask.

### `multiplayer(client).checkJoin(sessionName)`

Checks a join before the game makes it. It answers `ok` when the join can go ahead, and otherwise refuses with the
first reason that applies:

| Answer | When |
|---|---|
| `refused` `alreadyInRoom` | The game is in another session (see `setCurrentSession`). |
| `refused` `roomClosed` | No session of that name runs, or it takes no new players. A game that opens rooms may then create it. |
| `refused` `roomFull` | Every seat is taken. |

### `multiplayer(client).members(sessionName)`

Lists `{ playerId, displayName }` for every player in a session. Only the session's members may ask: anyone else is
refused `permissionDenied`, and a guest `signInRequired`.

### `multiplayer(client).joinOptionsForInvite(invite)`

Turns an invite (`{ sessionName, inviteCode }`) into the options of a join: `{ sessionName, sessionProperties }`, where
`sessionProperties` is `{ cwxInvite: <code> }` for a protected session and `{}` for an open one. Pass both to
`startGame`. An invite link carries them in the game's address as `?cwxSession=<name>&cwxInvite=<code>`.

### `multiplayer(client).setCurrentSession(sessionName)`

Remembers the session the game is in, so `checkJoin` can refuse a second one, and emits `sessionChanged`. Call it with
the session's name after a join and with `null` after leaving. It is the one call that answers at once instead of
resolving a `GameClientResult`.

```ts
client.on('sessionChanged', ({ sessionName }) => console.log(sessionName ?? 'not in a session'));
```

### Answers every call shares

| Answer | When |
|---|---|
| `refused` `notConfigured` | No `gameServerUrl`, or a game server without the route yet (it answers 404). |
| `refused` `signInRequired` | The route needs a signed-in player and nobody is, or the server refused the token. |
| `refused` `invalidRequest` | The session name is empty. |
| `notSent` | The game server could not be reached in time (`offline`, `timeout`, `serverError`). |

### Reasons

| Reason | Message |
|---|---|
| `alreadyInRoom` | *You are already in another game room.* |
| `roomClosed` | *That game room is closed.* |
| `roomFull` | *That game room is full.* |
| `permissionDenied` | *You are not allowed to do that.* |
| `signInRequired` | *Sign in to use this.* |
| `notConfigured` | *This online feature is not set up for this game.* |

### Example: BabylonJS

A kart race joined with the Babylon Toolkit's `NetworkRunner`, from an invite link or the default race, with the
host's button that starts the race's [voice](#game-client-voice) channel:

```ts
// multiplayer-babylon.ts — a BabylonJS game joins a race on the codewrx game server with the Babylon Toolkit's
// networking: the Discord Game Client hands over the server address, the player's token and the game ID; the toolkit's
// `NetworkRunner` makes the connection. The client never connects to the game server itself. The room's host also
// gets a button that starts the race's Discord voice channel.

import { createGameClient, type GameClient, type GameClientResult, type GameRoomVoiceAnswer } from "@codewrx/discord-game-client";
import { multiplayer, type GameServerConnection, type InviteJoinOptions } from "@codewrx/discord-game-client/multiplayer";
import { signIn } from "@codewrx/discord-game-client/sign-in";
import { voice } from "@codewrx/discord-game-client/voice";

/**
 * The part of the Babylon Toolkit's `TOOLKIT.NetworkRunner` this example uses. In the game it is the real runner
 * (`new TOOLKIT.NetworkRunner(scene)`); the Discord Game Client never imports the toolkit.
 */
interface NetworkRunnerLike {
    /**
     * Connects and creates or joins a session.
     * @param args The start arguments (the toolkit's `StartGameArgs`).
     * @returns Whether the runner started.
     */
    startGame(args: {
        gameMode: number;
        sessionName: string;
        sessionProperties?: Record<string, string>;
        authToken: string;
        gameId: string;
        config: { serverUrl: string };
    }): Promise<{ ok: boolean; errorMessage: string | null }>;
    /**
     * Leaves the session and disconnects.
     * @returns Nothing.
     */
    shutdown(): Promise<void>;
}

/** The toolkit's `TOOLKIT.GameMode.Shared`: every player simulates their own kart. */
const SHARED_GAME_MODE: number = 1;

/** The race a player joins when the address carries no invite. */
const DEFAULT_SESSION_NAME: string = "friday-race";

/** The game's one client, made from its public settings (`src/config/game-backend.json`). */
const client: GameClient = createGameClient({
    gameId: "my-kart-racer",
    supabaseUrl: "https://abcdefghijklmnop.supabase.co",
    publishableKey: "sb_publishable_0123456789abcdef",
    gameServerUrl: "wss://game.example.com",
});

/** Where the race's state, or a problem, is shown. */
const statusLine: HTMLElement = document.querySelector<HTMLElement>("#race-status") ?? document.createElement("p");

/** The host's button that starts the race's Discord voice channel. */
const startVoiceButton: HTMLButtonElement = document.querySelector<HTMLButtonElement>("#start-voice") ?? document.createElement("button");

/**
 * Reads the session to join from the address: `?cwxSession=<name>&cwxInvite=<code>` from an invite link, else the
 * default race.
 * @returns The join options for the toolkit.
 */
async function joinOptionsFromAddress(): Promise<InviteJoinOptions> {
    const query: URLSearchParams = new URLSearchParams(window.location.search);
    const sessionName: string = query.get("cwxSession") ?? DEFAULT_SESSION_NAME;
    const answer: GameClientResult<InviteJoinOptions> = await multiplayer(client).joinOptionsForInvite({
        sessionName,
        inviteCode: query.get("cwxInvite"),
    });
    return answer.status === "ok" ? answer.value : { sessionName: DEFAULT_SESSION_NAME, sessionProperties: {} };
}

/**
 * Signs the player in, checks the race, and joins it with the toolkit's runner.
 * @param runner The game's `TOOLKIT.NetworkRunner`.
 * @returns True when the runner joined the race.
 */
export async function joinRace(runner: NetworkRunnerLike): Promise<boolean> {
    let handOver: GameClientResult<GameServerConnection> = await multiplayer(client).connection();
    if (handOver.status === "refused" && handOver.reason === "signInRequired") {
        await signIn(client).withDiscord({ mode: "popup" });
        handOver = await multiplayer(client).connection();
    }
    if (handOver.status !== "ok") {
        statusLine.textContent = handOver.message;
        return false;
    }
    const joinOptions: InviteJoinOptions = await joinOptionsFromAddress();
    const joinCheck: GameClientResult<void> = await multiplayer(client).checkJoin(joinOptions.sessionName);
    // `roomFull` and `alreadyInRoom` stop the join; `roomClosed` means nobody is racing yet, so this player opens it.
    if (joinCheck.status === "refused" && joinCheck.reason !== "roomClosed") {
        statusLine.textContent = joinCheck.message;
        return false;
    }
    const started: { ok: boolean; errorMessage: string | null } = await runner.startGame({
        gameMode: SHARED_GAME_MODE,
        sessionName: joinOptions.sessionName,
        sessionProperties: joinOptions.sessionProperties,
        authToken: handOver.value.authToken,
        gameId: handOver.value.gameId,
        config: { serverUrl: handOver.value.serverUrl },
    });
    if (!started.ok) {
        statusLine.textContent = started.errorMessage ?? "The race could not be joined.";
        return false;
    }
    multiplayer(client).setCurrentSession(joinOptions.sessionName);
    statusLine.textContent = `Racing in ${joinOptions.sessionName}.`;
    await showVoice(joinOptions.sessionName);
    return true;
}

/**
 * Leaves the race and tells the client, so the next `checkJoin` allows another race.
 * @param runner The game's `TOOLKIT.NetworkRunner`.
 * @returns Nothing.
 */
export async function leaveRace(runner: NetworkRunnerLike): Promise<void> {
    await runner.shutdown();
    multiplayer(client).setCurrentSession(null);
    startVoiceButton.hidden = true;
    statusLine.textContent = "You left the race.";
}

/**
 * Shows the race's voice channel: an "Open voice" link once it is ready, a start button for the room's host.
 * @param sessionName The race's session name.
 * @returns Nothing.
 */
async function showVoice(sessionName: string): Promise<void> {
    const answer: GameClientResult<GameRoomVoiceAnswer> = await voice(client).channel(sessionName);
    // `notFound` when the game server runs no voice bot: the race simply has no voice.
    if (answer.status !== "ok") return;
    startVoiceButton.hidden = answer.value.canStart !== true;
    startVoiceButton.onclick = () => void startVoice(sessionName);
    if (answer.value.state === "ready") statusLine.textContent = `Voice: ${answer.value.channelName ?? "ready"}.`;
}

/**
 * Starts the race's voice channel (host only), then opens it in Discord.
 * @param sessionName The race's session name.
 * @returns Nothing; the status line says what happened.
 */
async function startVoice(sessionName: string): Promise<void> {
    const answer: GameClientResult<GameRoomVoiceAnswer> = await voice(client).startVoice(sessionName);
    // `permissionDenied` for anyone but the room's host.
    if (answer.status !== "ok") {
        statusLine.textContent = answer.message;
        return;
    }
    startVoiceButton.hidden = true;
    if (answer.value.state === "ready") await voice(client).openInDiscord(sessionName);
    else statusLine.textContent = "Discord is making the voice channel…";
}

client.on("sessionChanged", ({ sessionName }) => {
    document.body.dataset.raceSession = sessionName ?? "";
});
```

### Example: ThreeJS

A ThreeJS game's lobby — how busy the game is, a room check, the room's players — and the join with the hand-over:

```ts
// multiplayer-three.ts — a ThreeJS game's lobby: how busy the game is, whether a room takes players, who is in it, then
// the join through the toolkit's networking with the hand-over from the Discord Game Client. The ThreeJS scene is not touched:
// the client works beside any engine, and never connects to the game server itself.

import { createGameClient, type GameClient, type GameClientResult, type RoomMember } from "@codewrx/discord-game-client";
import { multiplayer, type GameServerConnection, type OnlineCount } from "@codewrx/discord-game-client/multiplayer";
import { signIn } from "@codewrx/discord-game-client/sign-in";

/**
 * The part of the toolkit's networking runner this example uses. In the game it is the real runner; the Discord Game Client
 * never imports the toolkit.
 */
interface NetworkRunnerLike {
    /**
     * Connects and creates or joins a session.
     * @param args The start arguments.
     * @returns Whether the runner started.
     */
    startGame(args: {
        gameMode: number;
        sessionName: string;
        authToken: string;
        gameId: string;
        config: { serverUrl: string };
    }): Promise<{ ok: boolean; errorMessage: string | null }>;
    /**
     * Leaves the session and disconnects.
     * @returns Nothing.
     */
    shutdown(): Promise<void>;
}

/** The toolkit's `GameMode.Shared`: every player simulates what they own. */
const SHARED_GAME_MODE: number = 1;

/** The game's one client, made from its public settings (`src/config/game-backend.json`). */
const client: GameClient = createGameClient({
    gameId: "space-dogfight",
    supabaseUrl: "https://abcdefghijklmnop.supabase.co",
    publishableKey: "sb_publishable_0123456789abcdef",
    gameServerUrl: "wss://game.example.com",
});

/** The lobby's line of how busy the game is. */
const onlineLine: HTMLElement = document.querySelector<HTMLElement>("#online") ?? document.createElement("p");

/** The lobby's list of players in the chosen room. */
const memberList: HTMLElement = document.querySelector<HTMLElement>("#members") ?? document.createElement("ul");

/**
 * Shows how many players are online and how many rooms anyone can join.
 * @returns Nothing.
 */
async function showOnline(): Promise<void> {
    const answer: GameClientResult<OnlineCount> = await multiplayer(client).online();
    onlineLine.textContent =
        answer.status === "ok" ? `${answer.value.players} pilots online in ${answer.value.publicRooms} open rooms` : answer.message;
}

/**
 * Shows who is in a room. Only the room's members may ask, so it is shown once the player is in.
 * @param sessionName The room's session name.
 * @returns Nothing.
 */
async function showMembers(sessionName: string): Promise<void> {
    const answer: GameClientResult<RoomMember[]> = await multiplayer(client).members(sessionName);
    memberList.replaceChildren();
    if (answer.status !== "ok") return;
    for (const member of answer.value) {
        const item: HTMLLIElement = document.createElement("li");
        item.textContent = member.displayName;
        memberList.append(item);
    }
}

/**
 * Joins a room that is open and has a free seat.
 * @param runner The game's networking runner.
 * @param sessionName The room to join.
 * @returns True when the runner joined.
 */
export async function joinRoom(runner: NetworkRunnerLike, sessionName: string): Promise<boolean> {
    const joinCheck: GameClientResult<void> = await multiplayer(client).checkJoin(sessionName);
    if (joinCheck.status !== "ok") {
        // `roomClosed`, `roomFull` or `alreadyInRoom`, with a sentence to show.
        onlineLine.textContent = joinCheck.message;
        return false;
    }
    let handOver: GameClientResult<GameServerConnection> = await multiplayer(client).connection();
    if (handOver.status === "refused" && handOver.reason === "signInRequired") {
        await signIn(client).withDiscord({ mode: "popup" });
        handOver = await multiplayer(client).connection();
    }
    if (handOver.status !== "ok") {
        onlineLine.textContent = handOver.message;
        return false;
    }
    const { authToken, gameId, serverUrl } = handOver.value;
    const started: { ok: boolean; errorMessage: string | null } = await runner.startGame({
        gameMode: SHARED_GAME_MODE,
        sessionName,
        authToken,
        gameId,
        config: { serverUrl },
    });
    if (!started.ok) return false;
    multiplayer(client).setCurrentSession(sessionName);
    await showMembers(sessionName);
    return true;
}

/**
 * Leaves the room and tells the client.
 * @param runner The game's networking runner.
 * @returns Nothing.
 */
export async function leaveRoom(runner: NetworkRunnerLike): Promise<void> {
    await runner.shutdown();
    multiplayer(client).setCurrentSession(null);
    memberList.replaceChildren();
    await showOnline();
}

void showOnline();
```

<a id="game-client-voice"></a>

## Voice

The voice part gives a game room a Discord voice channel, through the codewrx game server's voice bot. Every player
can read the channel and open it in Discord; only the room's host can start it. The calls use the same sign-in as the
rest of the client: the player's Game Backend token goes to the game server with each call.

```ts
import { voice } from '@codewrx/discord-game-client/voice';
```

The part needs `gameServerUrl` in the game's settings, and a game server that runs the Discord voice bot. A channel
answer is:

| Field | What it is |
|---|---|
| `state` | `off` until the host starts voice, `pending` while Discord makes the channel, `ready`, or `unavailable`. |
| `channelName` | The channel's name; absent while `off`. |
| `canStart` | Only while `off` or `unavailable`: `true` when this player is the room's host and may start (or retry) voice. |
| `inviteUrl` | The channel's Discord invite, once `ready`. |
| `needsServerJoin` | `true` when this player must join the game's Discord server before the channel lets them in. |

### `voice(client).channel(sessionName)`

Reads the game room's voice channel. A signed-in player's token is sent, so `canStart` and `inviteUrl` are this
player's own; a guest sees the state only.

| Answer | When |
|---|---|
| `ok` with the channel | The game server has a voice channel record for the room. |
| `refused` `notFound` | The server runs no voice bot, the room is unknown, or it is a private room the player was not let into. |
| `refused` `notConfigured` | No `gameServerUrl`. |
| `notSent` | The game server could not be reached in time. |

### `voice(client).startVoice(sessionName)`

Starts (or retries) the room's voice channel and answers the channel after the start — usually `pending`, then
`ready` on the next `channel()` read. Show the start button only when `channel()` answered `canStart: true`.

| Answer | When |
|---|---|
| `ok` with the channel | The player is the room's host. |
| `refused` `permissionDenied` | Anyone but the room's host. |
| `refused` `signInRequired` | Nobody is signed in, or the server refused the token. |
| `refused` `notFound` | As for `channel()`. |

### `voice(client).openInDiscord(sessionName)`

Reads the channel and opens its `inviteUrl` in a new tab (`window.open(url, '_blank', 'noopener')`). Call it from a
click, so the browser lets the tab open.

| Answer | When |
|---|---|
| `ok` | The invite was opened. |
| `refused` `notFound` | The channel has no invite yet (not `ready`), or as for `channel()`. |
| `refused` `popupBlocked` | There is no browser window to open it from. |

### Reasons

| Reason | Message |
|---|---|
| `permissionDenied` | *You are not allowed to do that.* |
| `notFound` | *That could not be found.* |
| `signInRequired` | *Sign in to use this.* |
| `notConfigured` | *This online feature is not set up for this game.* |

### Example

The [multiplayer](#game-client-multiplayer) BabylonJS example shows the channel after the join, a start button for the host
only, and opens the channel in Discord once it is ready:

```ts
// multiplayer-babylon.ts — a BabylonJS game joins a race on the codewrx game server with the Babylon Toolkit's
// networking: the Discord Game Client hands over the server address, the player's token and the game ID; the toolkit's
// `NetworkRunner` makes the connection. The client never connects to the game server itself. The room's host also
// gets a button that starts the race's Discord voice channel.

import { createGameClient, type GameClient, type GameClientResult, type GameRoomVoiceAnswer } from "@codewrx/discord-game-client";
import { multiplayer, type GameServerConnection, type InviteJoinOptions } from "@codewrx/discord-game-client/multiplayer";
import { signIn } from "@codewrx/discord-game-client/sign-in";
import { voice } from "@codewrx/discord-game-client/voice";

/**
 * The part of the Babylon Toolkit's `TOOLKIT.NetworkRunner` this example uses. In the game it is the real runner
 * (`new TOOLKIT.NetworkRunner(scene)`); the Discord Game Client never imports the toolkit.
 */
interface NetworkRunnerLike {
    /**
     * Connects and creates or joins a session.
     * @param args The start arguments (the toolkit's `StartGameArgs`).
     * @returns Whether the runner started.
     */
    startGame(args: {
        gameMode: number;
        sessionName: string;
        sessionProperties?: Record<string, string>;
        authToken: string;
        gameId: string;
        config: { serverUrl: string };
    }): Promise<{ ok: boolean; errorMessage: string | null }>;
    /**
     * Leaves the session and disconnects.
     * @returns Nothing.
     */
    shutdown(): Promise<void>;
}

/** The toolkit's `TOOLKIT.GameMode.Shared`: every player simulates their own kart. */
const SHARED_GAME_MODE: number = 1;

/** The race a player joins when the address carries no invite. */
const DEFAULT_SESSION_NAME: string = "friday-race";

/** The game's one client, made from its public settings (`src/config/game-backend.json`). */
const client: GameClient = createGameClient({
    gameId: "my-kart-racer",
    supabaseUrl: "https://abcdefghijklmnop.supabase.co",
    publishableKey: "sb_publishable_0123456789abcdef",
    gameServerUrl: "wss://game.example.com",
});

/** Where the race's state, or a problem, is shown. */
const statusLine: HTMLElement = document.querySelector<HTMLElement>("#race-status") ?? document.createElement("p");

/** The host's button that starts the race's Discord voice channel. */
const startVoiceButton: HTMLButtonElement = document.querySelector<HTMLButtonElement>("#start-voice") ?? document.createElement("button");

/**
 * Reads the session to join from the address: `?cwxSession=<name>&cwxInvite=<code>` from an invite link, else the
 * default race.
 * @returns The join options for the toolkit.
 */
async function joinOptionsFromAddress(): Promise<InviteJoinOptions> {
    const query: URLSearchParams = new URLSearchParams(window.location.search);
    const sessionName: string = query.get("cwxSession") ?? DEFAULT_SESSION_NAME;
    const answer: GameClientResult<InviteJoinOptions> = await multiplayer(client).joinOptionsForInvite({
        sessionName,
        inviteCode: query.get("cwxInvite"),
    });
    return answer.status === "ok" ? answer.value : { sessionName: DEFAULT_SESSION_NAME, sessionProperties: {} };
}

/**
 * Signs the player in, checks the race, and joins it with the toolkit's runner.
 * @param runner The game's `TOOLKIT.NetworkRunner`.
 * @returns True when the runner joined the race.
 */
export async function joinRace(runner: NetworkRunnerLike): Promise<boolean> {
    let handOver: GameClientResult<GameServerConnection> = await multiplayer(client).connection();
    if (handOver.status === "refused" && handOver.reason === "signInRequired") {
        await signIn(client).withDiscord({ mode: "popup" });
        handOver = await multiplayer(client).connection();
    }
    if (handOver.status !== "ok") {
        statusLine.textContent = handOver.message;
        return false;
    }
    const joinOptions: InviteJoinOptions = await joinOptionsFromAddress();
    const joinCheck: GameClientResult<void> = await multiplayer(client).checkJoin(joinOptions.sessionName);
    // `roomFull` and `alreadyInRoom` stop the join; `roomClosed` means nobody is racing yet, so this player opens it.
    if (joinCheck.status === "refused" && joinCheck.reason !== "roomClosed") {
        statusLine.textContent = joinCheck.message;
        return false;
    }
    const started: { ok: boolean; errorMessage: string | null } = await runner.startGame({
        gameMode: SHARED_GAME_MODE,
        sessionName: joinOptions.sessionName,
        sessionProperties: joinOptions.sessionProperties,
        authToken: handOver.value.authToken,
        gameId: handOver.value.gameId,
        config: { serverUrl: handOver.value.serverUrl },
    });
    if (!started.ok) {
        statusLine.textContent = started.errorMessage ?? "The race could not be joined.";
        return false;
    }
    multiplayer(client).setCurrentSession(joinOptions.sessionName);
    statusLine.textContent = `Racing in ${joinOptions.sessionName}.`;
    await showVoice(joinOptions.sessionName);
    return true;
}

/**
 * Leaves the race and tells the client, so the next `checkJoin` allows another race.
 * @param runner The game's `TOOLKIT.NetworkRunner`.
 * @returns Nothing.
 */
export async function leaveRace(runner: NetworkRunnerLike): Promise<void> {
    await runner.shutdown();
    multiplayer(client).setCurrentSession(null);
    startVoiceButton.hidden = true;
    statusLine.textContent = "You left the race.";
}

/**
 * Shows the race's voice channel: an "Open voice" link once it is ready, a start button for the room's host.
 * @param sessionName The race's session name.
 * @returns Nothing.
 */
async function showVoice(sessionName: string): Promise<void> {
    const answer: GameClientResult<GameRoomVoiceAnswer> = await voice(client).channel(sessionName);
    // `notFound` when the game server runs no voice bot: the race simply has no voice.
    if (answer.status !== "ok") return;
    startVoiceButton.hidden = answer.value.canStart !== true;
    startVoiceButton.onclick = () => void startVoice(sessionName);
    if (answer.value.state === "ready") statusLine.textContent = `Voice: ${answer.value.channelName ?? "ready"}.`;
}

/**
 * Starts the race's voice channel (host only), then opens it in Discord.
 * @param sessionName The race's session name.
 * @returns Nothing; the status line says what happened.
 */
async function startVoice(sessionName: string): Promise<void> {
    const answer: GameClientResult<GameRoomVoiceAnswer> = await voice(client).startVoice(sessionName);
    // `permissionDenied` for anyone but the room's host.
    if (answer.status !== "ok") {
        statusLine.textContent = answer.message;
        return;
    }
    startVoiceButton.hidden = true;
    if (answer.value.state === "ready") await voice(client).openInDiscord(sessionName);
    else statusLine.textContent = "Discord is making the voice channel…";
}

client.on("sessionChanged", ({ sessionName }) => {
    document.body.dataset.raceSession = sessionName ?? "";
});
```

<a id="game-client-saves"></a>

## Saves

The saves part keeps the player's saved games in the Game Backend, in named slots, so a game saved on one device
opens on another. Each player sees only their own slots. It needs the Game Backend's **Saves** service and a
signed-in player who may play the game; a guest is refused `signInRequired`.

```ts
import { saves } from '@codewrx/discord-game-client/saves';
```

A slot is:

| Field | What it is |
|---|---|
| `slot` | The slot's name: 1 to 64 letters, digits, `_` or `-` (`slot-1`, `autosave`, `chapter_2`). |
| `data` | Any JSON value the game saved. |
| `revision` | Goes up by one with every write. Keep it: the next write passes it back. |
| `updatedAt` | When the slot was last written (ISO 8601). |

Each game has two limits, set in the App Builder's **Game Services** panel: at most `max_save_slots` slots per player
(10 by default) and at most `max_save_bytes` per slot as JSON (256 KB by default).

### Revisions and conflicts

A player may play on a laptop and a phone. If both kept writing blindly, the later write would silently throw away
progress made on the other device. So every write names the revision it read:

- a new slot is written with `expectedRevision` `null`;
- an existing slot with the `revision` the game last read or wrote.

When the slot changed since — another device wrote it, or deleted it — the write is refused `saveConflict`, and the
refusal carries the copy stored now in `stored` (`null` when the slot was deleted). The game decides: load the stored
copy, keep its own by writing again with `stored.revision`, or ask the player. `stored` appears only on a
`saveConflict` refusal; it is absent on every other answer, and when the stored copy could not be read.

### `saves(client).write(slot, data, expectedRevision)`

Writes one slot and answers it as stored, with its new revision.

| Answer | When |
|---|---|
| `ok` with the slot | The slot was written; keep `revision` for the next write. |
| `refused` `saveConflict` | The slot changed on another device; `stored` is the copy stored now, or `null` when it was deleted. |
| `refused` `limitReached` | The data is larger than `max_save_bytes`, or a new slot would pass `max_save_slots`. |
| `refused` `invalidRequest` | A bad slot name, `data` left out, or an `expectedRevision` that is not `null` or a whole number. Nothing is sent. |

### `saves(client).read(slot)`

Reads one slot with its data.

| Answer | When |
|---|---|
| `ok` with the slot | The player has that slot. |
| `refused` `notFound` | The player has no slot of that name. |
| `refused` `invalidRequest` | A bad slot name. Nothing is sent. |

### `saves(client).list()`

Lists the player's slots in this game, by name, without their data: `{ slot, revision, updatedAt, sizeBytes }` for
each. Use it for a load screen, then `read` the slot the player picks.

### `saves(client).remove(slot)`

Deletes one slot. Deleting a slot that is not there is not an error. A device that still holds the slot's revision
gets `saveConflict` with `stored: null` at its next write.

### Answers every call shares

| Answer | When |
|---|---|
| `refused` `signInRequired` | Nobody is signed in. |
| `refused` `notAllowedToPlay`, `notOnInviteList` | The game's play mode does not let this player in (see [Access](#game-client-access)). |
| `refused` `backendOffline` | The developer paused the game's online services. |
| `refused` `notConfigured` | The client has no Game Backend settings, or the backend has no saves. |
| `notSent` | The backend could not be reached in time (`offline`, `timeout`, `serverError`). Keep the save on the device and try again. |

### Reasons

| Reason | Message |
|---|---|
| `saveConflict` | *This save was changed somewhere else. Load it again before saving.* |
| `limitReached` | *That is more than this game allows.* |
| `notFound` | *That could not be found.* |
| `signInRequired` | *Sign in to use this.* |
| `backendOffline` | *Online features are unavailable right now.* |

### Example

A save, load and delete flow with conflict handling — the [Cloud saves recipe](#game-client-recipe-cloud-saves) explains it:

```ts
// cloud-saves.ts — cloud saves with a load screen: list the player's slots, load one, save over it with the revision
// it was loaded at, and settle a conflict when the same slot was saved on another device in the meantime.

import { createGameClient, type GameClient, type GameClientResult, type GameClientSettings, type SaveSlot, type SaveSlotSummary } from "@codewrx/discord-game-client";
import { saves } from "@codewrx/discord-game-client/saves";
import { signIn } from "@codewrx/discord-game-client/sign-in";

/** What the game keeps in a save slot. */
interface KartRacerSave {
    /** The highest unlocked track. */
    unlockedTrack: number;
    /** Coins earned. */
    coins: number;
}

/**
 * The game's public settings. In a project, import them instead:
 * `import gameBackend from "./config/game-backend.json";` — the App Builder writes that file.
 */
const gameBackend: GameClientSettings = {
    gameId: "my-kart-racer",
    supabaseUrl: "https://abcdefghijklmnop.supabase.co",
    publishableKey: "sb_publishable_0123456789abcdef",
    gameServerUrl: null,
};

/** The game's one client. */
const client: GameClient = createGameClient(gameBackend);

/** The game's progress in memory. */
let progress: KartRacerSave = { unlockedTrack: 1, coins: 0 };

/** The slot being played, and the revision it was loaded or last saved at (`null` for a slot not saved yet). */
const current: { slot: string; revision: number | null } = { slot: "slot-1", revision: null };

/**
 * Fills the load screen with the player's slots.
 * @returns The slots, newest first; empty when nothing could be read.
 */
async function listSaves(): Promise<SaveSlotSummary[]> {
    const answer: GameClientResult<SaveSlotSummary[]> = await saves(client).list();
    if (answer.status !== "ok") {
        console.warn(answer.message);
        return [];
    }
    return [...answer.value].sort((first, second) => second.updatedAt.localeCompare(first.updatedAt));
}

/**
 * Loads one slot into the game, remembering its revision for the next save.
 * @param slot The slot's name.
 * @returns True when the slot was loaded; a slot that does not exist yet starts a new game.
 */
async function loadGame(slot: string): Promise<boolean> {
    const answer: GameClientResult<SaveSlot> = await saves(client).read(slot);
    if (answer.status === "refused" && answer.reason === "notFound") {
        progress = { unlockedTrack: 1, coins: 0 };
        current.slot = slot;
        current.revision = null;
        return true;
    }
    if (answer.status !== "ok") {
        console.warn(answer.message);
        return false;
    }
    progress = answer.value.data as KartRacerSave;
    current.slot = slot;
    current.revision = answer.value.revision;
    return true;
}

/**
 * Saves the game's progress to the current slot.
 * @returns True when it was saved.
 */
async function saveGame(): Promise<boolean> {
    const answer: GameClientResult<SaveSlot> = await saves(client).write(current.slot, progress, current.revision);
    if (answer.status === "ok") {
        current.revision = answer.value.revision;
        return true;
    }
    if (answer.status === "refused" && answer.reason === "saveConflict") return settleConflict(answer.stored);
    // Not saved (offline, paused, a limit): keep playing; the next save tries again.
    console.warn(answer.message);
    return false;
}

/**
 * Settles a conflict: the slot was saved (or deleted) on another device since this one loaded it. This game keeps
 * whichever copy has gone further; a game could also ask the player.
 * @param stored The copy stored now, `null` when it was deleted, or `undefined` when it could not be read.
 * @returns True when the game's own copy was saved after all.
 */
async function settleConflict(stored: SaveSlot | null | undefined): Promise<boolean> {
    if (stored === undefined) return false;
    const storedProgress: KartRacerSave | null = stored === null ? null : (stored.data as KartRacerSave);
    const storedIsFurther: boolean = storedProgress !== null && storedProgress.unlockedTrack > progress.unlockedTrack;
    if (stored !== null && storedIsFurther) {
        progress = storedProgress as KartRacerSave;
        current.revision = stored.revision;
        return false;
    }
    // Write over the stored copy once: name its revision (or `null` to make the deleted slot again). Another conflict
    // now means a third device is saving too; the next save tries again.
    const overwriteRevision: number | null = stored === null ? null : stored.revision;
    const answer: GameClientResult<SaveSlot> = await saves(client).write(current.slot, progress, overwriteRevision);
    if (answer.status !== "ok") return false;
    current.revision = answer.value.revision;
    return true;
}

/**
 * Deletes a slot from the load screen.
 * @param slot The slot's name.
 */
async function deleteSave(slot: string): Promise<void> {
    const answer: GameClientResult<void> = await saves(client).remove(slot);
    if (answer.status !== "ok") console.warn(answer.message);
}

/**
 * Signs in, then loads the newest slot or starts a new game.
 * @returns Nothing.
 */
async function startGame(): Promise<void> {
    const player = await signIn(client).current();
    if (player.status !== "ok" || player.value === null) {
        await signIn(client).withDiscord();
        return;
    }
    const slots: SaveSlotSummary[] = await listSaves();
    await loadGame(slots[0]?.slot ?? "slot-1");
}

/** Saves when a race ends. */
document.addEventListener("race-finished", () => void saveGame());

/** The load screen's delete buttons name their slot in `data-slot`. */
document.querySelectorAll<HTMLButtonElement>("button[data-slot]").forEach((button) => {
    button.addEventListener("click", () => void deleteSave(button.dataset.slot ?? ""));
});

void startGame();
```

<a id="game-client-recipe-cloud-saves"></a>

## Recipe: cloud saves

Cloud saves keep a player's progress in the game's Game Backend, so a race won on the laptop is there on the phone.
This recipe turns the Saves service on, then builds a load screen, a save after every race and a fair answer when
the same slot was saved on two devices, with [`saves(client)`](#game-client-saves).

### 1. Turn saves on in the App Builder

1. Open the project, choose **Game Services** in the ⋯ project menu and set up the Game Backend if it is not set up yet. **Saves** is one of its
   services; it is Ready once setup finishes.
2. In **Saves**, set how many slots each player may have (10 by default) and how large one slot may be (256 KB by
   default). A write past either limit is refused `limitReached`.
3. **Players** shows each player's slots and lets you delete them, for a player who asks you to.

Saves need a signed-in player who may play the game: a guest is refused `signInRequired`, and the game's
[play mode](#game-client-access) applies to saves too.

### 2. Load, save, settle

- **Load screen**: `list()` gives every slot's name, revision, last write time and size, without the data; `read()`
  the one the player picks and keep its `revision`.
- **Save**: `write(slot, data, revision)` with the revision kept from the load or the last save — `null` for a slot
  that is new. Keep the answer's `revision` for the next save.
- **Conflict**: when the slot was saved (or deleted) on another device in the meantime, the write is refused
  `saveConflict`, and `stored` holds the copy stored now (`null` when it was deleted). Load it, keep yours by writing
  again with `stored.revision`, or ask the player which to keep — never write with a guessed revision.
- **Offline**: a `notSent` answer means nothing was saved. Keep playing and save again later; keep a local copy if
  the game must survive a closed tab without a connection.

```ts
// cloud-saves.ts — cloud saves with a load screen: list the player's slots, load one, save over it with the revision
// it was loaded at, and settle a conflict when the same slot was saved on another device in the meantime.

import { createGameClient, type GameClient, type GameClientResult, type GameClientSettings, type SaveSlot, type SaveSlotSummary } from "@codewrx/discord-game-client";
import { saves } from "@codewrx/discord-game-client/saves";
import { signIn } from "@codewrx/discord-game-client/sign-in";

/** What the game keeps in a save slot. */
interface KartRacerSave {
    /** The highest unlocked track. */
    unlockedTrack: number;
    /** Coins earned. */
    coins: number;
}

/**
 * The game's public settings. In a project, import them instead:
 * `import gameBackend from "./config/game-backend.json";` — the App Builder writes that file.
 */
const gameBackend: GameClientSettings = {
    gameId: "my-kart-racer",
    supabaseUrl: "https://abcdefghijklmnop.supabase.co",
    publishableKey: "sb_publishable_0123456789abcdef",
    gameServerUrl: null,
};

/** The game's one client. */
const client: GameClient = createGameClient(gameBackend);

/** The game's progress in memory. */
let progress: KartRacerSave = { unlockedTrack: 1, coins: 0 };

/** The slot being played, and the revision it was loaded or last saved at (`null` for a slot not saved yet). */
const current: { slot: string; revision: number | null } = { slot: "slot-1", revision: null };

/**
 * Fills the load screen with the player's slots.
 * @returns The slots, newest first; empty when nothing could be read.
 */
async function listSaves(): Promise<SaveSlotSummary[]> {
    const answer: GameClientResult<SaveSlotSummary[]> = await saves(client).list();
    if (answer.status !== "ok") {
        console.warn(answer.message);
        return [];
    }
    return [...answer.value].sort((first, second) => second.updatedAt.localeCompare(first.updatedAt));
}

/**
 * Loads one slot into the game, remembering its revision for the next save.
 * @param slot The slot's name.
 * @returns True when the slot was loaded; a slot that does not exist yet starts a new game.
 */
async function loadGame(slot: string): Promise<boolean> {
    const answer: GameClientResult<SaveSlot> = await saves(client).read(slot);
    if (answer.status === "refused" && answer.reason === "notFound") {
        progress = { unlockedTrack: 1, coins: 0 };
        current.slot = slot;
        current.revision = null;
        return true;
    }
    if (answer.status !== "ok") {
        console.warn(answer.message);
        return false;
    }
    progress = answer.value.data as KartRacerSave;
    current.slot = slot;
    current.revision = answer.value.revision;
    return true;
}

/**
 * Saves the game's progress to the current slot.
 * @returns True when it was saved.
 */
async function saveGame(): Promise<boolean> {
    const answer: GameClientResult<SaveSlot> = await saves(client).write(current.slot, progress, current.revision);
    if (answer.status === "ok") {
        current.revision = answer.value.revision;
        return true;
    }
    if (answer.status === "refused" && answer.reason === "saveConflict") return settleConflict(answer.stored);
    // Not saved (offline, paused, a limit): keep playing; the next save tries again.
    console.warn(answer.message);
    return false;
}

/**
 * Settles a conflict: the slot was saved (or deleted) on another device since this one loaded it. This game keeps
 * whichever copy has gone further; a game could also ask the player.
 * @param stored The copy stored now, `null` when it was deleted, or `undefined` when it could not be read.
 * @returns True when the game's own copy was saved after all.
 */
async function settleConflict(stored: SaveSlot | null | undefined): Promise<boolean> {
    if (stored === undefined) return false;
    const storedProgress: KartRacerSave | null = stored === null ? null : (stored.data as KartRacerSave);
    const storedIsFurther: boolean = storedProgress !== null && storedProgress.unlockedTrack > progress.unlockedTrack;
    if (stored !== null && storedIsFurther) {
        progress = storedProgress as KartRacerSave;
        current.revision = stored.revision;
        return false;
    }
    // Write over the stored copy once: name its revision (or `null` to make the deleted slot again). Another conflict
    // now means a third device is saving too; the next save tries again.
    const overwriteRevision: number | null = stored === null ? null : stored.revision;
    const answer: GameClientResult<SaveSlot> = await saves(client).write(current.slot, progress, overwriteRevision);
    if (answer.status !== "ok") return false;
    current.revision = answer.value.revision;
    return true;
}

/**
 * Deletes a slot from the load screen.
 * @param slot The slot's name.
 */
async function deleteSave(slot: string): Promise<void> {
    const answer: GameClientResult<void> = await saves(client).remove(slot);
    if (answer.status !== "ok") console.warn(answer.message);
}

/**
 * Signs in, then loads the newest slot or starts a new game.
 * @returns Nothing.
 */
async function startGame(): Promise<void> {
    const player = await signIn(client).current();
    if (player.status !== "ok" || player.value === null) {
        await signIn(client).withDiscord();
        return;
    }
    const slots: SaveSlotSummary[] = await listSaves();
    await loadGame(slots[0]?.slot ?? "slot-1");
}

/** Saves when a race ends. */
document.addEventListener("race-finished", () => void saveGame());

/** The load screen's delete buttons name their slot in `data-slot`. */
document.querySelectorAll<HTMLButtonElement>("button[data-slot]").forEach((button) => {
    button.addEventListener("click", () => void deleteSave(button.dataset.slot ?? ""));
});

void startGame();
```

### Testing it

- Save on one browser, open the game in another browser (or a private window) signed in with the same Discord
  account, and load: the same slot, the same revision.
- Load the same slot in both, save in one, then save in the other: the second save is refused `saveConflict` and
  `stored` is the first one's copy.
- Delete the slot in the App Builder's **Players** section: the next `read` answers `notFound`, and a device still
  holding the old revision gets `saveConflict` with `stored: null`.

<a id="game-client-friends-and-invites"></a>

## Friends and invites

The friends-and-invites part brings friends into the same game room. In a browser it makes an **invite link**: the
game's address with the room's name (and a protected room's code), which the player shares or copies; the friend
opens it, and the game joins that room. Inside a **Discord Activity** it also reads the player's Discord friends and
opens Discord's own invite dialog, through the game's own Discord Embedded App SDK.

```ts
import { friendsAndInvites } from '@codewrx/discord-game-client/friends-and-invites';

const invites = friendsAndInvites(client);                  // in a browser
const invites = friendsAndInvites(client, { discordSdk });  // inside a Discord Activity
```

The Discord Game Client keeps no friends list of its own. Discord friends are read from Discord when the game asks, handed
to the game, and never stored, logged or sent anywhere — not to the Game Backend, not to the game server. The client
never loads the Discord SDK itself: the game passes the `DiscordSDK` instance it already made.

Invite links need the game server (`gameServerUrl`), where the rooms are; see [Multiplayer](#game-client-multiplayer).

### Invite links

A link is the page's address with two parameters added:

| Parameter | What it is |
|---|---|
| `cwxSession` | The room's session name. |
| `cwxInvite` | Only for a protected room (published as not visible): its invite code. Without it the game server refuses the join with `inviteInvalid`. |

Anything else in the address (`?level=3`, `#garage`) is kept, so the friend lands on the same page.

#### `friendsAndInvites(client).inviteLink(sessionName)`

Builds the room's invite link. Only the room's members may ask the game server for its code, so call it after
joining.

| Answer | When |
|---|---|
| `ok` with the link | The player is in the room. An open room's link has no `cwxInvite`. |
| `refused` `signInRequired` | Nobody is signed in. |
| `refused` `permissionDenied` | The player is not in that room. |
| `refused` `notConfigured` | No `gameServerUrl`, a game server without the invite route yet, or no web address (outside a browser page). |
| `refused` `invalidRequest` | The session name is empty. |
| `notSent` | The game server could not be reached in time (`offline`, `timeout`, `serverError`). |

#### `friendsAndInvites(client).shareInvite(sessionName)`

Builds the link and hands it on: to the device's share sheet when the browser has one (`navigator.share`), else to
the clipboard. Call it from the **Invite** button's click — browsers share and copy only right after the player did
something. A dismissed share sheet falls back to the clipboard.

| Answer | When |
|---|---|
| `ok` `shared` | The share sheet took the link. |
| `ok` `copied` | The link is on the clipboard: tell the player (*Invite link copied*). |
| `refused` `permissionDenied` | The browser allowed neither. Show the link from `inviteLink` for the player to copy. |
| any refusal of `inviteLink` | As above. |

#### `friendsAndInvites(client).readInviteFromAddress()`

Reads `cwxSession` and `cwxInvite` from the page's address and removes them (with `history.replaceState`, keeping
the rest of the address and the history state), so a reload or a copied address does not join again. It answers
`{ sessionName, inviteCode }` — `inviteCode` is `null` for an open room — or `null` when the address has no invite.
Call it once when the game starts, then turn the invite into join options:

```ts
const invite = await friendsAndInvites(client).readInviteFromAddress();
if (invite.status === 'ok' && invite.value !== null) {
  const join = await multiplayer(client).joinOptionsForInvite(invite.value);
  // join.value: { sessionName, sessionProperties } → runner.startGame({ sessionName, sessionProperties, … })
}
```

### Discord friends (inside an Activity)

Inside a Discord Activity the page's address is Discord's, so a link is not how friends come in: Discord's invite
dialog is. Pass the game's `DiscordSDK` instance and ask for the `relationships.read` scope when the Activity calls
`authorize` (see the example below). Outside an Activity there is no SDK, and both calls answer
`friendsNotAvailable` — show the **Invite** link button instead.

#### `friendsAndInvites(client, { discordSdk }).discordFriends()`

Reads the player's Discord friends: `{ discordId, username, displayName, avatarUrl }` for each (blocked users and
pending requests are left out). The list goes to the game and nowhere else.

| Answer | When |
|---|---|
| `ok` with the friends | Discord answered. |
| `refused` `friendsNotAvailable` | No `discordSdk`: the game is not in a Discord Activity. |
| `refused` `permissionDenied` | Discord refused: the Activity did not ask for `relationships.read`, or the player said no. |
| `notSent` `timeout` | Discord did not answer within `requestTimeoutMs`. |

`relationships.read` is a Discord scope an application may need Discord's approval to use; until Discord grants it,
the call answers `permissionDenied` and the invite dialog below still works.

#### `friendsAndInvites(client, { discordSdk }).openDiscordInviteDialog()`

Opens Discord's invite dialog over the Activity, where the player picks friends to invite. Discord sends the
invites itself; the friend joins the same Activity instance.

| Answer | When |
|---|---|
| `ok` | The dialog opened. |
| `refused` `friendsNotAvailable` | No `discordSdk`. |
| `refused` `permissionDenied` | Discord refused. |

### Reasons

| Reason | Message |
|---|---|
| `friendsNotAvailable` | *Your friends list is not available here.* (or *Discord friends are available only inside a Discord Activity.*) |
| `permissionDenied` | *You are not allowed to do that.* (or a sentence naming what was refused) |
| `signInRequired` | *Sign in to use this.* |
| `notConfigured` | *This online feature is not set up for this game.* |
| `inviteInvalid` | *That invite is no longer valid.* (from the join, when the code is wrong or the room was replaced) |

### Example: Discord Activity sign-in

Inside an Activity the game signs in with the code from the Embedded App SDK's `authorize`, maps the Game Backend's
address through Discord's proxy with `patchUrlMappings`, then reads the player's friends and opens the invite dialog.
In the Discord Developer Portal, add the URL mapping `/supabase` → `<ref>.supabase.co` that the App Builder's
**Game Services** panel lists. The player has the same account, saves and scores as in the browser.

```ts
// activity-sign-in.ts — a game running as a Discord Activity: route the Game Backend through Discord's proxy, ask Discord
// for a sign-in code, sign in with it (the same account, saves and scores as in the browser), authenticate the SDK with
// the Discord token the sign-in answers, then show the player's Discord friends and open Discord's invite dialog. The game brings its own Embedded App SDK; the Discord Game Client never
// loads it.

import { createGameClient, type ActivityPlayer, type DiscordFriend, type GameClient, type GameClientResult, type GameClientSettings } from "@codewrx/discord-game-client";
import { friendsAndInvites, type FriendsAndInvitesPart } from "@codewrx/discord-game-client/friends-and-invites";
import { signIn } from "@codewrx/discord-game-client/sign-in";

// In the game these two come from the SDK: `import { DiscordSDK, patchUrlMappings } from "@discord/embedded-app-sdk";`
// The declarations below stand in for that import, so this example compiles without the SDK installed.

/** The Embedded App SDK's client, as far as this example uses it. */
declare class DiscordSDK {
    /** @param clientId The Discord application's client ID. */
    constructor(clientId: string);
    /** Settles once Discord is ready to take commands. */
    ready(): Promise<void>;
    /** The SDK's commands. */
    commands: {
        /** Asks the player to allow the scopes; answers a one-time code. */
        authorize(args: { client_id: string; response_type: "code"; state: string; prompt: "none"; scope: string[] }): Promise<{ code: string }>;
        /** Signs the SDK in with Discord's access token, for the commands that need it (`setActivity` …). */
        authenticate(args: { access_token: string }): Promise<unknown>;
        /** The player's Discord relationships (needs `relationships.read`). */
        getRelationships(): Promise<{ relationships: unknown[] }>;
        /** Opens Discord's invite dialog over the Activity. */
        openInviteDialog(): Promise<null>;
    };
}

/** Routes requests for a host through the Activity's proxy (`/.proxy/<prefix>`). */
declare function patchUrlMappings(mappings: { prefix: string; target: string }[]): void;

/** The Discord application's client ID (public), from the Discord Developer Portal. */
const DISCORD_CLIENT_ID: string = "123456789012345678";

/** The Game Backend's Supabase project ref: the part before `.supabase.co`. */
const SUPABASE_REF: string = "abcdefghijklmnop";

/**
 * The scopes the Activity asks for: who the player is, their email for the account, and their friends. Leave out
 * `relationships.read` to skip the friends list; the invite dialog works without it.
 */
const ACTIVITY_SCOPES: string[] = ["identify", "email", "relationships.read"];

/**
 * The game's public settings. In a project, import them instead:
 * `import gameBackend from "./config/game-backend.json";` — the App Builder writes that file.
 */
const gameBackend: GameClientSettings = {
    gameId: "my-kart-racer",
    supabaseUrl: `https://${SUPABASE_REF}.supabase.co`,
    publishableKey: "sb_publishable_0123456789abcdef",
    gameServerUrl: null,
};

/** The friends list on the lobby screen. */
const friendsList: HTMLElement = document.querySelector<HTMLElement>("#friends") ?? document.createElement("ul");

/** The lobby's invite button. */
const inviteButton: HTMLButtonElement = document.querySelector<HTMLButtonElement>("#invite") ?? document.createElement("button");

/**
 * Starts the Activity: proxy first (before the client makes any request), then Discord's code, then the sign-in.
 * @returns The client and the friends part, or `null` when the sign-in failed.
 */
async function startActivity(): Promise<{ client: GameClient; invites: FriendsAndInvitesPart } | null> {
    // Inside an Activity the page may reach only Discord's proxy: the panel lists this mapping for the portal.
    patchUrlMappings([{ prefix: "/supabase", target: `${SUPABASE_REF}.supabase.co` }]);

    const discordSdk: DiscordSDK = new DiscordSDK(DISCORD_CLIENT_ID);
    await discordSdk.ready();
    const { code } = await discordSdk.commands.authorize({
        client_id: DISCORD_CLIENT_ID,
        response_type: "code",
        state: "",
        prompt: "none",
        scope: ACTIVITY_SCOPES,
    });

    const client: GameClient = createGameClient(gameBackend);
    const answer: GameClientResult<ActivityPlayer> = await signIn(client).withDiscordActivity(code);
    if (answer.status !== "ok") {
        console.warn(answer.message);
        return null;
    }
    // Discord's token, kept in this answer only: hand it to the SDK and nowhere else. `null` from an older backend kit,
    // when only the SDK commands that need `authenticate` (such as `setActivity`) are unavailable.
    if (answer.value.discordAccessToken !== null) await discordSdk.commands.authenticate({ access_token: answer.value.discordAccessToken });
    return { client, invites: friendsAndInvites(client, { discordSdk }) };
}

/**
 * Shows the player's Discord friends. The list is only drawn: nothing about it is kept or sent.
 * @param invites The friends part.
 */
async function showFriends(invites: FriendsAndInvitesPart): Promise<void> {
    const answer: GameClientResult<DiscordFriend[]> = await invites.discordFriends();
    if (answer.status !== "ok") {
        // `permissionDenied`: the player did not allow `relationships.read`; the invite button still works.
        friendsList.hidden = true;
        return;
    }
    friendsList.replaceChildren(
        ...answer.value.map((friend) => {
            const item: HTMLLIElement = document.createElement("li");
            item.textContent = friend.displayName;
            return item;
        }),
    );
}

/**
 * Signs in and fills the lobby.
 * @returns Nothing.
 */
async function openLobby(): Promise<void> {
    const activity = await startActivity();
    if (activity === null) return;
    await showFriends(activity.invites);
    inviteButton.addEventListener("click", () => void activity.invites.openDiscordInviteDialog());
}

void openLobby();
```

### Example: a lobby with invites

```ts
// lobby-with-invites.ts — a private lobby in a browser: the host makes a room nobody can find in the room list, the
// **Invite** button shares (or copies) its link, and a friend who opens the link joins the same room, with the room's
// invite code passed to the toolkit's networking. Works with any engine: the Discord Game Client never touches the scene.

import { createGameClient, type GameClient, type GameClientResult, type GameClientSettings, type SessionInvite } from "@codewrx/discord-game-client";
import { friendsAndInvites, type InviteShareOutcome } from "@codewrx/discord-game-client/friends-and-invites";
import { multiplayer, type GameServerConnection, type InviteJoinOptions } from "@codewrx/discord-game-client/multiplayer";
import { signIn } from "@codewrx/discord-game-client/sign-in";

/**
 * The part of the toolkit's networking runner this example uses. In the game it is the real runner; the Discord Game Client
 * never imports the toolkit.
 */
interface NetworkRunnerLike {
    /**
     * Connects and creates or joins a session.
     * @param args The start arguments (the toolkit's `StartGameArgs`).
     * @returns Whether the runner started.
     */
    startGame(args: {
        gameMode: number;
        sessionName: string;
        /** `false` publishes the room as not visible: it is left out of the room list and gets an invite code. */
        isVisible?: boolean;
        sessionProperties?: Record<string, string>;
        authToken: string;
        gameId: string;
        config: { serverUrl: string };
    }): Promise<{ ok: boolean; errorMessage: string | null }>;
}

/** The toolkit's `GameMode.Shared`: every player simulates what they own. */
const SHARED_GAME_MODE: number = 1;

/**
 * The game's public settings. In a project, import them instead:
 * `import gameBackend from "./config/game-backend.json";` — the App Builder writes that file.
 */
const gameBackend: GameClientSettings = {
    gameId: "my-kart-racer",
    supabaseUrl: "https://abcdefghijklmnop.supabase.co",
    publishableKey: "sb_publishable_0123456789abcdef",
    gameServerUrl: "wss://game.example.com",
};

/** The game's one client. */
const client: GameClient = createGameClient(gameBackend);

/** The lobby's status line. */
const lobbyStatus: HTMLElement = document.querySelector<HTMLElement>("#lobby-status") ?? document.createElement("p");

/** The host's button that makes a private room. */
const hostButton: HTMLButtonElement = document.querySelector<HTMLButtonElement>("#host") ?? document.createElement("button");

/** The button that invites a friend into the current room. */
const inviteButton: HTMLButtonElement = document.querySelector<HTMLButtonElement>("#invite") ?? document.createElement("button");

/** The room the player is in, or `null`. */
let currentRoom: string | null = null;

/**
 * Gives the hand-over for the game's networking, signing in first when nobody is.
 * @returns The hand-over, or `null` when the player did not sign in.
 */
async function handOver(): Promise<GameServerConnection | null> {
    let answer: GameClientResult<GameServerConnection> = await multiplayer(client).connection();
    if (answer.status === "refused" && answer.reason === "signInRequired") {
        await signIn(client).withDiscord({ mode: "popup" });
        answer = await multiplayer(client).connection();
    }
    if (answer.status !== "ok") {
        lobbyStatus.textContent = answer.message;
        return null;
    }
    return answer.value;
}

/**
 * Starts the runner in a room and tells the client which room the game is in.
 * @param runner The game's networking runner.
 * @param joinOptions The room and its session properties (an invite code, for a private room).
 * @param isVisible False when hosting a private room.
 * @returns True when the runner joined.
 */
async function enterRoom(runner: NetworkRunnerLike, joinOptions: InviteJoinOptions, isVisible: boolean): Promise<boolean> {
    const connection: GameServerConnection | null = await handOver();
    if (connection === null) return false;
    const started: { ok: boolean; errorMessage: string | null } = await runner.startGame({
        gameMode: SHARED_GAME_MODE,
        sessionName: joinOptions.sessionName,
        isVisible,
        sessionProperties: joinOptions.sessionProperties,
        authToken: connection.authToken,
        gameId: connection.gameId,
        config: { serverUrl: connection.serverUrl },
    });
    if (!started.ok) {
        // A wrong or expired invite code is refused `inviteInvalid` by the game server.
        lobbyStatus.textContent = started.errorMessage ?? "Could not join the room.";
        return false;
    }
    multiplayer(client).setCurrentSession(joinOptions.sessionName);
    currentRoom = joinOptions.sessionName;
    inviteButton.hidden = false;
    lobbyStatus.textContent = `In room ${joinOptions.sessionName}.`;
    return true;
}

/**
 * Hosts a private room with a fresh name.
 * @param runner The game's networking runner.
 * @returns Nothing.
 */
async function hostPrivateRoom(runner: NetworkRunnerLike): Promise<void> {
    const sessionName: string = `lobby-${crypto.randomUUID().slice(0, 8)}`;
    await enterRoom(runner, { sessionName, sessionProperties: {} }, false);
}

/**
 * Shares the current room's invite link, or copies it.
 * @returns Nothing.
 */
async function inviteFriend(): Promise<void> {
    if (currentRoom === null) return;
    const answer: GameClientResult<InviteShareOutcome> = await friendsAndInvites(client).shareInvite(currentRoom);
    if (answer.status !== "ok") {
        lobbyStatus.textContent = answer.message;
        return;
    }
    lobbyStatus.textContent = answer.value === "copied" ? "Invite link copied. Send it to a friend." : "Invite sent.";
}

/**
 * Joins the room of an invite link the page was opened with, after checking the room still takes players.
 * @param runner The game's networking runner.
 * @returns True when the page had an invite and the room was joined.
 */
async function joinFromInviteLink(runner: NetworkRunnerLike): Promise<boolean> {
    const inviteAnswer: GameClientResult<SessionInvite | null> = await friendsAndInvites(client).readInviteFromAddress();
    if (inviteAnswer.status !== "ok" || inviteAnswer.value === null) return false;
    const joinCheck: GameClientResult<void> = await multiplayer(client).checkJoin(inviteAnswer.value.sessionName);
    if (joinCheck.status !== "ok") {
        // `roomClosed` (the host left) or `roomFull`, with a sentence to show.
        lobbyStatus.textContent = joinCheck.message;
        return false;
    }
    const joinOptions: GameClientResult<InviteJoinOptions> = await multiplayer(client).joinOptionsForInvite(inviteAnswer.value);
    if (joinOptions.status !== "ok") return false;
    return enterRoom(runner, joinOptions.value, false);
}

/**
 * Opens the lobby: an invite link joins its room at once; otherwise the player may host.
 * @param runner The game's networking runner.
 * @returns Nothing.
 */
export async function openLobby(runner: NetworkRunnerLike): Promise<void> {
    inviteButton.hidden = true;
    hostButton.addEventListener("click", () => void hostPrivateRoom(runner));
    inviteButton.addEventListener("click", () => void inviteFriend());
    await joinFromInviteLink(runner);
}
```

<a id="game-client-recipe-lobby-with-invites"></a>

## Recipe: a lobby with invites

A private lobby lets a player host a room nobody else can find, then bring friends in with a link — or, inside a
Discord Activity, with Discord's own invite dialog. This recipe uses
[`friendsAndInvites(client)`](#game-client-friends-and-invites) for the link and
[`multiplayer(client)`](#game-client-multiplayer) for the join.

### 1. What it needs

- The game server, with the game listed in its `games` and the Game Backend's address (`gameServerUrl` in
  `src/config/game-backend.json`).
- Players signed in: only a room's members may ask for its invite link.

### 2. Host, invite, join

1. **Host**: start the room with `isVisible: false`. The game server leaves it out of the room list and gives it an
   invite code.
2. **Invite**: the **Invite** button calls `shareInvite(sessionName)` from its click. On a phone the share sheet opens
   (`shared`); on a desktop the link is copied (`copied` — say *Invite link copied*). The link is the game's address
   with `?cwxSession=<room>&cwxInvite=<code>`.
3. **Join**: when the game starts, `readInviteFromAddress()` reads the invite and removes it from the address, so a
   reload does not join again. `checkJoin` refuses a room that closed (`roomClosed`) or filled up (`roomFull`);
   `joinOptionsForInvite` turns the invite into `{ sessionName, sessionProperties: { cwxInvite } }` for
   `runner.startGame`. A wrong or old code is refused by the game server with `inviteInvalid`.
4. Call `multiplayer(client).setCurrentSession(name)` after the join and `setCurrentSession(null)` after leaving, so
   the game never joins two rooms at once (`alreadyInRoom`).

```ts
// lobby-with-invites.ts — a private lobby in a browser: the host makes a room nobody can find in the room list, the
// **Invite** button shares (or copies) its link, and a friend who opens the link joins the same room, with the room's
// invite code passed to the toolkit's networking. Works with any engine: the Discord Game Client never touches the scene.

import { createGameClient, type GameClient, type GameClientResult, type GameClientSettings, type SessionInvite } from "@codewrx/discord-game-client";
import { friendsAndInvites, type InviteShareOutcome } from "@codewrx/discord-game-client/friends-and-invites";
import { multiplayer, type GameServerConnection, type InviteJoinOptions } from "@codewrx/discord-game-client/multiplayer";
import { signIn } from "@codewrx/discord-game-client/sign-in";

/**
 * The part of the toolkit's networking runner this example uses. In the game it is the real runner; the Discord Game Client
 * never imports the toolkit.
 */
interface NetworkRunnerLike {
    /**
     * Connects and creates or joins a session.
     * @param args The start arguments (the toolkit's `StartGameArgs`).
     * @returns Whether the runner started.
     */
    startGame(args: {
        gameMode: number;
        sessionName: string;
        /** `false` publishes the room as not visible: it is left out of the room list and gets an invite code. */
        isVisible?: boolean;
        sessionProperties?: Record<string, string>;
        authToken: string;
        gameId: string;
        config: { serverUrl: string };
    }): Promise<{ ok: boolean; errorMessage: string | null }>;
}

/** The toolkit's `GameMode.Shared`: every player simulates what they own. */
const SHARED_GAME_MODE: number = 1;

/**
 * The game's public settings. In a project, import them instead:
 * `import gameBackend from "./config/game-backend.json";` — the App Builder writes that file.
 */
const gameBackend: GameClientSettings = {
    gameId: "my-kart-racer",
    supabaseUrl: "https://abcdefghijklmnop.supabase.co",
    publishableKey: "sb_publishable_0123456789abcdef",
    gameServerUrl: "wss://game.example.com",
};

/** The game's one client. */
const client: GameClient = createGameClient(gameBackend);

/** The lobby's status line. */
const lobbyStatus: HTMLElement = document.querySelector<HTMLElement>("#lobby-status") ?? document.createElement("p");

/** The host's button that makes a private room. */
const hostButton: HTMLButtonElement = document.querySelector<HTMLButtonElement>("#host") ?? document.createElement("button");

/** The button that invites a friend into the current room. */
const inviteButton: HTMLButtonElement = document.querySelector<HTMLButtonElement>("#invite") ?? document.createElement("button");

/** The room the player is in, or `null`. */
let currentRoom: string | null = null;

/**
 * Gives the hand-over for the game's networking, signing in first when nobody is.
 * @returns The hand-over, or `null` when the player did not sign in.
 */
async function handOver(): Promise<GameServerConnection | null> {
    let answer: GameClientResult<GameServerConnection> = await multiplayer(client).connection();
    if (answer.status === "refused" && answer.reason === "signInRequired") {
        await signIn(client).withDiscord({ mode: "popup" });
        answer = await multiplayer(client).connection();
    }
    if (answer.status !== "ok") {
        lobbyStatus.textContent = answer.message;
        return null;
    }
    return answer.value;
}

/**
 * Starts the runner in a room and tells the client which room the game is in.
 * @param runner The game's networking runner.
 * @param joinOptions The room and its session properties (an invite code, for a private room).
 * @param isVisible False when hosting a private room.
 * @returns True when the runner joined.
 */
async function enterRoom(runner: NetworkRunnerLike, joinOptions: InviteJoinOptions, isVisible: boolean): Promise<boolean> {
    const connection: GameServerConnection | null = await handOver();
    if (connection === null) return false;
    const started: { ok: boolean; errorMessage: string | null } = await runner.startGame({
        gameMode: SHARED_GAME_MODE,
        sessionName: joinOptions.sessionName,
        isVisible,
        sessionProperties: joinOptions.sessionProperties,
        authToken: connection.authToken,
        gameId: connection.gameId,
        config: { serverUrl: connection.serverUrl },
    });
    if (!started.ok) {
        // A wrong or expired invite code is refused `inviteInvalid` by the game server.
        lobbyStatus.textContent = started.errorMessage ?? "Could not join the room.";
        return false;
    }
    multiplayer(client).setCurrentSession(joinOptions.sessionName);
    currentRoom = joinOptions.sessionName;
    inviteButton.hidden = false;
    lobbyStatus.textContent = `In room ${joinOptions.sessionName}.`;
    return true;
}

/**
 * Hosts a private room with a fresh name.
 * @param runner The game's networking runner.
 * @returns Nothing.
 */
async function hostPrivateRoom(runner: NetworkRunnerLike): Promise<void> {
    const sessionName: string = `lobby-${crypto.randomUUID().slice(0, 8)}`;
    await enterRoom(runner, { sessionName, sessionProperties: {} }, false);
}

/**
 * Shares the current room's invite link, or copies it.
 * @returns Nothing.
 */
async function inviteFriend(): Promise<void> {
    if (currentRoom === null) return;
    const answer: GameClientResult<InviteShareOutcome> = await friendsAndInvites(client).shareInvite(currentRoom);
    if (answer.status !== "ok") {
        lobbyStatus.textContent = answer.message;
        return;
    }
    lobbyStatus.textContent = answer.value === "copied" ? "Invite link copied. Send it to a friend." : "Invite sent.";
}

/**
 * Joins the room of an invite link the page was opened with, after checking the room still takes players.
 * @param runner The game's networking runner.
 * @returns True when the page had an invite and the room was joined.
 */
async function joinFromInviteLink(runner: NetworkRunnerLike): Promise<boolean> {
    const inviteAnswer: GameClientResult<SessionInvite | null> = await friendsAndInvites(client).readInviteFromAddress();
    if (inviteAnswer.status !== "ok" || inviteAnswer.value === null) return false;
    const joinCheck: GameClientResult<void> = await multiplayer(client).checkJoin(inviteAnswer.value.sessionName);
    if (joinCheck.status !== "ok") {
        // `roomClosed` (the host left) or `roomFull`, with a sentence to show.
        lobbyStatus.textContent = joinCheck.message;
        return false;
    }
    const joinOptions: GameClientResult<InviteJoinOptions> = await multiplayer(client).joinOptionsForInvite(inviteAnswer.value);
    if (joinOptions.status !== "ok") return false;
    return enterRoom(runner, joinOptions.value, false);
}

/**
 * Opens the lobby: an invite link joins its room at once; otherwise the player may host.
 * @param runner The game's networking runner.
 * @returns Nothing.
 */
export async function openLobby(runner: NetworkRunnerLike): Promise<void> {
    inviteButton.hidden = true;
    hostButton.addEventListener("click", () => void hostPrivateRoom(runner));
    inviteButton.addEventListener("click", () => void inviteFriend());
    await joinFromInviteLink(runner);
}
```

### Inside a Discord Activity

Inside an Activity the page's address is Discord's, so invite through Discord instead: pass the game's `DiscordSDK`
instance as `friendsAndInvites(client, { discordSdk })`, show `discordFriends()` and open
`openDiscordInviteDialog()` from the **Invite** button. Without the SDK — in a browser — both answer
`friendsNotAvailable`, so one lobby works in both places: show the friends list when it answers, the link button
when it does not. Friends are never stored, logged or sent anywhere. See the Activity example on the
[Friends and invites](#game-client-friends-and-invites) page.

### Testing it

- Host in one browser and press **Invite**: the link is copied, with `cwxSession` and `cwxInvite`.
- Open the link in a second browser, signed in with another Discord account: it joins the same room, and the address
  no longer shows the invite.
- Change one letter of the code and open it: the join is refused `inviteInvalid`.
- Inside the Activity, the friends list shows and **Invite** opens Discord's dialog; in a browser no friends list
  appears.

<a id="game-client-leaderboards"></a>

## Leaderboards

The leaderboards part lists the game's boards, reads their best scores, the scores around the player's own and the
player's own, and posts the player's score to a Casual board. It works in a game and on a plain web page with no
game on it. Simple boards work from the first day, on CODEWRX Player Services; custom boards need the Game Backend's
**Leaderboards** service.

```ts
import { leaderboards } from '@codewrx/discord-game-client/leaderboards';
```

Reading needs no sign-in: anyone may see a board. Posting, and reading the player's own scores, needs a signed-in
player.

### Simple and custom boards

A board lives in one of two homes, and the same calls serve both:

| Board | Where it lives | What it is |
|---|---|---|
| Simple | CODEWRX Player Services | Ready once `enabled` is `true` in the settings file, with nothing else to set up: a game made from a starter lists one, `high-score` (*High score*); a game with no list gets the automatic `high-scores`. Always Casual, never reset, at most 5 a game. The player signs in through CODEWRX sign-in. |
| Custom | Your Game Backend | Every rule on this page: Casual or Competitive, seasons and resets, as many as you need. |

Simple boards are listed in the game's settings file as `defaultLeaderboards` (below), or made in the App Builder's
**Game Services ▸ Leaderboards** section. Custom boards are made in that section. A board ID lives in one place: the App
Builder refuses a simple board whose ID a custom board uses, and the other way round. `listBoards()` marks each board with
its `home`, and every other call finds the board's home by itself — the game never chooses. If an ID ever exists in
both, the Game Backend's board is the one the game sees. Custom boards keep working while CODEWRX cannot be reached,
and a score for a simple board posted meanwhile waits on the device.

Posting to a simple board needs a sign-in through CODEWRX, which every browser sign-in is since 3.2.0. A player
signed in inside a [Discord Activity](#game-client-sign-in) can read simple boards and
posts to custom boards only.

A simple board is a **top 10**: CODEWRX stores its ten best scores and nothing else, and no setting changes that. A
custom board, in your own Game Backend, has no such limit.

### Default leaderboards in the settings file

A game lists its simple boards in `src/config/game-backend.json`, and the App Builder makes them on CODEWRX Player
Services by itself: when the project opens, when the list changes, and before the game is published. No Game
Backend, no Supabase, no panel:

```json
"defaultLeaderboards": [
  { "boardId": "arcade-high", "name": "Arcade" },
  { "boardId": "rush-high", "name": "Level Rush" },
  { "boardId": "fastest-clear", "name": "Fastest clear", "sortOrder": "low", "scoreFormat": "time", "minimumScore": 1000 }
]
```

| Field | What it is |
|---|---|
| `boardId` | Required. Lowercase letters and digits joined by single dashes, at most 64 characters. The game posts and reads by it. |
| `name` | Required. The name players see, 1 to 100 characters. |
| `sortOrder` | `"high"` (default): a bigger score ranks first. `"low"`: a smaller one does (times, strokes). |
| `scoreFormat` | `"number"` (default) or `"time"` (milliseconds). |
| `keep` | Which score stands for a player: `"best"` (default) or `"latest"`. `"total"` is for custom boards only: a simple board stores its top 10, so it cannot add up a total. |
| `minimumScore`, `maximumScore` | The lowest and highest score the board takes. Missing or `null`: no limit. |

The rules of the list:

- **At most five.** A longer list is refused whole. Competitive boards, seasons, resets and more than five boards
  are custom boards, in a Game Backend. An entry with `"kind": "competitive"` or a `reset` is refused and says so.
- **The starters list `high-score`.** A game made from a starter ships `[{ "boardId": "high-score", "name": "High score" }]`: set `"enabled": true` (the starters ship it `false`), post to `high-score` and it works, or replace it with your own boards.
- **`high-scores` makes room.** Every new game also gets the automatic `high-scores`. When the list does not name it and it has
  no scores, it is archived, so five listed boards fit. List it to keep it.
- **Taking a board out of the list deletes nothing.** Archive it in **Game Services ▸ Leaderboards** when it should go;
  archiving a simple board deletes its scores.
- **Scores keep their meaning.** A board's rules (`sortOrder`, `scoreFormat`, `keep`, the limits) change only while
  it has no scores. Once it has some, a different rule in the list is reported in **Game Services ▸ Leaderboards** and the
  board keeps its rules; give the board a new ID instead. A new `name` always applies.
- **One bad entry blocks nothing.** Each refused entry is reported by its ID, and the others are made.
- **A missing or empty list changes nothing**: the game keeps the boards it has.

A board made or edited in **Game Services ▸ Leaderboards** is written into the list when the file has one, and a listed
board archived there is taken out, so the file and the boards agree.

The boards live on the App Builder that opened the project: a local App Builder keeps its own. Open the project on
codewrx.ai, or publish it from there, and the same list makes the same boards there.

### Import custom boards from a file

A game with many custom boards does not need them typed in one by one. In **Game Services ▸ Leaderboards**, under your
Game Backend's boards, press **Import boards** and choose a JSON file:

```json
[
  { "boardId": "fastest-lap", "name": "Fastest lap", "sortOrder": "low", "scoreFormat": "time" },
  { "boardId": "race-wins", "name": "Race wins", "keep": "total" },
  { "boardId": "ranked-race", "name": "Ranked race", "reset": "monthly", "kind": "competitive" }
]
```

`boardId` and `name` are required. The other settings are `sortOrder`, `scoreFormat`, `keep`, `minimumScore`,
`maximumScore`, `reset` and `kind`, with the values under [A board](#a-board); a missing one has the default of the
**New board** form (`high`, `number`, `best`, no limits, `never`, `casual`).

- **You see it first.** The panel lists the new boards and any it cannot make, with the reason. Nothing is made until you press **Create**.
- **Boards you already have are left as they are**, with their scores, so you can add boards to the file and import it again.
- **A field it does not know is refused**, so a misspelled setting never makes a board with the wrong rules.
- **At most 200 boards** a file.

### Casual and Competitive boards

Each custom board, set up in the App Builder's **Game Services** panel, is one of two kinds (a simple board is always
`casual`):

| Kind | Who posts | Use it for |
|---|---|---|
| `casual` | The game, with `post`. | Lap times, high scores, anything the player's own device can report. |
| `competitive` | Only the game server, which confirms that the player was in the match. | Ranked matches, prizes, anything worth cheating for. |

The client never posts to a Competitive board: `post` is refused `competitiveBoard` (*This board only takes scores
the game server confirms.*). The game server sends those scores to the Game Backend itself.

#### Competitive boards: send the match result to your game server

After a match, the game (or the room's code on the server) sends each player's result to the game server, which checks
that the player was in that match and passes the score on to the Game Backend. The game's entry on the game server
needs a score key, which the **Game Services** panel's Leaderboards section gives you.

```ts
const response = await fetch(`${gameServerUrl}/game-server/scores/confirm`, {
  method: 'POST',
  headers: { 'content-type': 'application/json', authorization: `Bearer ${await client.accessToken()}` },
  body: JSON.stringify({ gameId: 'my-kart-racer', sessionName: 'race-12', boardId: 'ranked-race', score: 61250 }),
});
```

The body is `{ gameId, sessionName, boardId, score, metadata? }`, with the player's own access token.

| Answer | When |
|---|---|
| 202 `{ ok: true, queued: true }` | Accepted. The score waits on the game server until the Game Backend takes it, and counts once however often it is sent. |
| 403 `notInMatch` | The player did not join that session of the game in the last 24 hours. |
| 409 `noScoreKey` | The game server has no score key for this game. |
| 401 `signInRequired` | No valid access token for this game's backend. |

A dedicated server can report results itself, without a player's token — see "Checked scores" in the game server's
README.

### A board

| Field | What it is |
|---|---|
| `boardId` | The board's ID: lowercase letters and digits joined by single dashes (`lap-time`). |
| `name` | The name to show. |
| `sortOrder` | `high`: a greater score ranks first; `low`: a smaller one does (a lap time). |
| `scoreFormat` | `number`, or `time` for a score in milliseconds to show as a time. |
| `kind` | `casual` or `competitive`. |
| `season` | The current season's number. A board that resets `daily`, `weekly` or `monthly` starts a new season by itself. |
| `keep` | Which of a player's scores counts: their `best`, their `latest`, or the `total` of all of them. |
| `reset` | When a new season starts: `never`, `daily`, `weekly`, `monthly`, or `manual` (from the panel). |
| `minimumScore`, `maximumScore` | The range the board takes, or `null` for no limit. |
| `home` | Where the board lives: `backend` (a custom board in your Game Backend) or `codewrx` (a simple board on CODEWRX Player Services). Present when the game's settings name `playerServices`; a game with only a Game Backend gets no `home`, which means `backend`. |

A score entry is `{ rank, playerId, displayName, avatarUrl, score, achievedAt }`. Ties share a rank.

### `leaderboards(client).listBoards()`

Lists the boards the game shows, by name. Boards the developer hid are left out; finished (archived) ones are left out
of the list but stay readable by ID. A game with both homes gets the Game Backend's boards first, then the simple
boards; the list is answered when at least one of the two homes could be read.

### `leaderboards(client).post(boardId, score, metadata?)`

Posts the signed-in player's score to a Casual board and answers `{ rank, queued }`. `metadata` is an optional small
JSON object (at most 2 KB) kept with the score, such as the kart the player drove. The board's `keep` rule decides
whether the score replaces the player's last one, beats it, or adds to it.

| Answer | When |
|---|---|
| `ok` `{ rank, queued: false }` | The score was posted. `rank` is the player's rank now (`null` when the score did not make a simple board's top 10, or while the developer has hidden the player). |
| `ok` `{ rank: null, queued: true }` | The score could not be sent (offline, no answer in time). It is kept on this device and sent later. |
| `refused` `competitiveBoard` | The board is Competitive: only the game server posts to it. |
| `refused` `scoreOutOfRange` | The score is outside the board's `minimumScore` – `maximumScore`. |
| `refused` `limitReached` | The metadata is over 2 KB. |
| `refused` `rateLimited` | More than 30 posts in a minute. |
| `refused` `notFound` | No such board, or it is archived. |
| `refused` `signInRequired` | Nobody is signed in — for a simple board, nobody is signed in through CODEWRX sign-in. Nothing is kept. |
| `refused` `invalidRequest` | A bad board ID, a score that is not a finite number, or metadata that is not a plain object. Nothing is sent. |

#### Scores kept while offline

A Casual score that cannot be sent is kept in the browser's storage (at most `MAXIMUM_PENDING_SCORES`, 50, per game;
past it the oldest is dropped) for the player who posted it, whichever home its board lives in. They are sent, oldest
first, each to its board's home:

- when the game calls `flushPendingScores()` — for example on the browser's `online` event;
- at the player's next sign-in, by itself.

A kept score is only ever sent for the player who posted it. Purchases are never kept this way.

### `leaderboards(client).flushPendingScores()`

Sends the signed-in player's kept scores, oldest first, and answers how many were sent.

| Answer | When |
|---|---|
| `ok` with a count | Every kept score was sent, or dropped because the board refused it (out of range, archived, Competitive). `0` when none were kept. |
| `ok` with a count, some left | Some were sent, then a home could not be reached; its scores wait for next time. One home being unreachable never holds back the other's scores. |
| `notSent`, or `refused` `backendOffline` / `rateLimited` / `signInRequired` | Nothing could be sent now; every kept score stays. |

### `leaderboards(client).top(boardId, options?)`

Reads a board's best scores, best first. `options.limit` is how many (1 to 100, default 10; a simple board has 10 at most); `options.season` reads an
earlier season by number. No sign-in needed.

### `leaderboards(client).aroundMe(boardId, options?)`

Reads the scores just above and below the signed-in player's own on the current season, with the player's own among
them: `options.window` above and below (1 to 25, default 5). Empty when the player has no score there; refused
`signInRequired` for a visitor.

### `leaderboards(client).mine(boardId)`

Reads the signed-in player's own score on the current season, or `null` when they have none there.

### Answers every call shares

| Answer | When |
|---|---|
| `refused` `notFound` | No such board, or the developer hid it. |
| `refused` `backendOffline` | The developer paused the game's online services. |
| `refused` `notConfigured` | The client has neither CODEWRX Player Services nor Game Backend settings, or the backend has no leaderboards. |
| `refused` `notAllowedToPlay`, `notOnInviteList` | Posting only: the game's play mode does not let this player in (see [Access](#game-client-access)). |
| `notSent` | The board's home could not be reached in time (`offline`, `timeout`, `serverError`). |

### Reasons

| Reason | Message |
|---|---|
| `competitiveBoard` | *This board only takes scores the game server confirms.* |
| `scoreOutOfRange` | *That score is outside what this leaderboard accepts.* |
| `rateLimited` | *Too many requests. Wait a moment and try again.* |
| `limitReached` | *That is more than this game allows.* |
| `notFound` | *That could not be found.* |
| `signInRequired` | *Sign in to use this.* |

### Example

An end-of-race screen — the [Leaderboard screen recipe](#game-client-recipe-leaderboard-screen) explains it:

```ts
// leaderboard-screen.ts — a game's end-of-race leaderboard screen: post the lap time to a Casual board, then show the top
// ten, the scores around the player's own and their best. A time posted while offline is kept on the device and sent
// when the game is back online. A Competitive board is only read: the game server posts its scores.

import { createGameClient, type BoardView, type GameClient, type GameClientResult, type ScoreEntry } from "@codewrx/discord-game-client";
import { leaderboards, type PostedScore } from "@codewrx/discord-game-client/leaderboards";
import { signIn } from "@codewrx/discord-game-client/sign-in";

/** The Casual board the game posts lap times to. */
const LAP_TIME_BOARD: string = "lap-time";

/** How many of the best times the screen shows. */
const TOP_SCORE_COUNT: number = 10;

/** How many times above and below the player's own the screen shows. */
const AROUND_ME_WINDOW: number = 3;

/** Milliseconds in one second: lap times are posted in milliseconds and shown in seconds. */
const MILLISECONDS_PER_SECOND: number = 1000;

/** The game's one client, made from its public settings (`src/config/game-backend.json`). */
const client: GameClient = createGameClient({
    gameId: "my-kart-racer",
    supabaseUrl: "https://abcdefghijklmnop.supabase.co",
    publishableKey: "sb_publishable_0123456789abcdef",
});

/** The screen's status line. */
const statusLine: HTMLElement = document.querySelector<HTMLElement>("#board-status") ?? document.createElement("p");

/** The list of the best times. */
const topList: HTMLElement = document.querySelector<HTMLElement>("#top") ?? document.createElement("ol");

/** The list of the times around the player's own. */
const aroundList: HTMLElement = document.querySelector<HTMLElement>("#around-me") ?? document.createElement("ol");

/**
 * Fills a list with score entries; the player's own entry is marked.
 * @param list The list element.
 * @param entries The entries.
 */
function fillList(list: HTMLElement, entries: ScoreEntry[]): void {
    list.replaceChildren(
        ...entries.map((entry) => {
            const item: HTMLLIElement = document.createElement("li");
            item.textContent = `#${entry.rank} ${entry.displayName} — ${(entry.score / MILLISECONDS_PER_SECOND).toFixed(3)} s`;
            item.classList.toggle("is-me", entry.playerId === client.player?.playerId);
            return item;
        }),
    );
}

/**
 * Posts a finished lap's time and tells the player where it put them.
 * @param lapTimeMs The lap time, in milliseconds.
 * @returns Nothing.
 */
async function postLapTime(lapTimeMs: number): Promise<void> {
    if (client.player === null) {
        statusLine.textContent = "Sign in to put your time on the leaderboard.";
        return;
    }
    const answer: GameClientResult<PostedScore> = await leaderboards(client).post(LAP_TIME_BOARD, lapTimeMs, { kart: "red" });
    if (answer.status !== "ok") {
        // `scoreOutOfRange`, `rateLimited`, `backendOffline` … with a sentence to show.
        statusLine.textContent = answer.message;
        return;
    }
    if (answer.value.queued) {
        statusLine.textContent = "You are offline. Your time is saved and will be sent when you are back online.";
        return;
    }
    statusLine.textContent = answer.value.rank === null ? "Time posted." : `You are #${answer.value.rank}!`;
}

/**
 * Shows the board: the best times, the times around the player's, and the player's best.
 * @returns Nothing.
 */
async function showBoard(): Promise<void> {
    const topAnswer: GameClientResult<ScoreEntry[]> = await leaderboards(client).top(LAP_TIME_BOARD, { limit: TOP_SCORE_COUNT });
    if (topAnswer.status === "ok") fillList(topList, topAnswer.value);
    if (client.player === null) return;
    const aroundAnswer: GameClientResult<ScoreEntry[]> = await leaderboards(client).aroundMe(LAP_TIME_BOARD, {
        window: AROUND_ME_WINDOW,
    });
    if (aroundAnswer.status === "ok") fillList(aroundList, aroundAnswer.value);
}

/**
 * Lists the competitive boards, which the game only reads.
 * @returns The names of the boards only the game server posts to.
 */
async function competitiveBoardNames(): Promise<string[]> {
    const answer: GameClientResult<BoardView[]> = await leaderboards(client).listBoards();
    if (answer.status !== "ok") return [];
    return answer.value.filter((board) => board.kind === "competitive").map((board) => board.name);
}

/**
 * Runs the end-of-race screen.
 * @param lapTimeMs The lap time, in milliseconds.
 * @returns Nothing.
 */
export async function showRaceResult(lapTimeMs: number): Promise<void> {
    await postLapTime(lapTimeMs);
    await showBoard();
}

// Back online: send the times kept while offline, then draw the board again.
window.addEventListener("online", () => {
    void leaderboards(client)
        .flushPendingScores()
        .then(() => showBoard());
});

/** The screen's sign-in button. */
document.querySelector<HTMLButtonElement>("#sign-in")?.addEventListener("click", () => void signIn(client).withDiscord());

void competitiveBoardNames().then((names) => {
    if (names.length > 0) statusLine.title = `Ranked by the game server: ${names.join(", ")}`;
});
```

<a id="game-client-recipe-leaderboard-screen"></a>

## Recipe: a leaderboard screen

An end-of-race screen that posts the player's lap time, then shows the best times, the times around the player's own
and where the player stands — and keeps a time posted while offline until it can be sent. It uses
[`leaderboards(client)`](#game-client-leaderboards).

### 1. Make the board in the App Builder

1. Open the project, choose **Game Services** in the ⋯ project menu and set up the Game Backend if it is not set up yet. **Leaderboards** is one
   of its services.
2. In **Leaderboards**, add a board: ID `lap-time`, sort **Low** (a smaller time is better), format **Time**, keep
   **Best**, reset **Weekly**, kind **Casual**, and a range that rules out impossible times (a minimum lap of 20 s,
   20000). A score outside the range is refused `scoreOutOfRange`.
3. Pick **Competitive** instead for a board worth cheating for: the game then only reads it, and the game server posts
   the scores of matches it saw. After a match, send each result to the game server's `/game-server/scores/confirm`
   with the player's access token (see
   [Competitive boards](#game-client-leaderboards)); `post` on
   that board is refused `competitiveBoard`.

### 2. Post, then show

- **Post** the lap time in milliseconds with `post('lap-time', lapTimeMs)`. `ok` gives the player's new rank; a
  `queued` answer means the player is offline and the time is kept on the device — say so, it is not lost.
- **Show** `top('lap-time', { limit: 10 })` for everyone, and for a signed-in player `aroundMe('lap-time')` (the
  times just above and below their own) or `mine('lap-time')`.
- **Back online**: call `flushPendingScores()` on the browser's `online` event. The next sign-in sends kept times too.

```ts
// leaderboard-screen.ts — a game's end-of-race leaderboard screen: post the lap time to a Casual board, then show the top
// ten, the scores around the player's own and their best. A time posted while offline is kept on the device and sent
// when the game is back online. A Competitive board is only read: the game server posts its scores.

import { createGameClient, type BoardView, type GameClient, type GameClientResult, type ScoreEntry } from "@codewrx/discord-game-client";
import { leaderboards, type PostedScore } from "@codewrx/discord-game-client/leaderboards";
import { signIn } from "@codewrx/discord-game-client/sign-in";

/** The Casual board the game posts lap times to. */
const LAP_TIME_BOARD: string = "lap-time";

/** How many of the best times the screen shows. */
const TOP_SCORE_COUNT: number = 10;

/** How many times above and below the player's own the screen shows. */
const AROUND_ME_WINDOW: number = 3;

/** Milliseconds in one second: lap times are posted in milliseconds and shown in seconds. */
const MILLISECONDS_PER_SECOND: number = 1000;

/** The game's one client, made from its public settings (`src/config/game-backend.json`). */
const client: GameClient = createGameClient({
    gameId: "my-kart-racer",
    supabaseUrl: "https://abcdefghijklmnop.supabase.co",
    publishableKey: "sb_publishable_0123456789abcdef",
});

/** The screen's status line. */
const statusLine: HTMLElement = document.querySelector<HTMLElement>("#board-status") ?? document.createElement("p");

/** The list of the best times. */
const topList: HTMLElement = document.querySelector<HTMLElement>("#top") ?? document.createElement("ol");

/** The list of the times around the player's own. */
const aroundList: HTMLElement = document.querySelector<HTMLElement>("#around-me") ?? document.createElement("ol");

/**
 * Fills a list with score entries; the player's own entry is marked.
 * @param list The list element.
 * @param entries The entries.
 */
function fillList(list: HTMLElement, entries: ScoreEntry[]): void {
    list.replaceChildren(
        ...entries.map((entry) => {
            const item: HTMLLIElement = document.createElement("li");
            item.textContent = `#${entry.rank} ${entry.displayName} — ${(entry.score / MILLISECONDS_PER_SECOND).toFixed(3)} s`;
            item.classList.toggle("is-me", entry.playerId === client.player?.playerId);
            return item;
        }),
    );
}

/**
 * Posts a finished lap's time and tells the player where it put them.
 * @param lapTimeMs The lap time, in milliseconds.
 * @returns Nothing.
 */
async function postLapTime(lapTimeMs: number): Promise<void> {
    if (client.player === null) {
        statusLine.textContent = "Sign in to put your time on the leaderboard.";
        return;
    }
    const answer: GameClientResult<PostedScore> = await leaderboards(client).post(LAP_TIME_BOARD, lapTimeMs, { kart: "red" });
    if (answer.status !== "ok") {
        // `scoreOutOfRange`, `rateLimited`, `backendOffline` … with a sentence to show.
        statusLine.textContent = answer.message;
        return;
    }
    if (answer.value.queued) {
        statusLine.textContent = "You are offline. Your time is saved and will be sent when you are back online.";
        return;
    }
    statusLine.textContent = answer.value.rank === null ? "Time posted." : `You are #${answer.value.rank}!`;
}

/**
 * Shows the board: the best times, the times around the player's, and the player's best.
 * @returns Nothing.
 */
async function showBoard(): Promise<void> {
    const topAnswer: GameClientResult<ScoreEntry[]> = await leaderboards(client).top(LAP_TIME_BOARD, { limit: TOP_SCORE_COUNT });
    if (topAnswer.status === "ok") fillList(topList, topAnswer.value);
    if (client.player === null) return;
    const aroundAnswer: GameClientResult<ScoreEntry[]> = await leaderboards(client).aroundMe(LAP_TIME_BOARD, {
        window: AROUND_ME_WINDOW,
    });
    if (aroundAnswer.status === "ok") fillList(aroundList, aroundAnswer.value);
}

/**
 * Lists the competitive boards, which the game only reads.
 * @returns The names of the boards only the game server posts to.
 */
async function competitiveBoardNames(): Promise<string[]> {
    const answer: GameClientResult<BoardView[]> = await leaderboards(client).listBoards();
    if (answer.status !== "ok") return [];
    return answer.value.filter((board) => board.kind === "competitive").map((board) => board.name);
}

/**
 * Runs the end-of-race screen.
 * @param lapTimeMs The lap time, in milliseconds.
 * @returns Nothing.
 */
export async function showRaceResult(lapTimeMs: number): Promise<void> {
    await postLapTime(lapTimeMs);
    await showBoard();
}

// Back online: send the times kept while offline, then draw the board again.
window.addEventListener("online", () => {
    void leaderboards(client)
        .flushPendingScores()
        .then(() => showBoard());
});

/** The screen's sign-in button. */
document.querySelector<HTMLButtonElement>("#sign-in")?.addEventListener("click", () => void signIn(client).withDiscord());

void competitiveBoardNames().then((names) => {
    if (names.length > 0) statusLine.title = `Ranked by the game server: ${names.join(", ")}`;
});
```

### Testing it

- Finish a race signed in: the time appears in the top list and around the player's own.
- Turn the network off in the browser's DevTools, finish a race: the screen says the time is saved. Turn it back
  on: the `online` event sends it, and the board shows it.
- Post to a Competitive board from the game: it is refused `competitiveBoard`, and nothing is kept.

<a id="game-client-recipe-web-page-without-a-game"></a>

## Recipe: a leaderboard page without a game

The game's website can show its leaderboards on an ordinary web page — the home page, a news post, a tournament page —
without loading the game. The page imports only the client and the leaderboards part, so it carries no multiplayer,
voice, shop or engine code: a small, fast page.

```ts
import { createGameClient } from '@codewrx/discord-game-client';
import { leaderboards } from '@codewrx/discord-game-client/leaderboards';
```

Without a bundler, the script-tag build works too (`CodewrxGameClient.createGameClient`,
`CodewrxGameClient.leaderboards`), but it carries every part.

### How the page works

- **Same settings as the game.** Create the client from the game's `src/config/game-backend.json` (the game ID,
  Supabase address and publishable key — all public). `gameServerUrl` is not needed.
- **No sign-in needed to read.** `listBoards()` and `top()` work for every visitor. On the game's own site the page
  shares the game's sign-in, so a player who signed in to play also sees `mine()`.
- **Drawn on events, not in a loop.** A page is not a game: draw when it opens, when the visitor picks a board, when
  the `signedIn` / `signedOut` events fire, and when the tab becomes visible again. No `requestAnimationFrame`, no
  timer.

```ts
// leaderboard-page.ts — a web page with no game on it: the game's leaderboards on its website. It imports only the
// client and the leaderboards part, so the page carries no multiplayer, voice, shop or engine code, and it draws only
// when something happens (the page opens, the player picks a board, signs in elsewhere on the site, or comes back to
// the tab) — there is no frame loop.

import { createGameClient, type BoardView, type GameClient, type GameClientResult, type ScoreEntry } from "@codewrx/discord-game-client";
import { leaderboards } from "@codewrx/discord-game-client/leaderboards";

/** How many of a board's best scores the page shows. */
const TOP_SCORE_COUNT: number = 20;

/** Milliseconds in one second, for boards whose scores are times. */
const MILLISECONDS_PER_SECOND: number = 1000;

/** Seconds in one minute. */
const SECONDS_PER_MINUTE: number = 60;

/**
 * The game's one client, made from the same public settings as the game (`src/config/game-backend.json`). On the
 * game's own site it shares the game's sign-in, so a player who signed in to play sees their own score here too.
 */
const client: GameClient = createGameClient({
    gameId: "my-kart-racer",
    supabaseUrl: "https://abcdefghijklmnop.supabase.co",
    publishableKey: "sb_publishable_0123456789abcdef",
});

/** The board picker. */
const boardPicker: HTMLSelectElement = document.querySelector<HTMLSelectElement>("#board") ?? document.createElement("select");

/** The table body of the scores. */
const scoreRows: HTMLElement = document.querySelector<HTMLElement>("#scores") ?? document.createElement("tbody");

/** The line with the signed-in player's own score. */
const myScoreLine: HTMLElement = document.querySelector<HTMLElement>("#my-score") ?? document.createElement("p");

/** The boards the game shows, by ID. */
const boardsById: Map<string, BoardView> = new Map();

/**
 * Writes a score as the board shows it: a time (`1:01.250`) or a number.
 * @param score The score.
 * @param board The board it is on.
 * @returns The score as text.
 */
function formatScore(score: number, board: BoardView): string {
    if (board.scoreFormat !== "time") return score.toLocaleString();
    const totalSeconds: number = score / MILLISECONDS_PER_SECOND;
    const minutes: number = Math.floor(totalSeconds / SECONDS_PER_MINUTE);
    const seconds: string = (totalSeconds % SECONDS_PER_MINUTE).toFixed(3).padStart(6, "0");
    return `${minutes}:${seconds}`;
}

/**
 * Fills the board picker with the game's boards.
 * @returns Nothing.
 */
async function loadBoards(): Promise<void> {
    const answer: GameClientResult<BoardView[]> = await leaderboards(client).listBoards();
    if (answer.status !== "ok") {
        myScoreLine.textContent = answer.message;
        return;
    }
    boardsById.clear();
    boardPicker.replaceChildren(
        ...answer.value.map((board) => {
            boardsById.set(board.boardId, board);
            return new Option(board.name, board.boardId);
        }),
    );
}

/**
 * Draws the picked board: its best scores, and the player's own when someone is signed in.
 * @returns Nothing.
 */
async function showPickedBoard(): Promise<void> {
    const board: BoardView | undefined = boardsById.get(boardPicker.value);
    if (board === undefined) return;
    const topAnswer: GameClientResult<ScoreEntry[]> = await leaderboards(client).top(board.boardId, { limit: TOP_SCORE_COUNT });
    scoreRows.replaceChildren();
    if (topAnswer.status === "ok") {
        for (const entry of topAnswer.value) {
            const row: HTMLTableRowElement = document.createElement("tr");
            for (const cellText of [String(entry.rank), entry.displayName, formatScore(entry.score, board)]) {
                row.insertCell().textContent = cellText;
            }
            scoreRows.append(row);
        }
    }
    await showMyScore(board);
}

/**
 * Shows the signed-in player's own score on a board; a visitor who is not signed in sees nothing.
 * @param board The board.
 * @returns Nothing.
 */
async function showMyScore(board: BoardView): Promise<void> {
    myScoreLine.textContent = "";
    if (client.player === null) return;
    const answer: GameClientResult<ScoreEntry | null> = await leaderboards(client).mine(board.boardId);
    if (answer.status !== "ok") return;
    myScoreLine.textContent =
        answer.value === null
            ? "You have no score on this board yet."
            : `You are #${answer.value.rank} with ${formatScore(answer.value.score, board)}.`;
}

boardPicker.addEventListener("change", () => void showPickedBoard());
client.on("signedIn", () => void showPickedBoard());
client.on("signedOut", () => void showPickedBoard());
document.addEventListener("visibilitychange", () => {
    if (document.visibilityState === "visible") void showPickedBoard();
});

void loadBoards().then(showPickedBoard);
```

### Testing it

- Open the page signed out: the boards and their best scores show.
- Sign in to the game in another tab on the same site, then come back: the page shows your own score.
- Build the page and look at its size: it contains only the client, the leaderboards part and supabase-js.

<a id="game-client-shop"></a>

## Shop

The shop part lists the game's products, opens Xsolla's Pay Station so the player can buy one, and reads what the
player owns. It needs the Game Backend's **Shop** service, set up with your own Xsolla account in the App Builder's
**Game Services** panel.

```ts
import { shop } from '@codewrx/discord-game-client/shop';
```

Listing products needs no sign-in. Buying and reading what the player owns need a signed-in player who may play the
game (see [Access](#game-client-access)).

### How a purchase works

1. The player presses Buy. `buy(productId)` asks the Game Backend to start a checkout; it answers with the address of
   Xsolla's Pay Station for this purchase.
2. The Pay Station opens over the game (`overlay`, the default) or in a window (`popup`). The player pays there.
3. Xsolla sends its paid message to the Game Backend, which checks it and grants what the product contains.
4. The grant reaches the game within seconds through Supabase Realtime: the client sends `purchased` and
   `entitlementsChanged`. No reload, no polling.

**The game never grants anything itself.** No call of the client can give the player a product: only Xsolla's paid
message does, in the Game Backend. What the Pay Station reports when it closes (`success`, `error`, `closed`) is only
a hint for what to say — unlock the product on `purchased`, never on `success`. A purchase is never kept on the device
and never retried by itself.

No Xsolla script is loaded: the Pay Station is Xsolla's own page, in a frame or a window.

### A product

| Field | What it is |
|---|---|
| `productId` | The product's ID: letters, digits, `_`, `.` and `-`, at most 64 characters (`gold-kart`). |
| `name`, `description` | What the shop shows. |
| `pictureUrl` | The product's picture, or `null`. |
| `kind` | `item` (bought once or in a quantity), `bundle` (several items), `currency` (virtual currency), `currency_pack` (an amount of currency), or `subscription`. |
| `prices` | `{ currency, amount }` rows, e.g. `{ currency: 'USD', amount: '1.99' }`. The amount is text, as Xsolla gives it. |
| `isForSale` | `false` for a product taken off sale: show it as owned or hide it, but `buy` is refused `notForSale`. |

What the player owns is `{ items: [{ productId, quantity }], subscriptions: [{ productId, isActive, activeUntil }] }`.
A bundle or a currency pack is never listed as owned itself: what it contains is. Refunded purchases are taken back.

### `shop(client).listProducts()`

Lists the game's products by name, with their prices. Products taken off sale stay in the list with `isForSale: false`.

### `shop(client).buy(productId, options?)`

Starts a purchase and opens the Pay Station; answers `{ outcome }` once it closes. Call it from the player's click.

| Option | What it does |
|---|---|
| `mode: 'overlay'` | The default. A dimmed layer over the game holds the Pay Station, with a close button; Escape closes it too. No pop-up blocker can stop it. |
| `mode: 'popup'` | A separate window. The client opens it at once, inside the player's click, then sends it to the Pay Station when the checkout answers. |
| `quantity` | How many, 1 to 100. Default 1. A subscription is always 1. |

| Answer | When |
|---|---|
| `ok` `{ outcome: 'success' }` | The Pay Station reported a payment. The product arrives with `purchased` — usually before this answer. |
| `ok` `{ outcome: 'error' }` | The Pay Station reported a failed payment. |
| `ok` `{ outcome: 'closed' }` | The player closed the Pay Station; it reported nothing. A slow payment can still arrive later with `purchased`. |
| `refused` `unavailableInActivity` | The game runs inside a Discord Activity, where the Pay Station cannot open. Nothing opens. |
| `refused` `popupBlocked` | `popup` mode, and the browser blocked the window. Nothing was started. |
| `refused` `productUnknown` | No such product in this game's shop. |
| `refused` `notForSale` | The product is off sale. |
| `refused` `signInRequired` | Nobody is signed in. |
| `refused` `invalidRequest` | A bad product ID or quantity. Nothing is sent. |
| `refused` `notConfigured` | The shop has no Xsolla keys yet, or Xsolla refused the game's API key (the panel's Shop status says which). |
| `refused` `backendOffline` | The developer's online services are offline. |
| `notSent` `serverError` | The Game Backend could not reach Xsolla, or failed. Try again later. |

### `shop(client).owned()`

Reads everything the signed-in player owns in this game. Works inside a Discord Activity too, so a player who bought
on the web keeps what they bought when they play in Discord.

### `shop(client).isOwned(productId)`

`true` for an item with a quantity above zero, or an active subscription. It reads the backend each time: for a whole
shop screen, read `owned()` once and check it yourself.

### `shop(client).isSubscribed(productId)`

`true` while the player's subscription to the product is active and its paid period is not over.

### Events

| Event | When |
|---|---|
| `purchased` `{ productId }` | The Game Backend granted the player a product: a purchase was paid, or you granted it by hand in the panel. |
| `entitlementsChanged` | Anything the player owns in this game changed: a grant, a refund, a subscription renewed or ended. Read `owned()` again. |

The client follows the signed-in player's grants from the first `shop(client)` call; it starts again at every sign-in
and stops at sign-out. Create the shop part early (for example when the game starts) so a purchase made on another
device also shows.

### Test purchases

Until you turn on real payments in the panel, every purchase is a test: the Pay Station is Xsolla's sandbox and takes
only test cards. Test purchases are granted like real ones, so you can try the whole flow. Once real payments are on,
a test purchase grants nothing, and what was bought in tests no longer counts as owned. See
[Testing purchases](#game-client-testing-purchases) and the [go-live checklist](#game-client-go-live-checklist).

### Reasons

| Reason | Message |
|---|---|
| `unavailableInActivity` | *This is not available inside a Discord Activity.* |
| `popupBlocked` | *The browser blocked the window. Allow pop-ups for this page and try again.* |
| `productUnknown` | *That product is not in this game's shop.* |
| `notForSale` | *That product is not for sale right now.* |
| `signInRequired` | *Sign in to use this.* |
| `backendOffline` | *Online features are unavailable right now.* |

### Example

A shop screen — the [Shop screen recipe](#game-client-recipe-shop-screen) explains it:

```ts
// shop-screen.ts — a game's shop screen: list the products with their prices, mark what the player owns, buy on Xsolla's
// Pay Station over the game, and unlock a purchase the moment the Game Backend grants it, without a reload. The Pay
// Station's outcome is only a hint; the `purchased` event is the purchase.

import { createGameClient, type GameClient, type GameClientResult, type Ownership, type ProductView } from "@codewrx/discord-game-client";
import { shop, type PurchaseResult } from "@codewrx/discord-game-client/shop";
import { signIn } from "@codewrx/discord-game-client/sign-in";

/** The game's one client, made from its public settings (`src/config/game-backend.json`). */
const client: GameClient = createGameClient({
    gameId: "my-kart-racer",
    supabaseUrl: "https://abcdefghijklmnop.supabase.co",
    publishableKey: "sb_publishable_0123456789abcdef",
});

/** The screen's status line. */
const statusLine: HTMLElement = document.querySelector<HTMLElement>("#shop-status") ?? document.createElement("p");

/** The list the products are drawn into. */
const productList: HTMLElement = document.querySelector<HTMLElement>("#products") ?? document.createElement("ul");

/**
 * Writes a product's first price as text, e.g. `1.99 USD`.
 * @param product The product.
 * @returns The price, or an empty text for a product without one.
 */
function priceText(product: ProductView): string {
    const firstPrice: ProductView["prices"][number] | undefined = product.prices[0];
    return firstPrice === undefined ? "" : `${firstPrice.amount} ${firstPrice.currency}`;
}

/**
 * Whether an ownership read shows a product owned: an item with a quantity, or an active subscription.
 * @param ownership What the player owns.
 * @param productId The product's ID.
 * @returns True when owned.
 */
function ownsProduct(ownership: Ownership, productId: string): boolean {
    const ownsItem: boolean = ownership.items.some((item) => item.productId === productId && item.quantity > 0);
    const hasSubscription: boolean = ownership.subscriptions.some((subscription) => subscription.productId === productId && subscription.isActive);
    return ownsItem || hasSubscription;
}

/**
 * Buys a product from the player's click and says what happened. The game unlocks it on `purchased`, not here.
 * @param product The product.
 * @returns Nothing.
 */
async function buyProduct(product: ProductView): Promise<void> {
    if (client.player === null) {
        statusLine.textContent = "Sign in to buy.";
        return;
    }
    const answer: GameClientResult<PurchaseResult> = await shop(client).buy(product.productId);
    if (answer.status !== "ok") {
        // `unavailableInActivity`, `popupBlocked`, `notForSale` … each with a sentence to show.
        statusLine.textContent = answer.message;
        return;
    }
    if (answer.value.outcome === "success") statusLine.textContent = "Payment received. Unlocking…";
    if (answer.value.outcome === "error") statusLine.textContent = "The payment did not go through.";
    // A purchase can still arrive after `closed` (a slow bank): `purchased` unlocks it whenever it does.
    await drawShop();
}

/**
 * Draws one product: name, price, and Buy or Owned.
 * @param product The product.
 * @param isOwned Whether the player owns it.
 * @returns The list item.
 */
function productItem(product: ProductView, isOwned: boolean): HTMLLIElement {
    const item: HTMLLIElement = document.createElement("li");
    item.textContent = `${product.name} — ${priceText(product)} `;
    const buyButton: HTMLButtonElement = document.createElement("button");
    buyButton.textContent = isOwned ? "Owned" : "Buy";
    buyButton.disabled = isOwned || !product.isForSale;
    // Buy runs inside the click, so a Pay Station window may open if the game asks for one.
    buyButton.addEventListener("click", () => void buyProduct(product));
    item.append(buyButton);
    return item;
}

/**
 * Draws the shop: every product, and what the signed-in player owns.
 * @returns Nothing.
 */
async function drawShop(): Promise<void> {
    const productsAnswer: GameClientResult<ProductView[]> = await shop(client).listProducts();
    if (productsAnswer.status !== "ok") {
        statusLine.textContent = productsAnswer.message;
        return;
    }
    const ownedAnswer: GameClientResult<Ownership> | null = client.player === null ? null : await shop(client).owned();
    const ownership: Ownership = ownedAnswer?.status === "ok" ? ownedAnswer.value : { items: [], subscriptions: [] };
    productList.replaceChildren(...productsAnswer.value.map((product) => productItem(product, ownsProduct(ownership, product.productId))));
}

// The Game Backend granted something: unlock it now and redraw. No reload, no polling.
client.on("purchased", ({ productId }) => {
    statusLine.textContent = `Unlocked ${productId}!`;
});
client.on("entitlementsChanged", () => void drawShop());
client.on("signedIn", () => void drawShop());

/** The screen's sign-in button. */
document.querySelector<HTMLButtonElement>("#sign-in")?.addEventListener("click", () => void signIn(client).withDiscord());

void drawShop();
```

<a id="game-client-recipe-shop-screen"></a>

## Recipe: a shop screen

A shop screen that lists the game's products with their prices, marks what the player owns, opens Xsolla's Pay Station
over the game when the player presses Buy, and unlocks the product the moment the Game Backend grants it — without a
reload. It uses [`shop(client)`](#game-client-shop).

### 1. Set up the shop in the App Builder

1. Open the project, choose **Game Services** in the ⋯ project menu and set up the Game Backend if it is not set up yet.
2. In **Shop**, follow the Xsolla checklist: your own Xsolla account, a project, an API key, and the payment address
   the panel shows. The shop starts in test mode.
3. In **Products**, add what the game sells — for example an item `gold-kart` for 1.99 USD and a bundle
   `starter-pack` holding `gold-kart` and 500 of a currency `coins`. The panel creates them in Xsolla too.

### 2. List, buy, unlock

- **List** with `listProducts()`. Read `owned()` once for a signed-in player and mark what they own; a product with
  `isForSale: false` cannot be bought.
- **Buy** with `buy(productId)` from the player's click. The Pay Station opens over the game. Its answer says what to
  tell the player (`success`, `error`, `closed`), or why nothing opened (`unavailableInActivity` in a Discord Activity,
  `notForSale` …) with a sentence to show.
- **Unlock** on `purchased`, and redraw on `entitlementsChanged` — that is also how a refund takes a product back.
  Never unlock on `success`: only the Game Backend's grant counts.

```ts
// shop-screen.ts — a game's shop screen: list the products with their prices, mark what the player owns, buy on Xsolla's
// Pay Station over the game, and unlock a purchase the moment the Game Backend grants it, without a reload. The Pay
// Station's outcome is only a hint; the `purchased` event is the purchase.

import { createGameClient, type GameClient, type GameClientResult, type Ownership, type ProductView } from "@codewrx/discord-game-client";
import { shop, type PurchaseResult } from "@codewrx/discord-game-client/shop";
import { signIn } from "@codewrx/discord-game-client/sign-in";

/** The game's one client, made from its public settings (`src/config/game-backend.json`). */
const client: GameClient = createGameClient({
    gameId: "my-kart-racer",
    supabaseUrl: "https://abcdefghijklmnop.supabase.co",
    publishableKey: "sb_publishable_0123456789abcdef",
});

/** The screen's status line. */
const statusLine: HTMLElement = document.querySelector<HTMLElement>("#shop-status") ?? document.createElement("p");

/** The list the products are drawn into. */
const productList: HTMLElement = document.querySelector<HTMLElement>("#products") ?? document.createElement("ul");

/**
 * Writes a product's first price as text, e.g. `1.99 USD`.
 * @param product The product.
 * @returns The price, or an empty text for a product without one.
 */
function priceText(product: ProductView): string {
    const firstPrice: ProductView["prices"][number] | undefined = product.prices[0];
    return firstPrice === undefined ? "" : `${firstPrice.amount} ${firstPrice.currency}`;
}

/**
 * Whether an ownership read shows a product owned: an item with a quantity, or an active subscription.
 * @param ownership What the player owns.
 * @param productId The product's ID.
 * @returns True when owned.
 */
function ownsProduct(ownership: Ownership, productId: string): boolean {
    const ownsItem: boolean = ownership.items.some((item) => item.productId === productId && item.quantity > 0);
    const hasSubscription: boolean = ownership.subscriptions.some((subscription) => subscription.productId === productId && subscription.isActive);
    return ownsItem || hasSubscription;
}

/**
 * Buys a product from the player's click and says what happened. The game unlocks it on `purchased`, not here.
 * @param product The product.
 * @returns Nothing.
 */
async function buyProduct(product: ProductView): Promise<void> {
    if (client.player === null) {
        statusLine.textContent = "Sign in to buy.";
        return;
    }
    const answer: GameClientResult<PurchaseResult> = await shop(client).buy(product.productId);
    if (answer.status !== "ok") {
        // `unavailableInActivity`, `popupBlocked`, `notForSale` … each with a sentence to show.
        statusLine.textContent = answer.message;
        return;
    }
    if (answer.value.outcome === "success") statusLine.textContent = "Payment received. Unlocking…";
    if (answer.value.outcome === "error") statusLine.textContent = "The payment did not go through.";
    // A purchase can still arrive after `closed` (a slow bank): `purchased` unlocks it whenever it does.
    await drawShop();
}

/**
 * Draws one product: name, price, and Buy or Owned.
 * @param product The product.
 * @param isOwned Whether the player owns it.
 * @returns The list item.
 */
function productItem(product: ProductView, isOwned: boolean): HTMLLIElement {
    const item: HTMLLIElement = document.createElement("li");
    item.textContent = `${product.name} — ${priceText(product)} `;
    const buyButton: HTMLButtonElement = document.createElement("button");
    buyButton.textContent = isOwned ? "Owned" : "Buy";
    buyButton.disabled = isOwned || !product.isForSale;
    // Buy runs inside the click, so a Pay Station window may open if the game asks for one.
    buyButton.addEventListener("click", () => void buyProduct(product));
    item.append(buyButton);
    return item;
}

/**
 * Draws the shop: every product, and what the signed-in player owns.
 * @returns Nothing.
 */
async function drawShop(): Promise<void> {
    const productsAnswer: GameClientResult<ProductView[]> = await shop(client).listProducts();
    if (productsAnswer.status !== "ok") {
        statusLine.textContent = productsAnswer.message;
        return;
    }
    const ownedAnswer: GameClientResult<Ownership> | null = client.player === null ? null : await shop(client).owned();
    const ownership: Ownership = ownedAnswer?.status === "ok" ? ownedAnswer.value : { items: [], subscriptions: [] };
    productList.replaceChildren(...productsAnswer.value.map((product) => productItem(product, ownsProduct(ownership, product.productId))));
}

// The Game Backend granted something: unlock it now and redraw. No reload, no polling.
client.on("purchased", ({ productId }) => {
    statusLine.textContent = `Unlocked ${productId}!`;
});
client.on("entitlementsChanged", () => void drawShop());
client.on("signedIn", () => void drawShop());

/** The screen's sign-in button. */
document.querySelector<HTMLButtonElement>("#sign-in")?.addEventListener("click", () => void signIn(client).withDiscord());

void drawShop();
```

### Testing it

- In test mode, buy `gold-kart` with one of Xsolla's test cards: the screen says *Unlocked gold-kart!* and the button
  turns to Owned, without a reload.
- Close the Pay Station without paying: nothing changes.
- Refund the order in Xsolla: the button turns back to Buy.
- Open the game inside a Discord Activity and press Buy: the screen shows *This is not available inside a Discord
  Activity.*, and what was bought on the web still shows as Owned.

[Testing purchases](#game-client-testing-purchases) lists more to try; the [go-live checklist](#game-client-go-live-checklist) is
what to check before real payments.

<a id="game-client-testing-purchases"></a>

## Testing purchases

A new shop starts in **test mode** and stays there until you turn on real payments. In test mode you can buy every
product with Xsolla's test cards, watch it arrive in the game and refund it, without moving any money.

### What test mode does

- The Pay Station opens in Xsolla's sandbox. It takes only Xsolla's
  [test cards](https://developers.xsolla.com/doc/pay-station/testing/test-cards/); a real card is refused.
- Every order is marked as a test. Tests are granted like real purchases, so the game unlocks the product, sends
  `purchased` and shows it in `owned()`.
- Tests never count as sales: the panel's totals leave them out, and **Players** counts only real purchases.
- When you turn on real payments, a test purchase grants nothing any more, and what players bought in tests stops
  counting as owned. Nobody keeps an item nobody paid for.

### Before the first test

1. Open the project, choose **Game Services** in the ⋯ project menu, open **Shop**, and follow its Xsolla checklist: open an Xsolla account, create
   a project, create an API key and paste it with the project ID, put the payment address the panel shows into
   Xsolla, and paste Xsolla's secret for it back into the panel. Each step ticks itself once it works.
2. Add a product in **Products** — for example an item `gold-kart` for 1.99 USD. The panel creates it in Xsolla too.
3. Make sure the game creates `shop(client)` when it starts and listens to `purchased` (see the
   [Shop screen recipe](#game-client-recipe-shop-screen)).

### Buy, see, refund

1. Run the game, sign in, and press Buy. The Pay Station opens over the game.
2. Pay with a test card. The game shows the product within seconds — before or right after the Pay Station closes —
   without a reload.
3. In the panel's **Orders**, the order is listed as a test.
4. Refund it in Xsolla's Publisher Account (the order's **Refund** link in the panel opens it). Xsolla tells the Game
   Backend, the product is taken back, and the game gets `entitlementsChanged`; `owned()` no longer lists it.

### Things worth trying

| Try | What you should see |
|---|---|
| Close the Pay Station without paying. | `buy` answers `{ outcome: 'closed' }`; nothing is granted. |
| Use Xsolla's test card for a declined payment. | `{ outcome: 'error' }`; nothing is granted. |
| `buy(productId, { mode: 'popup' })` with pop-ups blocked. | `refused` `popupBlocked`; no order is started. |
| Open the game as a Discord Activity and press Buy. | `refused` `unavailableInActivity`; `owned()` still shows what the player bought on the web. |
| Buy a bundle or a currency pack. | Everything it contains is granted, times the quantity. |
| Take a product off sale. | It stays listed with `isForSale: false`; `buy` is refused `notForSale`. |
| Buy on one device while the game is open on another. | Both get `purchased`. |

### When a test purchase does not arrive

- **The panel's Shop status names the last message and the last failure.** *Xsolla's messages are being refused* means
  the payment address secret in the panel is not the one Xsolla uses: paste it again.
- **No message at all**: the payment address in Xsolla is not the one the panel shows, or the Supabase project is
  paused (a free Supabase project pauses after a week without use, and records no payments while paused).
- **The order is under Unmatched orders**: Xsolla sent a payment the Game Backend could not link to a checkout or a
  product. Grant it by hand from there.
- **The game shows nothing until it reloads**: the game did not create `shop(client)` before the purchase, or the
  Supabase project's Realtime is turned off. `owned()` is right either way.

<a id="game-client-go-live-checklist"></a>

## Go-live checklist

Turn on real payments only when every line below is true. The panel's **Turn on real payments** button checks the
keys, the products and the payment address itself, and warns about a free Supabase plan — this page covers the rest.

### Your Xsolla account

- [ ] Xsolla's agreement is signed in the Publisher Account. Without it, Xsolla does not take real payments.
- [ ] The game's API key works (the Shop checklist shows it ticked). Use a key **limited to this project**; only a
      shop with subscriptions needs a **company-wide** key, because Xsolla's subscription checkout has no project in
      its address.
- [ ] Xsolla's payment address is the one the panel shows, and its secret is pasted back in the panel. The Shop status
      shows a recent message and no failure.

### Your products

- [ ] Every product the game sells exists in the panel's **Products**, with the right prices, and none is marked
      *out of step* (press **Fix** on one that is).
- [ ] Bundles and currency packs list what they contain.
- [ ] Every product ID the game's code uses is in the list. A product that is not is refused `productUnknown`.
- [ ] A subscription's price is the one you want: when you change it later, current subscribers keep their old price.

### Your game

- [ ] The game creates `shop(client)` when it starts, and unlocks products on `purchased` — never on the Pay Station's
      `success` outcome.
- [ ] The game reads `owned()` at start and after `entitlementsChanged`, so a refund takes the product back.
- [ ] The game shows `answer.message` for every refusal, including `unavailableInActivity` inside a Discord Activity
      and `popupBlocked` if it uses `popup` mode.
- [ ] Nothing the player bought is kept in `localStorage` or in a save: ownership always comes from `owned()`.

### Your sign-in

- [ ] Your own domain is in **Game Services ▸ Sign-in**. A game published on `codewrx.games` is on the list by itself; a
      game on any other address signs players in only after you add that address there.

### Your Game Backend

- [ ] The Supabase project is on a paid plan, or you accept that a free project pauses after a week without use and
      records no payments while paused.
- [ ] Your codewrx plan is active. If it ends, the game's online services keep running for 14 days, then go offline
      until you renew. Xsolla keeps charging subscribers while your services are offline — stop their subscriptions
      in Xsolla if that happens.
- [ ] You made at least one test purchase and one refund end to end (see [Testing purchases](#game-client-testing-purchases)).

### Turning it on

1. In **Shop → Status**, press **Turn on real payments**, read the checks and confirm.
2. From now on the Pay Station takes real cards. Test purchases made before grant nothing any more and no longer
   count as owned, so testers lose what they bought in tests.
3. Make one real purchase of a cheap product, check it arrives in the game and in **Orders** as a real order, then
   refund it in Xsolla.
4. Watch **Unmatched orders** for the first days: a payment listed there was paid but could not be linked to a
   product. Grant it by hand.

<a id="game-client-common-problems"></a>

## Common problems

The problems developers meet most often with the Discord Game Client, what causes each one, and how to fix it. Every reason
and message below is the one the client gives; the full list is in [Start here](#game-client-start-here).

### Sign-in in the preview opens a window

**What you see.** In the App Builder's preview, pressing the sign-in button opens Discord in a new window instead of
moving the page to Discord. The published game moves the page instead.

**Why.** The preview runs the game inside a frame, and Discord's sign-in page cannot be shown in a frame. Inside a
frame `signIn(client).withDiscord()` and `access(client).requirePlay()` use `mode: 'popup'` by default; on a normal page
they use `mode: 'redirect'` (see [Sign-in](#game-client-sign-in)).

**What to do.** Nothing — this is expected. Sign in through the window; the preview hears the sign-in and the
`signedIn` event fires. When the browser blocks the window, see [A popup is blocked](#a-popup-is-blocked). To test the
redirect, open the published game, or the preview in its own tab.

### Sign-in answers `signInDeclined`

**What you see.** `signIn(client).withDiscord()` answers `refused` `signInDeclined`, with the message *You chose not
to share your Discord name with this game.*

**Why.** The first time a player signs in to a game through CODEWRX sign-in, CODEWRX asks them whether to share their
Discord name with it. The player chose *Not now*. Nobody was signed in, and the game learned nothing about them.

**What to do.** Show the message and keep the game playable as a guest where it can be. The player can press the
sign-in button again whenever they like; they are asked again. The reason comes from a popup sign-in (the default in
the preview); after a redirect the player simply comes back signed out.

### The sign-in page says the address is not on the list

**What you see.** Pressing the sign-in button opens a CODEWRX page saying that this address is not on the game's list,
instead of Discord. The player is not sent back to the game.

**Why.** CODEWRX returns a player only to an address the game's developer allowed. The App Builder's preview, a local
server on `http://localhost:5173` or `http://localhost:4173`, and the game's published address on `codewrx.games` are
allowed by themselves. Any other address — your own domain, another port — is not, until you add it.

**What to do.** In the App Builder, open the project's **Game Services ▸ Sign-in** section and add the address
(`https://play.example.com`). Only its origin counts, so one entry covers every page of the site. Then press the
sign-in button again.

### Sign-in answers `updateRequired` after switching to CODEWRX sign-in

**What you see.** After choosing CODEWRX sign-in for a game with a Game Backend, `signIn(client).withDiscord()` answers
`refused` `updateRequired` and nothing opens.

**Why.** With a Game Backend, a CODEWRX sign-in ends by signing the player in to the backend, which needs the backend's
kit at version 9. The backend in your Supabase project is older.

**What to do.** Open the Game Services panel's **Overview** and update the backend, as in
[Calls answer `updateRequired`](#calls-answer-updaterequired). Players who are already signed in stay signed in
meanwhile, and nothing in the game has to change.

### Sign-in fails inside a Discord Activity

**What you see.** Inside a Discord Activity, `signIn(client).withDiscordActivity(code)` answers `notSent` `offline`,
or every call after it does, while the same game works in a browser.

**Why.** An Activity runs behind Discord's proxy and may reach only the addresses its **URL Mappings** list. Without a
mapping for the Game Backend, every request to Supabase is stopped before it leaves Discord.

**What to do.** In the Discord Developer Portal, open the application's **Activities → URL Mappings** and add the
mapping the App Builder's **Sign-in** section lists: `/supabase` → `<ref>.supabase.co`, where `<ref>` is the Supabase
project's ref. In the game, call the Embedded App SDK's `patchUrlMappings` with the same mapping before creating the
client, as the [Discord Activity example](#game-client-friends-and-invites) does. The Discord Game Client
does not include the Embedded App SDK; the game brings its own.

### The game server refuses signed-in players (legacy JWT keys)

**What you see.** Players sign in, but joining a room answers `refused` `signInRequired`, and the game server's log
says `supabaseLegacyKeys` with *Move this Supabase project to signing keys*. The Game Services panel shows the
**Multiplayer** service as *Needs attention* with the action *Move to signing keys*.

**Why.** The Supabase project still signs its sign-ins with the old shared secret (legacy JWT keys). The game server
checks every sign-in against the project's public signing keys, so it cannot accept those tokens. Projects created
since October 2025 use signing keys already; older ones must move.

**What to do.** In the Supabase dashboard, open **Project Settings → JWT Keys** and move the project to signing keys
(Supabase's [signing keys guide](https://supabase.com/docs/guides/auth/signing-keys) walks through it). Players sign in
again once, and the game server accepts them. Sign-in, saves, leaderboards and the shop do not depend on this; only the
game server does.

### Every call answers `backendOffline`

**What you see.** Calls answer `refused` `backendOffline`, with the message *Online features are unavailable right
now.*

**Why.** The Game Backend's services are offline. They need an active codewrx monthly plan: when a plan ends, the
services keep working for a 14-day notice period, then go offline for every game of that developer. The App Builder and
the Game Services panel warn before that happens, with the date and how to renew.

**What to do.** As the developer, renew the codewrx plan; the services come back without anything to set up again. In
the game, treat `backendOffline` as "play offline": keep the game playable, show the message, and do not retry in a
loop. A match already being played on the game server carries on until it ends.

### Calls answer `updateRequired`

**What you see.** A call answers `refused` `updateRequired`, with the message *The game's online services need an
update. Try again later.*

**Why.** The game uses a newer Discord Game Client than the Game Backend set up in the developer's Supabase project. The parts
that still fit keep working; the call that needs the newer backend is refused.

**What to do.** Open the project's Game Services panel. The **Overview** shows the service as *Update available*, with
the installed and the latest version, and its **Next step** button opens the section that updates it. Nothing in the
game has to change.

### Posting to a listed board answers `notFound`

**What you see.** `leaderboards(client).post('rush-high', score)` answers `refused` `notFound`, though
`defaultLeaderboards` in `src/config/game-backend.json` lists `rush-high`.

**Why.** The App Builder makes the listed boards on CODEWRX when the project opens, when the list changes, and before
publishing. A board is missing when that has not happened yet on this App Builder (a project made on a local App
Builder and opened on codewrx.ai for the first time), or when the entry was refused: a bad ID or name, a
`"kind": "competitive"` or `reset`, more than five boards, or a sixth board that would not fit beside boards that
are not archived.

**What to do.** Open **Game Services ▸ Leaderboards**: a refused entry is reported there by its ID, with why. Fix the entry
and save the file; the board is made within a second. In the game, keep the player's best on the device after a
`notFound`, as after any refusal.

### A listed board keeps its old rules

**What you see.** You changed `sortOrder`, `scoreFormat`, `keep` or a limit of a board in `defaultLeaderboards`, and
**Game Services ▸ Leaderboards** says the board already has scores, so its rules were not changed.

**Why.** Changing a board's rules after players posted to it would rank every score already on it differently. The
rules of a board change only while it has no scores.

**What to do.** Give the board a new `boardId` (and post to the new ID), or change the rules in **Game Services ▸
Leaderboards** knowing what it does to the scores there.

### A popup is blocked

**What you see.** A call answers `refused` `popupBlocked`, with the message *The browser blocked the window. Allow
pop-ups for this page and try again.*

**Why.** Browsers allow a new window only straight from the player's click. Sign-in opens one in `popup` mode (the
default inside a frame), and so does `shop(client).buy()` with `mode: 'popup'`. A call made after an `await`, a timer
or a page load is no longer "inside the click", and the browser blocks the window.

**What to do.** Call `withDiscord()`, `requirePlay()` or `buy()` directly from the button's click handler, before
awaiting anything else. Show the message and let the player press the button again after allowing pop-ups. For
purchases, the default `mode: 'overlay'` opens the Pay Station over the game and no pop-up blocker can stop it (see
[Shop](#game-client-shop)).

### A player is refused by a Discord Invite Only game

**What you see.** `access(client).requirePlay()` answers `refused` `notOnInviteList` with *This game is invite only,
and `<username>` is not on the list.*, or `canPlay()` answers `ok` with `allowed: false` and the reason
`notOnInviteList`.

**Why.** The game's play mode is **Discord Invite Only**, and the Discord account that signed in is not on this game's
list. Each game has its own list; another project's list never lets anyone in. A person's first sign-in locks their
entry to their Discord account, so a different account with the same username is refused too. The developer needs an
entry as well — there are no exceptions.

**What to do.** In the Game Services panel's **Who can play** section, add the player's Discord username (and your own
with **Add me**). When a player has moved to a new Discord account, press **Free** on their entry so their next sign-in
locks it again. In the game, show the message and offer to sign in with another Discord account, as the
[Invite Only recipe](#game-client-recipe-invite-only-game) does.

**Other answers from the same check.**

| Reason | Message | What to do |
|---|---|---|
| `cannotCheckPlayList` | *The game cannot check who may play right now. Try again soon.* | The list could not be read; let the player try again in a moment. |
| `notAllowedToPlay` | *This game is not open to you.* | The game is not open to this player; show the message. |
| `signInRequired` | *Sign in to use this.* | The game needs a signed-in player (**Discord Player** or **Discord Invite Only**); `requirePlay()` signs them in for you. |

<a id="game-client-moving-from-older-clients"></a>

## Moving from the older clients

Before the Discord Game Client, a game kept its leaderboards and its shop on its game server and talked to them with two
toolkit classes: `LeaderboardClient` and `PaymentsClient` — `TOOLKIT.LeaderboardClient` and `TOOLKIT.PaymentsClient`
in the Babylon Toolkit (ESM: `@babylonjs-toolkit/next/leaderboardclient` and `/paymentsclient`), and the same two
classes in the ThreeToolkit (`@threejs-toolkit/next/leaderboardclient`, `/paymentsclient` or `/networking`). Both left
both toolkits together — the ThreeToolkit in version 2.0.0, the Babylon Toolkit in its next release — and version
2.0.0 of the game server no longer has leaderboards or payments. The Discord Game Client's [leaderboards](#game-client-leaderboards)
and [shop](#game-client-shop) parts replace them, for every engine.

This page moves every call, one by one.

### Before you move

- **A game already published keeps working.** It carries its own copy of the older clients in its build, and that
  copy keeps talking to the game server until the server is upgraded to 2.0.0. Move the game, publish it, then
  upgrade the server.
- **Bring the data over first.** The game server's admin console or command line exports the game's boards, seasons,
  scores, products, paid orders and what each player owns to one file; open that file in the App Builder's
  **Game Services** panel. Players find their scores and purchases again when they sign in with the same Discord account.
- **Set up the services.** Turn on **Leaderboards** and **Shop** in the **Game Services** panel, and give the shop your
  Xsolla keys there. Without them every call answers `refused` `notConfigured`.

### What changed for every call

| | Older clients | Discord Game Client |
|---|---|---|
| Where the calls go | The game server's `/game-server/leaderboards/` and `/game-server/payments/` addresses. | The game's Game Backend. No game server needed. |
| Creating it | One object per service: `new LeaderboardClient({ serverUrl, authToken, gameId })`, `new PaymentsClient({ serverUrl, authToken, gameId })`. | One client for the whole game, made from its settings: `createGameClient(gameBackend)`, then `leaderboards(client)` and `shop(client)`, which share its sign-in. See [Start here](#game-client-start-here). |
| Game ID | An option of each object. Optional; an invalid ID was logged and left out. | The `gameId` setting in `src/config/game-backend.json`. Required: without it every call answers `notConfigured`. |
| Sign-in | An anonymous player key kept on the device, or the game server's token passed in with `authToken` or `setAuthToken(token)`. | Discord sign-in with the [sign-in part](#game-client-sign-in). Reading boards and listing products need nobody signed in; posting, `aroundMe`, `mine`, `buy` and `owned` need a signed-in player. There are no anonymous players and no token to pass. |
| Answers | Leaderboard reads: `{ status: 'ok', value }`. Payments: `{ status: 'ok', ...fields }`, the fields spread on the answer. `submit`: `sent`, `queued` or `refused`. Not sent: `{ status: 'notSent', message }`. | Every call: `{ status: 'ok', value }`, `{ status: 'refused', reason, message }` or `{ status: 'notSent', cause, message }`, with `cause` `offline`, `timeout` or `serverError`. Nothing throws. |
| Reasons | Each client had its own (`authRequired`, `authRefused`, `banned`, `unknownBoard`, `metadataTooLarge`, `checkoutFailed` …). | One list for every part, with a message to show the player. See [Start here](#game-client-start-here). |

So code that read a payments answer's fields straight off the answer now reads them from `value`:

```ts
// Before
const products = await payments.listProducts();
if (products.status === 'ok') showProducts(products.products);

// After
const products = await shop(client).listProducts();
if (products.status === 'ok') showProducts(products.value);
```

### Leaderboards

```ts
import { leaderboards } from '@codewrx/discord-game-client/leaderboards';
```

| Older call | Discord Game Client | What changed |
|---|---|---|
| `submit({ scores, gameMode, sessionName, durationMs })` | `leaderboards(client).post(boardId, score, metadata?)` | One board per call: post each score of the old `scores` list on its own. Boards have no variants any more: make one board per variant (`lap-time-harbor`, `lap-time-desert`). Anything worth keeping with the score — the game mode, the run's length, the kart — goes in `metadata`, a plain object of at most 2 KB. The answer is `ok` `{ rank, queued }` instead of `sent` with a `results` list, or `queued`. A board only the server may post to is now a **Competitive** board: `post` is refused `competitiveBoard`, and the game server confirms those scores (see [Leaderboards](#game-client-leaderboards)). |
| `flushPending()` | `leaderboards(client).flushPendingScores()` | Answers `{ status: 'ok', value: <count> }` instead of a bare count. It also runs by itself when the player signs in. Kept scores belong to the player who posted them. |
| `pendingCount` | — | No count is shown; `flushPendingScores()` tells how many were sent. |
| `listBoards()` | `leaderboards(client).listBoards()` | Board fields: `displayName` → `name`; `sortOrder` `higherIsBetter` / `lowerIsBetter` → `high` / `low`; `scoreFormat` `integer` / `points` → `number`, `timeMilliseconds` → `time`; `keepPolicy` → `keep`, with `sum` → `total`; `currentSeasonId` → `season`. `dimensions`, `description`, `currentSeasonStartedAt` and `nextResetAt` are gone; `kind`, `reset`, `minimumScore` and `maximumScore` are new. |
| `listSeasons(boardId)` | — | The board's `season` is the current season's number; every smaller number is an earlier season. Read one with `top(boardId, { season })`. |
| `getTop(boardId, { variant, seasonId, offset, limit })` | `leaderboards(client).top(boardId, { limit, season })` | The value is the list of entries itself, not a page with `total` and `offset`. `limit` is 1 to 100 (default 10); there is no `offset`. No variant: read the variant's own board. |
| `getAroundMe(boardId, variant, window, seasonId)` | `leaderboards(client).aroundMe(boardId, { window })` | The current season only. `window` is 1 to 25 (default 5). Needs a signed-in player. The value is the list of entries, empty when the player has no score there, instead of a page with `playerRank`: the player's own entry is the one whose `playerId` is `client.player.playerId`. |
| `getMyEntries(targets)` | `leaderboards(client).mine(boardId)` | One board per call, current season. The value is the player's entry, or `null`. |
| `getPlayersEntries(boardId, playerIds, variant, seasonId)` | — | No call reads chosen players. Read `top(boardId, { limit: 100 })` and pick the players by `playerId`. |
| `getPlayer()` | `client.player`, or `profile(client).read()` | The player is the signed-in Discord account: `{ playerId, displayName, avatarUrl }`, with `playerId` `discord:<Discord id>`. |
| `setDisplayName(displayName)` | — | The name shown on the boards is the player's Discord name. The game does not set it. |
| `deleteMyData()` | `profile(client).deleteMyAccount()` | Deletes the player's account and everything the game keeps about them, scores included, then signs out. It answers nothing, not a count of deleted entries. See [Profile](#game-client-profile). |
| `forgetPlayerKey()`, `playerKey` | `signIn(client).signOut()` | There is no device key: signing out is how a player stops being the one who posts. |
| `setAuthToken(token)` | — | The Discord Game Client signs in by itself. |
| `gameId`, `httpEndpoint`, `toHttpEndpoint(serverUrl)` | `client.settings.gameId` | There is no game server address to work out. |

An entry was `{ rank, playerId, displayName, avatar, score, metadata, trustLevel, submittedAt, achievedAt }`; it is now
`{ rank, playerId, displayName, avatarUrl, score, achievedAt }`. `avatarUrl` is the picture's full address, not a
Discord avatar hash.

A race-end post, before and after:

```ts
// Before
const scores = new LeaderboardClient({ serverUrl: 'wss://game.example.com', authToken, gameId: 'my-kart-racer' });
const result = await scores.submit({
  gameMode: 'race',
  durationMs: 61250,
  scores: [{ boardId: 'lap-time', variant: { track: 'harbor' }, score: 61250, metadata: { kart: 'red' } }],
});
if (result.status === 'sent') showRank(result.response.results[0].rank);

// After
const answer = await leaderboards(client).post('lap-time-harbor', 61250, { kart: 'red', gameMode: 'race' });
if (answer.status === 'ok' && !answer.value.queued) showRank(answer.value.rank);
```

### Shop

```ts
import { shop } from '@codewrx/discord-game-client/shop';
```

| Older call | Discord Game Client | What changed |
|---|---|---|
| `listProducts()` | `shop(client).listProducts()` | The value is the list of products, not `{ gameId, products }` spread on the answer. Product fields: `displayName` → `name`; `description`, `pictureUrl`, `prices` and `isForSale` are new; `kind` adds `bundle`, `currency` and `currency_pack`. |
| `startCheckout(productId)`, then `openPayStation(checkout, { mode })` | `shop(client).buy(productId, { mode, quantity })` | One call does both, from the player's click. The game never sees the checkout or its token. `mode` is still `overlay` (the default) or `popup`; `quantity` (1 to 100) is new. The answer is `ok` `{ outcome }`, with `outcome` `success`, `error` or `closed` — still a hint, never a grant. `popupBlocked` and `unavailableInActivity` are unchanged; `checkoutFailed` is now `notSent` `serverError`, or `refused` `notConfigured` when the shop's Xsolla keys are missing or wrong; `notForSale` is new. |
| `closePayStation()`, `isPayStationOpen` | — | The Pay Station closes from its own close button or Escape, and `buy` resolves then: the game knows it is open from its own call to `buy`. |
| `readEntitlements()` | `shop(client).owned()` | The value is `{ items: [{ productId, quantity }], subscriptions: [{ productId, isActive, activeUntil }] }`. `playerId`, `gameId` and a subscription's `status` are gone; `expiresAt` is now `activeUntil`. A bundle or a currency pack is listed by what it contains. |
| `entitlements` | — | Keep the last `owned()` value yourself. |
| `isOwned(productId)` | `shop(client).isOwned(productId)` | Now asks the backend each time and answers `{ status: 'ok', value: true or false }` instead of a plain `true` or `false` from the last read. For a whole shop screen, read `owned()` once and check it yourself. |
| `isActive(productId)` | `shop(client).isSubscribed(productId)` | Renamed, and asks the backend each time, like `isOwned`. |
| `onChanged(listener)` | `client.on('entitlementsChanged', listener)`, and `client.on('purchased', listener)` | The event carries no entitlements: call `owned()` again in the listener. `purchased` (`{ productId }`) is new: unlock the product there. Both still return a function that stops listening. Create the shop part early, so grants are followed from the start. |
| `setHubConnection(room)`, the `hubConnection` option | — | Grants reach the game by themselves within seconds, through the Game Backend. No room to pass, no `payments:changed` message. |
| `isDiscordActivityLaunch()` | — | `buy` answers `refused` `unavailableInActivity` by itself inside a Discord Activity; `owned()` works there. |
| `setAuthToken(token)` | — | The Discord Game Client signs in by itself. |
| `gameId`, `httpEndpoint`, `toHttpEndpoint(serverUrl)` | `client.settings.gameId` | There is no game server address to work out. |
| `dispose()` | `client.dispose()` | Ends the whole client, every part with it. |

A buy button, before and after:

```ts
// Before
const payments = new PaymentsClient({ serverUrl: 'wss://game.example.com', authToken, gameId: 'my-kart-racer' });
payments.onChanged(() => refreshShop());
buyButton.onclick = async () => {
  const checkout = await payments.startCheckout('gold-kart');
  if (checkout.status === 'ok') await payments.openPayStation(checkout, { mode: 'overlay' });
};

// After
client.on('purchased', ({ productId }) => unlock(productId));
client.on('entitlementsChanged', () => refreshShop());
buyButton.onclick = async () => {
  const answer = await shop(client).buy('gold-kart');
  if (answer.status === 'refused') showMessage(answer.message);
};
```

### Next

- [Leaderboards](#game-client-leaderboards) and [Recipe: a leaderboard screen](#game-client-recipe-leaderboard-screen).
- [Shop](#game-client-shop) and [Recipe: a shop screen](#game-client-recipe-shop-screen).
- [Sign-in](#game-client-sign-in) — the sign-in the older clients did not need.

<a id="game-client-platform-babylonjs"></a>

## BabylonJS games

A BabylonJS game made from the codewrx BabylonJS template is ready for the Discord Game Client from its first build. The
client works beside the engine: it never touches the scene, and it never connects to the game server itself — the
Babylon Toolkit's networking does, with the address and the player's token the client hands over.

### What the template already has

| File | What it does |
|---|---|
| `src/config/game-backend.json` | The game's public settings, and the only source of the client's: the game's CODEWRX key (written once `enabled` is on), the `enabled` switch, its default leaderboards, and the Game Backend's settings once you set one up (Backend, beside Media, in the App Builder). |
| `src/config/gameClient.ts` | Exports `gameClient`: the game's one client, or `null` while `"enabled": false` turns CODEWRX game services off. Import it wherever the game needs a part. |
| `src/components/SampleOnlineMenu.tsx` | A sample online menu over the game: sign in, save, post a score, buy a test item, join a room. `app.tsx` loads it only when `gameClient` is not `null`. |
| `src/components/PlayerSignIn.tsx` | The default sign-in button and player chip, bottom right, shown on every page but the game while the game signs in with CODEWRX. Signed in, it shows the player's avatar and name; its menu has High scores (the top 5 of the game's first board) and Sign out. |
| `package.json` | The dependency `@codewrx/discord-game-client`. |

The template ships with CODEWRX game services off (`"enabled": false`, the first field of `src/config/game-backend.json`).
Set it to `true` and save the file to use them. Sign-in is then on as soon as the App Builder writes the project's game key into the same file
(`playerServices`), a moment later. Players then sign in through CODEWRX and the sign-in button
shows, with or without a Game Backend. While it is `false`, `gameClient` is `null`, the sign-in button and the sample menu are not loaded, and nothing is sent, so you can build your own services. A missing `enabled` reads as off. The settings file is
the only place the client's settings come from.


```ts
import { gameClient } from './config/gameClient';
import { leaderboards } from '@codewrx/discord-game-client/leaderboards';

if (gameClient !== null) {
  const answer = await leaderboards(gameClient).post('lap-time', 61250);
  if (answer.status !== 'ok') showMessage(answer.message);
}
```

### The sample menu

The menu is a React overlay in `src/components/SampleOnlineMenu.tsx`. It keeps React state only for what changes on a
click or a client event (`signedIn`, `signedOut`) — there is no frame loop, so it costs nothing while the game runs.
Each button is one call, and each answer is shown as the sentence the client gives (`answer.message`):

| Button | Calls |
|---|---|
| Sign in with Discord | `signIn(client).withDiscord()` |
| Save | `saves(client).read('sample')`, then `write('sample', data, revision)` with the revision read |
| Post a score | `leaderboards(client).listBoards()`, then `post(boardId, score)` on the first Casual board |
| Buy a test item | `shop(client).listProducts()`, then `buy(productId)` on the first item for sale (test mode takes Xsolla's test cards) |
| Join a room | `multiplayer(client).checkJoin(…)` on the sample's room, then opens the networked sample, which takes `connection()` (below) |

Replace it with the game's own menu when you are ready; keep the calls.

### Joining a room with the Babylon Toolkit

The sample menu does not join the game server itself. It checks the room with `multiplayer(client).checkJoin(…)`, then
opens the starter's networked sample — `navigate('/play', { gameMode: 'NetworkGameMode' })` — and that game mode asks
the client for the connection and starts the toolkit's `NetworkRunner` with it (AppTemplate
`src/babylon/classes/NetworkGameMode.ts`; the same in the three.js and Phaser starters):

```ts
const answer = await multiplayer(gameClient).connection();
if (answer.status === 'ok') {
  const { serverUrl, authToken, gameId } = answer.value;
  ColyseusTransport.ClientModule = await import('@colyseus/sdk');
  const runner = new NetworkRunner(scene);
  await runner.startGame({ gameMode: GameMode.Shared, sessionName: 'app-template-sample', authToken, gameId, config: { serverUrl } });
}
```

The toolkit's networking needs `@colyseus/sdk` (`npm install @colyseus/sdk`). A whole race lobby — the join check,
the hand-over, an invite link and the host's voice channel — looks like this:

```ts
// multiplayer-babylon.ts — a BabylonJS game joins a race on the codewrx game server with the Babylon Toolkit's
// networking: the Discord Game Client hands over the server address, the player's token and the game ID; the toolkit's
// `NetworkRunner` makes the connection. The client never connects to the game server itself. The room's host also
// gets a button that starts the race's Discord voice channel.

import { createGameClient, type GameClient, type GameClientResult, type GameRoomVoiceAnswer } from "@codewrx/discord-game-client";
import { multiplayer, type GameServerConnection, type InviteJoinOptions } from "@codewrx/discord-game-client/multiplayer";
import { signIn } from "@codewrx/discord-game-client/sign-in";
import { voice } from "@codewrx/discord-game-client/voice";

/**
 * The part of the Babylon Toolkit's `TOOLKIT.NetworkRunner` this example uses. In the game it is the real runner
 * (`new TOOLKIT.NetworkRunner(scene)`); the Discord Game Client never imports the toolkit.
 */
interface NetworkRunnerLike {
    /**
     * Connects and creates or joins a session.
     * @param args The start arguments (the toolkit's `StartGameArgs`).
     * @returns Whether the runner started.
     */
    startGame(args: {
        gameMode: number;
        sessionName: string;
        sessionProperties?: Record<string, string>;
        authToken: string;
        gameId: string;
        config: { serverUrl: string };
    }): Promise<{ ok: boolean; errorMessage: string | null }>;
    /**
     * Leaves the session and disconnects.
     * @returns Nothing.
     */
    shutdown(): Promise<void>;
}

/** The toolkit's `TOOLKIT.GameMode.Shared`: every player simulates their own kart. */
const SHARED_GAME_MODE: number = 1;

/** The race a player joins when the address carries no invite. */
const DEFAULT_SESSION_NAME: string = "friday-race";

/** The game's one client, made from its public settings (`src/config/game-backend.json`). */
const client: GameClient = createGameClient({
    gameId: "my-kart-racer",
    supabaseUrl: "https://abcdefghijklmnop.supabase.co",
    publishableKey: "sb_publishable_0123456789abcdef",
    gameServerUrl: "wss://game.example.com",
});

/** Where the race's state, or a problem, is shown. */
const statusLine: HTMLElement = document.querySelector<HTMLElement>("#race-status") ?? document.createElement("p");

/** The host's button that starts the race's Discord voice channel. */
const startVoiceButton: HTMLButtonElement = document.querySelector<HTMLButtonElement>("#start-voice") ?? document.createElement("button");

/**
 * Reads the session to join from the address: `?cwxSession=<name>&cwxInvite=<code>` from an invite link, else the
 * default race.
 * @returns The join options for the toolkit.
 */
async function joinOptionsFromAddress(): Promise<InviteJoinOptions> {
    const query: URLSearchParams = new URLSearchParams(window.location.search);
    const sessionName: string = query.get("cwxSession") ?? DEFAULT_SESSION_NAME;
    const answer: GameClientResult<InviteJoinOptions> = await multiplayer(client).joinOptionsForInvite({
        sessionName,
        inviteCode: query.get("cwxInvite"),
    });
    return answer.status === "ok" ? answer.value : { sessionName: DEFAULT_SESSION_NAME, sessionProperties: {} };
}

/**
 * Signs the player in, checks the race, and joins it with the toolkit's runner.
 * @param runner The game's `TOOLKIT.NetworkRunner`.
 * @returns True when the runner joined the race.
 */
export async function joinRace(runner: NetworkRunnerLike): Promise<boolean> {
    let handOver: GameClientResult<GameServerConnection> = await multiplayer(client).connection();
    if (handOver.status === "refused" && handOver.reason === "signInRequired") {
        await signIn(client).withDiscord({ mode: "popup" });
        handOver = await multiplayer(client).connection();
    }
    if (handOver.status !== "ok") {
        statusLine.textContent = handOver.message;
        return false;
    }
    const joinOptions: InviteJoinOptions = await joinOptionsFromAddress();
    const joinCheck: GameClientResult<void> = await multiplayer(client).checkJoin(joinOptions.sessionName);
    // `roomFull` and `alreadyInRoom` stop the join; `roomClosed` means nobody is racing yet, so this player opens it.
    if (joinCheck.status === "refused" && joinCheck.reason !== "roomClosed") {
        statusLine.textContent = joinCheck.message;
        return false;
    }
    const started: { ok: boolean; errorMessage: string | null } = await runner.startGame({
        gameMode: SHARED_GAME_MODE,
        sessionName: joinOptions.sessionName,
        sessionProperties: joinOptions.sessionProperties,
        authToken: handOver.value.authToken,
        gameId: handOver.value.gameId,
        config: { serverUrl: handOver.value.serverUrl },
    });
    if (!started.ok) {
        statusLine.textContent = started.errorMessage ?? "The race could not be joined.";
        return false;
    }
    multiplayer(client).setCurrentSession(joinOptions.sessionName);
    statusLine.textContent = `Racing in ${joinOptions.sessionName}.`;
    await showVoice(joinOptions.sessionName);
    return true;
}

/**
 * Leaves the race and tells the client, so the next `checkJoin` allows another race.
 * @param runner The game's `TOOLKIT.NetworkRunner`.
 * @returns Nothing.
 */
export async function leaveRace(runner: NetworkRunnerLike): Promise<void> {
    await runner.shutdown();
    multiplayer(client).setCurrentSession(null);
    startVoiceButton.hidden = true;
    statusLine.textContent = "You left the race.";
}

/**
 * Shows the race's voice channel: an "Open voice" link once it is ready, a start button for the room's host.
 * @param sessionName The race's session name.
 * @returns Nothing.
 */
async function showVoice(sessionName: string): Promise<void> {
    const answer: GameClientResult<GameRoomVoiceAnswer> = await voice(client).channel(sessionName);
    // `notFound` when the game server runs no voice bot: the race simply has no voice.
    if (answer.status !== "ok") return;
    startVoiceButton.hidden = answer.value.canStart !== true;
    startVoiceButton.onclick = () => void startVoice(sessionName);
    if (answer.value.state === "ready") statusLine.textContent = `Voice: ${answer.value.channelName ?? "ready"}.`;
}

/**
 * Starts the race's voice channel (host only), then opens it in Discord.
 * @param sessionName The race's session name.
 * @returns Nothing; the status line says what happened.
 */
async function startVoice(sessionName: string): Promise<void> {
    const answer: GameClientResult<GameRoomVoiceAnswer> = await voice(client).startVoice(sessionName);
    // `permissionDenied` for anyone but the room's host.
    if (answer.status !== "ok") {
        statusLine.textContent = answer.message;
        return;
    }
    startVoiceButton.hidden = true;
    if (answer.value.state === "ready") await voice(client).openInDiscord(sessionName);
    else statusLine.textContent = "Discord is making the voice channel…";
}

client.on("sessionChanged", ({ sessionName }) => {
    document.body.dataset.raceSession = sessionName ?? "";
});
```

### Testing it

- With an empty `game-backend.json`, build the game: no menu shows and the page sends nothing to Supabase.
- Set up the Game Backend in the App Builder, run the game and open the menu: sign in, save, post a score, buy a test
  item with a test card, and join the room. Each button shows what happened.

<a id="game-client-platform-threejs"></a>

## ThreeJS games

A ThreeJS game made from the codewrx ThreeJS template is ready for the Discord Game Client from its first build. The client
works beside the engine: it never touches the scene, and it never connects to the game server itself — the ThreeJS
Toolkit's networking does, with the address and the player's token the client hands over.

### What the template already has

| File | What it does |
|---|---|
| `src/config/game-backend.json` | The game's public settings, and the only source of the client's: the game's CODEWRX key (written once `enabled` is on), the `enabled` switch, its default leaderboards, and the Game Backend's settings once you set one up (Backend, beside Media, in the App Builder). |
| `src/config/gameClient.ts` | Exports `gameClient`: the game's one client, or `null` while `"enabled": false` turns CODEWRX game services off. Import it wherever the game needs a part. |
| `src/components/SampleOnlineMenu.tsx` | A sample online menu over the game: sign in, save, post a score, buy a test item, join a room. `app.tsx` loads it only when `gameClient` is not `null`. |
| `src/three/classes/NetworkGameMode.ts` | The networked sample. With a Game Backend it joins with the client's hand-over; without one, the local game server (`npm run game-server`). |
| `src/components/PlayerSignIn.tsx` | The default sign-in button and player chip, bottom right, shown on every page but the game while the game signs in with CODEWRX. Signed in, it shows the player's avatar and name; its menu has High scores (the top 5 of the game's first board) and Sign out. |
| `package.json` | The dependency `@codewrx/discord-game-client`. |

The template ships with CODEWRX game services off (`"enabled": false`, the first field of `src/config/game-backend.json`).
Set it to `true` and save the file to use them. Sign-in is then on as soon as the App Builder writes the project's game key into the same file
(`playerServices`), a moment later. Players then sign in through CODEWRX and the sign-in button
shows, with or without a Game Backend. While it is `false`, `gameClient` is `null`, the sign-in button and the sample menu are not loaded, and nothing is sent, so you can build your own services. A missing `enabled` reads as off. The settings file is
the only place the client's settings come from.
Without a Game Backend the networked sample joins the local game server exactly as before.


### The sample menu

The menu is a React overlay in `src/components/SampleOnlineMenu.tsx`. It keeps React state only for what changes on a
click or a client event (`signedIn`, `signedOut`) — there is no frame loop, so it costs nothing while the game runs.

| Button | Calls |
|---|---|
| Sign in with Discord | `signIn(client).withDiscord()` |
| Save | `saves(client).read('sample')`, then `write('sample', data, revision)` with the revision read |
| Post a score | `leaderboards(client).listBoards()`, then `post(boardId, score)` on the first Casual board |
| Buy a test item | `shop(client).listProducts()`, then `buy(productId)` on the first item for sale (test mode takes Xsolla's test cards) |
| Join a room | `multiplayer(client).checkJoin('three-template-sample')`, then opens `/play` with `NetworkGameMode` |

### Joining a room: `NetworkGameMode`

When `gameClient` is set, `NetworkGameMode` asks `multiplayer(gameClient).connection()` for the game server's address,
the game ID and the player's token, and passes them to the toolkit's `runner.startGame` (`config.serverUrl`, `gameId`,
`authToken`). A refusal — the player is signed out, or the backend has no game server — shows on the game's notice
banner instead. Once joined it calls `setCurrentSession(sessionName)`, and `setCurrentSession(null)` when the player
leaves, so the next `checkJoin` allows another room.

A lobby that shows how busy the game is and who is in a room before joining:

```ts
// multiplayer-three.ts — a ThreeJS game's lobby: how busy the game is, whether a room takes players, who is in it, then
// the join through the toolkit's networking with the hand-over from the Discord Game Client. The ThreeJS scene is not touched:
// the client works beside any engine, and never connects to the game server itself.

import { createGameClient, type GameClient, type GameClientResult, type RoomMember } from "@codewrx/discord-game-client";
import { multiplayer, type GameServerConnection, type OnlineCount } from "@codewrx/discord-game-client/multiplayer";
import { signIn } from "@codewrx/discord-game-client/sign-in";

/**
 * The part of the toolkit's networking runner this example uses. In the game it is the real runner; the Discord Game Client
 * never imports the toolkit.
 */
interface NetworkRunnerLike {
    /**
     * Connects and creates or joins a session.
     * @param args The start arguments.
     * @returns Whether the runner started.
     */
    startGame(args: {
        gameMode: number;
        sessionName: string;
        authToken: string;
        gameId: string;
        config: { serverUrl: string };
    }): Promise<{ ok: boolean; errorMessage: string | null }>;
    /**
     * Leaves the session and disconnects.
     * @returns Nothing.
     */
    shutdown(): Promise<void>;
}

/** The toolkit's `GameMode.Shared`: every player simulates what they own. */
const SHARED_GAME_MODE: number = 1;

/** The game's one client, made from its public settings (`src/config/game-backend.json`). */
const client: GameClient = createGameClient({
    gameId: "space-dogfight",
    supabaseUrl: "https://abcdefghijklmnop.supabase.co",
    publishableKey: "sb_publishable_0123456789abcdef",
    gameServerUrl: "wss://game.example.com",
});

/** The lobby's line of how busy the game is. */
const onlineLine: HTMLElement = document.querySelector<HTMLElement>("#online") ?? document.createElement("p");

/** The lobby's list of players in the chosen room. */
const memberList: HTMLElement = document.querySelector<HTMLElement>("#members") ?? document.createElement("ul");

/**
 * Shows how many players are online and how many rooms anyone can join.
 * @returns Nothing.
 */
async function showOnline(): Promise<void> {
    const answer: GameClientResult<OnlineCount> = await multiplayer(client).online();
    onlineLine.textContent =
        answer.status === "ok" ? `${answer.value.players} pilots online in ${answer.value.publicRooms} open rooms` : answer.message;
}

/**
 * Shows who is in a room. Only the room's members may ask, so it is shown once the player is in.
 * @param sessionName The room's session name.
 * @returns Nothing.
 */
async function showMembers(sessionName: string): Promise<void> {
    const answer: GameClientResult<RoomMember[]> = await multiplayer(client).members(sessionName);
    memberList.replaceChildren();
    if (answer.status !== "ok") return;
    for (const member of answer.value) {
        const item: HTMLLIElement = document.createElement("li");
        item.textContent = member.displayName;
        memberList.append(item);
    }
}

/**
 * Joins a room that is open and has a free seat.
 * @param runner The game's networking runner.
 * @param sessionName The room to join.
 * @returns True when the runner joined.
 */
export async function joinRoom(runner: NetworkRunnerLike, sessionName: string): Promise<boolean> {
    const joinCheck: GameClientResult<void> = await multiplayer(client).checkJoin(sessionName);
    if (joinCheck.status !== "ok") {
        // `roomClosed`, `roomFull` or `alreadyInRoom`, with a sentence to show.
        onlineLine.textContent = joinCheck.message;
        return false;
    }
    let handOver: GameClientResult<GameServerConnection> = await multiplayer(client).connection();
    if (handOver.status === "refused" && handOver.reason === "signInRequired") {
        await signIn(client).withDiscord({ mode: "popup" });
        handOver = await multiplayer(client).connection();
    }
    if (handOver.status !== "ok") {
        onlineLine.textContent = handOver.message;
        return false;
    }
    const { authToken, gameId, serverUrl } = handOver.value;
    const started: { ok: boolean; errorMessage: string | null } = await runner.startGame({
        gameMode: SHARED_GAME_MODE,
        sessionName,
        authToken,
        gameId,
        config: { serverUrl },
    });
    if (!started.ok) return false;
    multiplayer(client).setCurrentSession(sessionName);
    await showMembers(sessionName);
    return true;
}

/**
 * Leaves the room and tells the client.
 * @param runner The game's networking runner.
 * @returns Nothing.
 */
export async function leaveRoom(runner: NetworkRunnerLike): Promise<void> {
    await runner.shutdown();
    multiplayer(client).setCurrentSession(null);
    memberList.replaceChildren();
    await showOnline();
}

void showOnline();
```

### Testing it

- With an empty `game-backend.json`, build the game: no menu shows and the page sends nothing to Supabase.
- Set up the Game Backend (with a game server) in the App Builder, run the game and open the menu: sign in, save, post a
  score, buy a test item with a test card, then Join a room — the capsule scene opens and joins
  `three-template-sample`. Open a second tab to see a second player.

<a id="game-client-platform-web"></a>

## Web pages

The Discord Game Client works on any web page, with or without a game on it: the game's website, a tournament page, a page
that sells a season pass. A page that is built with a bundler imports only the parts it uses
(see [the leaderboard page recipe](#game-client-recipe-web-page-without-a-game)); a plain HTML page loads the script-tag build:

```html
<script src="https://unpkg.com/@codewrx/discord-game-client/dist/codewrx-discord-game-client.iife.js"></script>
```

It puts the client and every part on `window.CodewrxGameClient`: `createGameClient`, `signIn`, `access`, `profile`,
`saves`, `leaderboards`, `shop`, `friendsAndInvites`, `multiplayer` and `voice`. Every call answers the same
`GameClientResult` as the module build.

### How the page works

- **Same settings as the game.** Create the client from the game's `src/config/game-backend.json` (the game ID,
  Supabase address and publishable key — all public). `gameServerUrl` is not needed on a page without a game.
- **Signing in returns to the page.** `signIn(client).withDiscord()` goes to Discord and comes back to the page's own
  address, signed in. On the game's own site the page shares the game's sign-in.
- **Reading needs no sign-in.** The board's best scores show for every visitor; saving, posting a score and buying need
  a signed-in player.
- **Drawn on events, not in a loop.** The page draws when it opens, when a button is pressed and when the `signedIn` /
  `signedOut` events fire. No `requestAnimationFrame`, no timer.

### In a codewrx template

The pages of every codewrx template (BabylonJS, ThreeJS, Phaser, Unity, Unreal and Generic Engine) already have a
sign-in button: `src/components/PlayerSignIn.tsx`, bottom right on every page but the game. Signed in, it shows the
player's avatar and name; its menu has High scores (the top 5 of the game's first board) and Sign out. It shows while the game signs in
with CODEWRX: once `"enabled"` is `true` in the settings file and the App Builder has written the game's key into
`src/config/game-backend.json`. The templates ship `"enabled": false`, the first field of that file: CODEWRX game services are off, the template's client is
`null`, the button is not shown and nothing is sent, until you set it to `true` and save. A missing `enabled` reads as off.

### The sample page

A page that signs in, shows a leaderboard, saves, posts a score and buys a test item:

```html
<!doctype html>
<!--
  web-page.html — a plain web page with no game and no bundler: the script-tag build of the Discord Game Client
  (`window.CodewrxGameClient`) signs a player in with Discord, shows a leaderboard's best scores, saves, posts a score
  and buys a test item. It draws only when something happens (the page opens, a button is pressed, the player signs in
  or out) — there is no frame loop.
-->
<html lang="en">
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>My Kart Racer — online</title>
    <style>
      body { max-width: 560px; margin: 40px auto; padding: 0 16px; font: 15px/1.5 system-ui, sans-serif; color: #1d1b24; }
      button { min-height: 36px; margin: 0 6px 6px 0; padding: 0 14px; border: 0; border-radius: 8px; color: #fff; background: #5865f2; font: inherit; cursor: pointer; }
      button[hidden] { display: none; }
      table { width: 100%; border-collapse: collapse; }
      td { padding: 6px 4px; border-bottom: 1px solid #e4e2ea; }
      #status { min-height: 1.5em; color: #5b5866; }
    </style>
  </head>
  <body>
    <h1>My Kart Racer</h1>
    <p id="player">Not signed in</p>
    <p>
      <button type="button" id="sign-in">Sign in with Discord</button>
      <button type="button" id="sign-out" hidden>Sign out</button>
    </p>
    <p id="player-actions" hidden>
      <button type="button" id="save">Save</button>
      <button type="button" id="post-score">Post a score</button>
      <button type="button" id="buy">Buy a test item</button>
    </p>
    <p id="status" role="status"></p>

    <h2>Best laps</h2>
    <table>
      <tbody id="scores"></tbody>
    </table>

    <script src="https://unpkg.com/@codewrx/discord-game-client/dist/codewrx-discord-game-client.iife.js"></script>
    <script>
      /** The Discord Game Client's calls, put on the page by the script-tag build. */
      const { createGameClient, signIn, leaderboards, saves, shop } = window.CodewrxGameClient;

      /** The leaderboard the page shows and posts to. */
      const BOARD_ID = 'lap-time';

      /** The save slot the page writes. */
      const SAVE_SLOT = 'web';

      /** The score the page posts: a lap time in milliseconds. */
      const SAMPLE_SCORE = 61250;

      /** How many of the board's best scores the page shows. */
      const TOP_SCORE_COUNT = 10;

      /** The game's one client, made from its public settings (`src/config/game-backend.json`). */
      const client = createGameClient({
        gameId: 'my-kart-racer',
        supabaseUrl: 'https://abcdefghijklmnop.supabase.co',
        publishableKey: 'sb_publishable_0123456789abcdef',
      });

      const playerLine = document.querySelector('#player');
      const statusLine = document.querySelector('#status');
      const scoreRows = document.querySelector('#scores');
      const signInButton = document.querySelector('#sign-in');
      const signOutButton = document.querySelector('#sign-out');
      const playerActions = document.querySelector('#player-actions');

      /**
       * Shows who is playing and the buttons that need a signed-in player.
       * @param {{ displayName: string } | null} player The player, or null when signed out.
       */
      function showPlayer(player) {
        playerLine.textContent = player === null ? 'Not signed in' : `Signed in as ${player.displayName}`;
        signInButton.hidden = player !== null;
        signOutButton.hidden = player === null;
        playerActions.hidden = player === null;
      }

      /**
       * Fills the table with the board's best scores. Reading needs no sign-in.
       * @returns {Promise<void>}
       */
      async function showTopScores() {
        const answer = await leaderboards(client).top(BOARD_ID, { limit: TOP_SCORE_COUNT });
        scoreRows.replaceChildren();
        if (answer.status !== 'ok') {
          statusLine.textContent = answer.message;
          return;
        }
        for (const entry of answer.value) {
          const row = document.createElement('tr');
          for (const text of [`#${entry.rank}`, entry.displayName, (entry.score / 1000).toFixed(3) + ' s']) {
            const cell = document.createElement('td');
            cell.textContent = text;
            row.append(cell);
          }
          scoreRows.append(row);
        }
      }

      /**
       * Saves the page's slot, passing the revision last read so a save from another device is never overwritten.
       * @returns {Promise<string>} The sentence to show.
       */
      async function saveProgress() {
        const stored = await saves(client).read(SAVE_SLOT);
        const isNewSlot = stored.status === 'refused' && stored.reason === 'notFound';
        if (stored.status !== 'ok' && !isNewSlot) return stored.message;
        const expectedRevision = stored.status === 'ok' ? stored.value.revision : null;
        const answer = await saves(client).write(SAVE_SLOT, { visitedAt: new Date().toISOString() }, expectedRevision);
        return answer.status === 'ok' ? `Saved (revision ${answer.value.revision}).` : answer.message;
      }

      /**
       * Posts the sample lap time, then shows the board again.
       * @returns {Promise<string>} The sentence to show.
       */
      async function postScore() {
        const answer = await leaderboards(client).post(BOARD_ID, SAMPLE_SCORE);
        if (answer.status !== 'ok') return answer.message;
        await showTopScores();
        return answer.value.rank === null ? 'Score posted.' : `Score posted — rank ${answer.value.rank}.`;
      }

      /**
       * Buys the game's first item on sale; in test mode the Pay Station takes Xsolla's test cards.
       * @returns {Promise<string>} The sentence to show.
       */
      async function buyTestItem() {
        const products = await shop(client).listProducts();
        if (products.status !== 'ok') return products.message;
        const testItem = products.value.find((product) => product.isForSale && product.kind === 'item');
        if (testItem === undefined) return 'The shop has no item on sale yet.';
        const answer = await shop(client).buy(testItem.productId);
        if (answer.status !== 'ok') return answer.message;
        return answer.value.outcome === 'success' ? `${testItem.name} bought.` : `The Pay Station closed (${answer.value.outcome}).`;
      }

      /**
       * Runs one button's action and shows its sentence.
       * @param {() => Promise<string>} action The action.
       */
      async function runAction(action) {
        statusLine.textContent = 'Working…';
        statusLine.textContent = await action();
      }

      signInButton.addEventListener('click', () => void runAction(async () => {
        const answer = await signIn(client).withDiscord();
        return answer.status === 'ok' ? `Welcome, ${answer.value.displayName}.` : answer.message;
      }));
      signOutButton.addEventListener('click', () => void runAction(async () => {
        const answer = await signIn(client).signOut();
        return answer.status === 'ok' ? 'Signed out.' : answer.message;
      }));
      document.querySelector('#save').addEventListener('click', () => void runAction(saveProgress));
      document.querySelector('#post-score').addEventListener('click', () => void runAction(postScore));
      document.querySelector('#buy').addEventListener('click', () => void runAction(buyTestItem));

      client.on('signedIn', ({ player }) => showPlayer(player));
      client.on('signedOut', () => showPlayer(null));
      void signIn(client).current().then((answer) => showPlayer(answer.status === 'ok' ? answer.value : null));
      void showTopScores();
    </script>
  </body>
</html>
```

### Testing it

- Open the page signed out: the board's best scores show, and the player buttons are hidden.
- Sign in with Discord: the page comes back with your name and the Save, Post a score and Buy a test item buttons.
- Buy with one of Xsolla's test cards while the shop is in test mode (see [Testing purchases](#game-client-testing-purchases)).

<a id="game-client-platform-unity"></a>

## Unity games

A Unity WebGL game runs in a frame of the codewrx Unity template's page, and the Discord Game Client runs in that page. The
game reaches it through the web message bus it already uses: `CodewrxGameClient.Call` posts `gameClient:call`, the
page's Discord Game Client runs the call, and the answer comes back as `gameClient:result`. The game never talks to Supabase
itself, and the page needs nothing but its Game Backend settings.

### What is already in place

| Where | What it does |
|---|---|
| Template `src/config/game-backend.json` and `src/config/gameClient.ts` | The game's public settings and its one client, `null` while `"enabled": false` turns CODEWRX game services off. |
| Template `src/messaging/GameClientBridge.ts` | `startGameClientBridge(bus, gameClient)`, started by `src/unity/system/unity.tsx` with the frame's bus. It answers the game's calls and forwards the client's events. |
| Template `src/components/PlayerSignIn.tsx` | The default sign-in button and player chip, bottom right, shown on every page but the game while the game signs in with CODEWRX. Signed in, it shows the player's avatar and name; its menu has High scores (the top 5 of the game's first board) and Sign out. It uses the client the bridge serves, so a sign-in from the chip reaches the game as `signedIn`, and a sign-in from the game updates the chip. |
| Package `com.codewrx.webmessagebus`, `Runtime/CodewrxGameClient.cs` | `CodewrxGameClient.Call(part, method, params arguments)` and the `EventReceived` event. |
| Test project `Assets/Samples/GameClientSample/` | The sample: `GameClientSampleMenu` (sign in, save, post a score, buy a test item, join a room) and `Editor/GameClientSampleSceneBuilder`, which makes its scene. |

The template ships with CODEWRX game services off (`"enabled": false`, the first field of `src/config/game-backend.json`).
Set it to `true` and save the file to use them. Sign-in is then on as soon as the App Builder writes the project's game key into the same file
(`playerServices`), a moment later: sign-in and leaderboards work through CODEWRX with or without a
Game Backend, and the sign-in button shows. While it is `false`, the client is `null`, the sign-in button is not shown, and every call answers `refused` `notConfigured`, so you can build your own services. A missing `enabled` reads as off. The settings file is the
only place the client's settings come from.


### Calling the client

`Call` takes the part, the method and the method's arguments, exactly as the page would call them; each argument is
sent as JSON. It answers a `GameClientResult` and never throws:

| Field | What it holds |
|---|---|
| `status` | `ok`, `refused` or `notSent` |
| `reason` | why a call was refused, for example `signInRequired` |
| `message` | a sentence to show the player when the call did not succeed |
| `valueJson` | the value as JSON text; read it with `ReadValue<T>()` |

```csharp
using Codewrx.Messaging;

GameClientResult posted = await CodewrxGameClient.Call("leaderboards", "post", "lap-time", 61250);
if (!posted.IsOk) statusText.text = posted.message;

GameClientResult stored = await CodewrxGameClient.Call("saves", "read", "slot-1");
SaveSlot slot = stored.ReadValue<SaveSlot>();   // your own class with the fields you need: revision, data …
```

The parts and methods are the page's: `signIn`, `access`, `profile`, `saves`, `friendsAndInvites`, `leaderboards`,
`shop`, `multiplayer`, `voice`, and `client` for `services()`. An option object is a dictionary:
`CodewrxGameClient.Call("signIn", "withDiscord", new Dictionary<string, object> { ["mode"] = "popup" })`. A part or
method the client does not have is refused `invalidRequest`.

Events arrive on `CodewrxGameClient.EventReceived` with their name (`signedIn`, `signedOut`, `purchased`,
`entitlementsChanged`, `sessionChanged`) and their data as JSON text:

```csharp
CodewrxGameClient.EventReceived += (eventName, dataJson) =>
{
    if (eventName == "entitlementsChanged") _ = RefreshInventory();
};
```

### The sample

`GameClientSampleMenu` builds a small uGUI menu once and changes its text only when a call answers or an event
arrives — nothing runs per frame. Its buttons:

| Button | Calls |
|---|---|
| Sign in with Discord | `signIn.withDiscord({ mode: 'popup' })`, so the game keeps running while the player signs in |
| Save | `saves.read('sample')`, then `saves.write('sample', data, revision)` with the revision read |
| Post a score | `leaderboards.post('lap-time', 61250)` |
| Buy a test item | `shop.listProducts()`, then `shop.buy(productId)` on the first item for sale (test mode takes Xsolla's test cards) |
| Join a room | `multiplayer.checkJoin('sample-room')`, `multiplayer.connection()`, then `multiplayer.setCurrentSession('sample-room')` |

`connection()` answers `{ serverUrl, authToken, gameId }`: pass them to the game's own networking to join the room.
Call `setCurrentSession(null)` when the player leaves.

Build it from the terminal: make the scene the build's only scene with
`Codewrx.Samples.Editor.GameClientSampleSceneBuilder.UseAsBuildScene`, then build the WebGL player
(`UnityToolkit/Tools/build-webgl.sh`).

### Testing it

- In the Editor there is no page: calls wait. Answer one by hand with the bus's loopback
  (`WebMessageBus.Inject`) to test a screen.
- In the template, open the WebGL build on `/play` with an empty `game-backend.json`: every button answers that the
  game has no Game Backend yet.
- Set up the Game Backend in the App Builder and try each button: the menu shows the page's answer.

<a id="game-client-platform-unreal"></a>

## Unreal games

An Unreal Engine Wasm game runs in a frame of the codewrx Unreal template's page, and the Discord Game Client runs in that
page. The game reaches it through the UnrealToolkit web message bus: the `UCodewrxGameClient` subsystem posts
`gameClient:call`, the page's Discord Game Client runs the call, and the answer comes back as `gameClient:result`. The game
never talks to Supabase itself.

### What is already in place

| Where | What it does |
|---|---|
| Template `src/config/game-backend.json` and `src/config/gameClient.ts` | The game's public settings and its one client, `null` while `"enabled": false` turns CODEWRX game services off. |
| Template `src/messaging/GameClientBridge.ts` | `startGameClientBridge(bus, gameClient)`, started by `src/unreal/system/unreal.tsx` with the frame's bus. It answers the game's calls and forwards the client's events. |
| Template `src/components/PlayerSignIn.tsx` | The default sign-in button and player chip, bottom right, shown on every page but the game while the game signs in with CODEWRX. Signed in, it shows the player's avatar and name; its menu has High scores (the top 5 of the game's first board) and Sign out. It uses the client the bridge serves, so a sign-in from the chip reaches the game as `signedIn`, and a sign-in from the game updates the chip. |
| Plugin `UnrealToolkit`, `CodewrxGameClient.h` / `.cpp` | `UCodewrxGameClient`, a game instance subsystem: the `Call` node and the `On Game Client Event` event. |

The template ships with CODEWRX game services off (`"enabled": false`, the first field of `src/config/game-backend.json`).
Set it to `true` and save the file to use them. Sign-in is then on as soon as the App Builder writes the project's game key into the same file
(`playerServices`), a moment later: sign-in and leaderboards work through CODEWRX with or without a
Game Backend, and the sign-in button shows. While it is `false`, the client is `null`, the sign-in button is not shown, and every call answers `refused` `notConfigured`, so you can build your own services. A missing `enabled` reads as off. The settings file is the
only place the client's settings come from.


### Calling the client

In Blueprint, get the subsystem with **Get Discord Game Client** and use **Call**:

| Pin | What it takes |
|---|---|
| Part | `signIn`, `access`, `profile`, `saves`, `friendsAndInvites`, `leaderboards`, `shop`, `multiplayer`, `voice` or `client` |
| Method | the part's method, for example `read` |
| Arguments Json | the arguments as a JSON array, for example `["sample"]`; empty for none |
| Callback | an event with one `Discord Game Client Result` input |

The result has `Status` (`ok`, `refused`, `notSent`), `Reason`, `Message` (a sentence to show the player) and
`Value Json`; read fields from `Value Json` with **Parse Web Message JSON** and **Get Field**. Arguments that are not a
JSON array are refused `invalidRequest` at once, as is a part or method the client does not have.

In C++:

```cpp
#include "CodewrxGameClient.h"

FOnGameClientResult OnPosted;
OnPosted.BindDynamic(this, &AMyRaceHud::HandleScorePosted);   // a UFUNCTION taking const FGameClientResult&
UCodewrxGameClient::Get(this)->Call(TEXT("leaderboards"), TEXT("post"), TEXT("[\"lap-time\", 61250]"), OnPosted);
```

Bind **On Game Client Event** for `signedIn`, `signedOut`, `purchased`, `entitlementsChanged` and `sessionChanged`;
its `Data Json` is the event's data as JSON text.

### The sample

The sample level `GameClientSample` has one Blueprint menu (UMG) with five buttons. Each is one **Call**:

| Button | Part · Method · Arguments Json |
|---|---|
| Sign in with Discord | `signIn` · `withDiscord` · `[{"mode":"popup"}]` |
| Save | `saves` · `read` · `["sample"]`, then `saves` · `write` · `["sample", {"level":1}, <revision or null>]` |
| Post a score | `leaderboards` · `post` · `["lap-time", 61250]` |
| Buy a test item | `shop` · `listProducts` · empty, then `shop` · `buy` · `["<productId>"]` |
| Join a room | `multiplayer` · `checkJoin` · `["sample-room"]`, then `multiplayer` · `connection` · empty |

`connection` answers `{ serverUrl, authToken, gameId }` for the game's networking; call `multiplayer` ·
`setCurrentSession` · `["sample-room"]` once joined and `[null]` when the player leaves. The menu sets its text only in
the callbacks — no Tick, no binding that runs every frame.

### Testing it

- In the editor there is no page: calls wait. Answer one with the console command
  `WebMessageBus.Inject gameClient:result "{\"callId\":1,\"result\":{\"status\":\"ok\",\"value\":null}}"`.
- In the template, open the Wasm package on `/play` with an empty `game-backend.json`: every button answers that the
  game has no Game Backend yet.
- Set up the Game Backend in the App Builder and try each button.

<a id="game-client-reference"></a>

## Reference

Every call the Discord Game Client exports, with the first sentence of its documentation. This page is generated from the code
by `npm run docs:sync`: change the JSDoc in `src/`, not this page.

Every call of a part, and `client.services()`, resolves to a `GameClientResult` — `ok`, `refused` or `notSent` —
and never throws. [Start here](#game-client-start-here) explains the three answers.

### `@codewrx/discord-game-client`

Source: `src/index.ts`

| Call | What it does |
|---|---|
| `createGameClient(settings)` | Creates the client. |
| `client.services()` | Which parts can work. |
| `client.on(eventName, listener)` | Listens to one event. |
| `client.accessToken()` | The current Supabase access token, handed to the game server. |
| `client.dispose()` | Stops listening to sign-in changes and forgets the client; the next `createGameClient` makes a new one. |
| `isValidGameId(candidate)` | Checks a game ID exactly as given: nothing is lowered or trimmed. |

### `@codewrx/discord-game-client/access`

Source: `src/parts/access.ts`

| Call | What it does |
|---|---|
| `access(client)` | Gives the access part of a Discord Game Client. |
| `access(client).canPlay()` | Asks whether the current player (or a guest) may play. |
| `access(client).requirePlay()` | Makes sure the player may play: signs in with Discord first when the play mode needs it, then refuses with the check's reason (`notAllowedToPlay`, `notOnInviteList` …) when the player still may not play. |

### `@codewrx/discord-game-client/friends-and-invites`

Source: `src/parts/friends-and-invites.ts`

| Call | What it does |
|---|---|
| `friendsAndInvites(client, options?)` | Gives the friends-and-invites part of a Discord Game Client. |
| `friendsAndInvites(client, options).inviteLink(sessionName)` | Builds the invite link of a session: the game's current address with `cwxSession=<sessionName>`, plus `cwxInvite=<code>` when the session is protected (published as not visible). |
| `friendsAndInvites(client, options).shareInvite(sessionName)` | Shares a session's invite link: the device's share sheet when the browser has one, else the clipboard. |
| `friendsAndInvites(client, options).readInviteFromAddress()` | Reads an invite from the page's address (`?cwxSession=<name>&cwxInvite=<code>`) and removes it from the address, so a reload or a shared address does not join again. |
| `friendsAndInvites(client, options).discordFriends()` | Reads the player's Discord friends, inside a Discord Activity only. |
| `friendsAndInvites(client, options).openDiscordInviteDialog()` | Opens Discord's own invite dialog over the Activity, where the player picks friends to invite. |

### `@codewrx/discord-game-client/leaderboards`

Source: `src/parts/leaderboards.ts`

| Call | What it does |
|---|---|
| `leaderboards(client)` | Gives the leaderboards part of a Discord Game Client. |
| `leaderboards(client).listBoards()` | Lists the game's boards, by name, with the rules each ranks by. |
| `leaderboards(client).post(boardId, score, metadata?)` | Posts the signed-in player's score to a Casual board, in the board's own home. |
| `leaderboards(client).top(boardId, options?)` | Reads a board's best scores, best first; ties share a rank. |
| `leaderboards(client).aroundMe(boardId, options?)` | Reads the scores just above and below the signed-in player's own on the current season. |
| `leaderboards(client).mine(boardId)` | Reads the signed-in player's own score on the current season. |
| `leaderboards(client).flushPendingScores()` | Sends the scores kept on this device for the signed-in player, oldest first, each to its board's home. |

### `@codewrx/discord-game-client/multiplayer`

Source: `src/parts/multiplayer.ts`

| Call | What it does |
|---|---|
| `multiplayer(client)` | Gives the multiplayer part of a Discord Game Client. |
| `multiplayer(client).connection()` | Gives what the game's networking needs to join the game server: its address, the player's token and the game ID. |
| `multiplayer(client).online()` | Reads how many players are online in this game and how many sessions anyone can join. |
| `multiplayer(client).session(sessionName)` | Reads whether a session exists, still takes players, and has a free seat. |
| `multiplayer(client).checkJoin(sessionName)` | Checks a join before the game makes it: refused `alreadyInRoom` while the game is in another session, `roomClosed` when the session does not exist or is not open, `roomFull` when every seat is taken. |
| `multiplayer(client).members(sessionName)` | Lists the players in a session. |
| `multiplayer(client).joinOptionsForInvite(invite)` | Turns an invite into the options of a join: the session's name and, for a protected session, its invite code. |
| `multiplayer(client).setCurrentSession(sessionName)` | Remembers the session the game is in, so `checkJoin` can refuse a second one, and emits `sessionChanged`. |

### `@codewrx/discord-game-client/profile`

Source: `src/parts/profile.ts`

| Call | What it does |
|---|---|
| `profile(client)` | Gives the profile part of a Discord Game Client. |
| `profile(client).read()` | Reads the signed-in player's profile in this game. |
| `profile(client).writeGameData(data)` | Replaces the game's own data for the player (at most 16 KB as JSON; more is refused `limitReached`). |
| `profile(client).deleteMyAccount()` | Deletes the player's account and everything the game keeps about them, then signs out: the account in the game's Game Backend, and on CODEWRX Player Services the player's agreement to share their Discord name with this game, their sessions and their simple-board scores, so their next sign-in asks again. |

### `@codewrx/discord-game-client/saves`

Source: `src/parts/saves.ts`

| Call | What it does |
|---|---|
| `saves(client)` | Gives the saves part of a Discord Game Client. |
| `saves(client).write(slot, data, expectedRevision)` | Writes one of the player's save slots. |
| `saves(client).read(slot)` | Reads one of the player's save slots. |
| `saves(client).list()` | Lists the player's save slots in this game, by name, without their data. |
| `saves(client).remove(slot)` | Deletes one of the player's save slots. |

### `@codewrx/discord-game-client/shop`

Source: `src/parts/shop.ts`

| Call | What it does |
|---|---|
| `shop(client)` | Gives the shop part of a Discord Game Client. |
| `shop(client).listProducts()` | Lists the game's products, by name, with their prices; products taken off sale are listed with `isForSale` false. |
| `shop(client).buy(productId, options?)` | Buys a product: the Game Backend starts a checkout, then Xsolla's Pay Station opens over the game (`overlay`, the default) or in a window (`popup`). |
| `shop(client).owned()` | Reads what the signed-in player owns in this game: items with their quantity, and subscriptions with whether they are active. |
| `shop(client).isOwned(productId)` | Whether the signed-in player owns a product: an item with a quantity above zero, or an active subscription. |
| `shop(client).isSubscribed(productId)` | Whether the signed-in player's subscription to a product is active and its paid period not over. |

### `@codewrx/discord-game-client/sign-in`

Source: `src/parts/sign-in.ts`

| Call | What it does |
|---|---|
| `signIn(client)` | Gives the sign-in part of a Discord Game Client. |
| `signIn(client).withDiscord(options?)` | Signs the player in with Discord in a browser. |
| `signIn(client).withDiscordActivity(code)` | Signs the player in inside a Discord Activity: the kit's function exchanges the Activity's `code` (from the Embedded App SDK's `authorize`) and answers a one-time token, which this redeems for a session. |
| `signIn(client).signOut()` | Signs the player out of this game on this device; every tab of the game hears it. |
| `signIn(client).current()` | Answers who is playing, after a sign-in that is still finishing. |

### `@codewrx/discord-game-client/voice`

Source: `src/parts/voice.ts`

| Call | What it does |
|---|---|
| `voice(client)` | Gives the voice part of a Discord Game Client. |
| `voice(client).channel(sessionName)` | Reads the Discord voice channel of a game room: its state, its name, its invite once ready, and whether this player may start it. |
| `voice(client).startVoice(sessionName)` | Starts (or retries) the game room's voice channel. |
| `voice(client).openInDiscord(sessionName)` | Opens the game room's voice channel in Discord, in a new tab. |
