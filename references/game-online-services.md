# Game Online Services: `game-backend.json`, CODEWRX Player Services and the Game Backend

Read this before adding sign-in, leaderboards, saves, profiles, a shop or multiplayer to a web game on the CODEWRX
platform (the App Builder at codewrx.ai and its starter templates), and before touching
`src/config/game-backend.json`. It explains which parts need no setup and which need the developer's own backend.

Every call, answer and recipe of the client is in [`game-client.md`](game-client.md) (the Discord Game Client
docs). Multiplayer gameplay is in [`networking.md`](networking.md).

---

## 1. The rules (read these first)

1. **Every starter ships with CODEWRX game services off: `"enabled": false`.** When the user asks for sign-in, a
   leaderboard or any other CODEWRX online feature, **you** set it to `true` in `src/config/game-backend.json`. That
   one edit is all the setup sign-in and up to five simple leaderboards need: once the file is saved, the App Builder
   writes the game's key and makes the boards. Leave it `false` while the game uses none of them. Never send the user to a panel, Supabase, Discord or any server to get them. Never ask for a Discord
   Client ID, Client Secret, bot token or Supabase key for them.
2. **`src/config/game-backend.json` is the only source of the game's online settings.** Never add an environment
   variable, a `.env` entry, a Vite `envPrefix` or a switch for sign-in or leaderboards, and never put client
   settings anywhere else. Its one switch is `enabled` (section 4). Every value in the file is public.
3. **You edit only `enabled` and `defaultLeaderboards`.** The App Builder and its **Game Services** panel write every other field. Never write `playerServices`,
   never reorder the fields, never remove one, and never add new ones.
4. **Game code never creates boards, tables, products or grants.** Boards come from `defaultLeaderboards` or the
   Game Services panel, Game Backend tables from the panel's kit, and purchases are granted only by Xsolla's paid message.
   Never call Supabase directly and never write a client of your own: use `@codewrx/discord-game-client`.
5. **Send the user to the Game Services panel only for what needs a Game Backend**: more than 5 boards, Competitive
   boards, seasons or resets, cloud saves, profiles, who can play, a shop, multiplayer rooms or voice. Say which one
   the game needs and which panel section sets it up.
6. **`gameClient` can be `null`**, and it is in every new game, because the services start off. Always check it before
   calling a part of the client.
7. **Once it is on, leave it on** unless the user asks to run their own services. Never set it to `false` to "fix"
   sign-in, a `null` `gameClient` or a missing board: `false` turns every CODEWRX game service off, sign-in included.

---

## 2. Three layers

| Layer | Gives the game | Set up by |
|---|---|---|
| **CODEWRX Player Services** | Discord sign-in; up to 5 simple leaderboards (Casual, never reset). | Nobody. CODEWRX runs it for every game whose `enabled` is on. |
| **Game Backend** | Profiles, cloud saves, who can play, custom and Competitive leaderboards with seasons, the shop (Xsolla). | The developer: their own Supabase project, from the **Game Services** panel. Needs an active monthly CODEWRX plan. |
| **Game server** | Multiplayer rooms and voice rooms. | The developer: a game server holding their `CODEWRX_API_KEY`. |

| The user wants… | You do | The user sets up |
|---|---|---|
| Discord sign-in | Set `"enabled": true`; the starter then shows its sign-in button. Use the client for anything more. | Nothing |
| A high-score board, or up to 5 boards | Set `"enabled": true`, write `defaultLeaderboards`, then post and read by `boardId`. | Nothing |
| More than 5 boards, Competitive boards, seasons or resets | Use the client's leaderboards part with the custom boards' IDs. | A Game Backend; boards in **Game Services ▸ Leaderboards** |
| Cloud saves, profiles, who can play | Use the client's `saves`, `profile` or `access` part. | A Game Backend (**Game Services ▸ Supabase**) |
| A shop or in-app purchases | Use the client's `shop` part. | A Game Backend plus their own Xsolla keys and products (**Game Services ▸ Shop**) |
| Multiplayer rooms | The client's hand-over plus the toolkit's networking (`networking.md`). | A Game Backend plus a game server with their `CODEWRX_API_KEY` (**Game Services ▸ Multiplayer**) |
| Voice rooms | The client's `voice` part. | All of the above plus their own Discord bot and Discord server |
| A Discord Activity | See `game-client.md` *Sign-in*. | A Game Backend plus their own Discord application |

Every row needs `"enabled": true` first. Set it yourself; never ask the user to.

---

## 3. `src/config/game-backend.json`

Every starter ships this file:

```json
{
  "enabled": false,
  "version": 1,
  "gameId": null,
  "supabaseRef": null,
  "supabaseUrl": null,
  "publishableKey": null,
  "gameServerUrl": null,
  "services": [],
  "kitVersion": null,
  "playerServices": null,
  "defaultLeaderboards": [
    {
      "boardId": "high-score",
      "name": "High score"
    }
  ]
}
```

| Field | Layer | Written by | You may edit | Meaning |
|---|---|---|---|---|
| `enabled` | CODEWRX (all of it) | the template; the App Builder adds `true` to an older file | **yes**: `true` when the game needs a CODEWRX online feature; `false` only when the user asks for their own services | The one switch: `true` or `false` (section 4). Starters ship `false`. Always the first field. |
| `version` | — | the template | no | Always `1`. |
| `gameId` | Game Backend | Game Services panel | no | The game's ID in its Game Backend; `null` without one. |
| `supabaseRef` | Game Backend | Game Services panel | no | The developer's Supabase project ref. |
| `supabaseUrl` | Game Backend | Game Services panel | no | The Supabase address the client calls. |
| `publishableKey` | Game Backend | Game Services panel | no | Supabase's publishable key. Public by design, never a secret key. |
| `gameServerUrl` | Game server | **Game Services ▸ Multiplayer** (it checks the address, then saves it) | no | The game server's address, or `null`. |
| `services` | Game Backend | Game Services panel | no | The Game Backend services set up (e.g. `["signIn", "access", "profiles"]`). |
| `kitVersion` | Game Backend | Game Services panel | no | The version of the kit installed in the developer's Supabase. CODEWRX sign-in with a Game Backend needs 9 or later. |
| `playerServices` | CODEWRX | App Builder, on project open | **never** | `{ gameKey, url }` (section 5). |
| `defaultLeaderboards` | CODEWRX | developer or you | **yes** | Up to 5 simple boards (section 7). |

The client reads `enabled`, `gameId`, `supabaseUrl`, `publishableKey`, `gameServerUrl` and `playerServices`. The
App Builder reads the rest. Before a Game Backend is set up, its fields are `null` / `[]` and, while
`enabled` is on, the game still has sign-in and simple leaderboards. There is no `signInProvider` field any more (section 6).

---

## 4. `enabled`: the one switch

```json
"enabled": true
```

The first field of the file, and the one switch for every CODEWRX game service. It is a boolean: only `true` turns
the services on, and a missing or malformed value reads as off. **Every starter ships `false`**, so a new game has no
CODEWRX services until it is set to `true`. The App Builder never turns it on or off by itself: in
an older file without the field, add `"enabled": true` as the first field to turn the services on.

| `enabled` | The game gets | The App Builder |
|---|---|---|
| `true` | CODEWRX sign-in with Discord, always. Up to 5 simple boards from `defaultLeaderboards`, with no setup. Extended services (custom leaderboards, saves, profiles, who can play, the Xsolla shop, multiplayer) once the developer sets up their own Supabase Game Backend and Xsolla account (sections 8 and 9). | Writes the game key, makes the boards, opens the **Game Services** panel and lists the project in **Settings ▸ Game Services**. |
| `false` (every starter ships it) | Nothing from CODEWRX: `gameClient` is `null`, the sign-in button is hidden and nothing is sent. The developer builds their own services. | Does nothing for the project: no game key is written, no boards are made (on open, on a save or before a publish), the ⋯ menu's **Game Services** row is disabled with *Off in src/config/game-backend.json*, the panel does not open (a `?backend=` link shows one notice naming the file), and the project is left out of **Settings ▸ Game Services**. |

- **Off changes nothing else in the file.** `playerServices`, `defaultLeaderboards` and the Game Backend's fields
  stay as they are, unused.
- **Turning it on takes effect** the next time the file is saved, with no reload: the key, the boards, the panel.
- **Extended services are reached only while it is on**, and they still need the developer's own Supabase and Xsolla
  accounts, exactly as before.
- **For you:** set it to `true` as soon as the user asks for sign-in, leaderboards or another CODEWRX online feature,
  and say that you did. Leave it `false` in a game that needs none of them, and never turn it on unasked. Set it back
  to `false` only when the user asks to run their own sign-in, leaderboards or
  backend instead of CODEWRX's, and tell them what it turns off. Never turn it off to "fix" sign-in, a `null`
  `gameClient` or a board that is not showing; section 10 has the real fixes.

---

## 5. `playerServices`: written for you

Ties the game to its CODEWRX account. It is `null` in every starter, and the App Builder writes it once
`enabled` is on: when the file is saved, or when the project opens:

```json
"playerServices": { "gameKey": "cwx-0a1b2c3d4e5f6g7h8i9j", "url": "https://codewrx.ai" }
```

| Field | Accepted values |
|---|---|
| `gameKey` | `cwx-` then exactly 20 lowercase letters or digits. Public, not a secret. The game's players and simple boards belong to it. |
| `url` | The App Builder that serves Player Services: `https://codewrx.ai` when hosted, `http://localhost:7773` on a local App Builder. Any `https://` address is accepted; `http://` only for `localhost`. |

- **Never write, copy or "fix" it.** A missing or malformed field makes the whole value read as `null`. A copied key
  hands one game's players and boards to another. A remix or imported project gets its own key on first open.
- **Local and hosted are separate.** Each App Builder writes its own `url` and keeps its own players and boards.
- **While it is `null`, the game has no online features**: `gameClient` is `null`, the sign-in button is hidden and
  nothing is sent (unless a Game Backend gives the client its own `gameId`). The fix is `"enabled": true` and the project
  open in the App Builder; it is never to write this field.
- **With `"enabled": false`, as in a new project, the App Builder never writes it.** A key already in the file stays,
  unused.
- **`null` is the right default.** A starter never ships a key.

---

## 6. Sign-in: always CODEWRX

While `enabled` is on, CODEWRX signs players in with Discord in every game. There is no other browser sign-in and no
setting to change it.

| Settings | Client | Default sign-in button |
|---|---|---|
| `"enabled": false` (a new project) | `null`; nothing is sent | hidden |
| No `playerServices` yet, no Game Backend | `null`; nothing is sent | hidden |
| `playerServices`, no Game Backend | The game key is the game ID; CODEWRX signs players in with Discord | shown |
| `playerServices`, Game Backend | The backend's `gameId`; CODEWRX signs in, then a signed statement opens the backend's session (kit 9+) | shown |

- The starters' `src/config/gameClient.ts` builds the client from this file alone and exports `gameClient` and
  `usesCodewrxSignIn` (true while `enabled` is on and the game key is present). `src/app.tsx` shows
  `src/components/PlayerSignIn.tsx` (bottom right: *Sign in with Discord*, then the player's avatar with **High
  scores** and **Sign out**) while `usesCodewrxSignIn && gameClient !== null`. Don't rebuild these; use them.
- **`signInProvider` is removed; the App Builder replaces it.** An older file's `signInProvider` (`"codewrx"` or
  `"developer"`) is ignored, and dropped the next time the App Builder writes the file. Such a file has no `enabled`,
  so its services are off until you add `"enabled": true` at the top. Never add `signInProvider` back. The developer's own Discord application no longer signs players in on the web.
- A game made before the starters moved to Discord Game Client 3.2.0 still passes `signInProvider: "codewrx"` in
  `gameClient.ts`. Client 3.1.1 needs that line; from 3.2.0 on it is ignored and can be deleted.
- A Discord Activity (`withDiscordActivity`, Game Backend only) still uses the developer's own Discord application; its
  Client ID, Client Secret and Activity URL mapping are under **Game Services ▸ Sign-in ▸ Advanced: Discord
  Activity**. See `game-client.md` *Sign-in*.
- A player ID is `discord:<Discord id>` with or without a Game Backend, so adding a Game Backend keeps the players'
  scores.

---

## 7. Simple leaderboards: `defaultLeaderboards`

Each board is a **top 10**: CODEWRX stores its ten best scores and nothing else, a platform limit with no setting. List
up to 5 boards and the App Builder makes them on CODEWRX Player Services by itself, while `enabled` is on. The
starters list one board but ship with `enabled` off, so set `"enabled": true` in the same edit.

### One entry

| Field | Required | Values | Default |
|---|---|---|---|
| `boardId` | yes | lowercase letters and digits joined by single dashes, at most 64 characters (`arcade-high`, `level-3-time`) | — |
| `name` | yes | 1 to 100 characters; what players see | — |
| `sortOrder` | no | `"high"` (bigger ranks first) or `"low"` (smaller ranks first: times, strokes, moves) | `"high"` |
| `scoreFormat` | no | `"number"`, or `"time"` (the score is in **milliseconds**) | `"number"` |
| `keep` | no | `"best"` or `"latest"`; `"total"` is refused (Game Backend boards only) | `"best"` |
| `minimumScore`, `maximumScore` | no | a number or `null`; a post outside them is refused | no limit |

Leave optional fields out when they are the default. Never write `kind` (simple boards are always Casual) or
`reset` (they never reset): such an entry is refused.

### Boards for common games

```json
{ "boardId": "high-score", "name": "High score" }
{ "boardId": "fastest-lap", "name": "Fastest lap", "sortOrder": "low", "scoreFormat": "time", "minimumScore": 20000 }
{ "boardId": "fewest-moves", "name": "Fewest moves", "sortOrder": "low", "minimumScore": 1 }
{ "boardId": "coins-total", "name": "Coins collected", "minimumScore": 0 }
{ "boardId": "last-run", "name": "Latest run", "keep": "latest" }
```

`coins-total` posts the running total the game keeps itself: a simple board cannot add up posts.

A game with modes gets one board per mode, and each run posts to its mode's board (e.g. `chomp-arcade-high` and
`chomp-rush-high`).

### The rules

- **At most 5 entries.** A longer list is refused whole. More boards, more than 10 scores a board, running totals, Competitive boards, seasons and resets need a
  Game Backend (custom boards, made in **Game Services ▸ Leaderboards**).
- **Unique IDs.** A duplicate is refused, and so is an ID a custom Game Backend board already uses.
- **A bad entry blocks nothing.** It is reported by its ID in **Game Services ▸ Leaderboards** and the others are made.
- **Empty or missing list:** nothing changes.
- **When boards are made:** on project open, about 1 second after the file is saved, and before a publish to
  `*.codewrx.games`, while `enabled` is on. You never call anything to make them.
- **Renaming** (`name`) always applies.
- **Rules** (`sortOrder`, `scoreFormat`, `keep`, limits) change only while the board has no scores. Otherwise the
  board keeps its rules and the panel says so; use a new `boardId` for new rules.
- **Taking a board out of the list deletes nothing.** The user archives it in **Game Services ▸ Leaderboards**, which
  deletes its scores. A listed, archived board is shown again, empty.
- **`high-score` vs `high-scores`.** The starters list `high-score` (*High score*). CODEWRX also gives every game an
  automatic `high-scores` board (with an **s**), which is archived while it is empty and unlisted, so the list gets
  all 5 places. Use the ID in the list.
- Editing or archiving a board in the panel writes the change back into the list.

### Posting and reading in game code

```ts
import { leaderboards } from "@codewrx/discord-game-client/leaderboards";
import { gameClient } from "../config/gameClient";

const boards = gameClient !== null ? leaderboards(gameClient) : null;

// When a run ends (needs a signed-in player):
const posted = await boards?.post("high-score", score, { level: 3 }); // metadata optional, at most 2 KB
if (posted?.status === "ok" && posted.value.queued) {
  // Offline: kept on the device and sent later (next sign-in or boards.flushPendingScores()).
} else if (posted?.status === "ok" && posted.value.rank === null) {
  // Not in the top 10: nothing was stored. Say so; never show "#null" or "offline".
} else if (posted?.status === "refused" && posted.reason === "signInRequired") {
  // A guest: keep their best on the device and invite them to sign in.
}

// For a leaderboard screen (anyone may read):
const top = await boards?.top("high-score", { limit: 10 });       // entries: { rank, playerId, displayName, avatarUrl, score, achievedAt }
const near = await boards?.aroundMe("high-score");                // signed in
const mine = await boards?.mine("high-score");                    // signed in; value null when not in the top 10
```

- Every call answers `{ status: "ok", value }`, `{ status: "refused", reason }` or `{ status: "notSent" }`, and never
  throws.
- `notFound` means the ID does not match a listed board, or the board was archived. `scoreOutOfRange` means the
  score is outside the limits. At most 30 posts a minute: post once per run, never every frame.
- Time boards take milliseconds (`61250` = 1:01.250).
- Keep the leaderboard screen event-driven (load on open, refresh after a post), with no frame loop.
- Unity and Unreal games call the page's client with `gameClient:call` (see `game-client.md`).

---

## 8. The Game Backend (the developer's own Supabase)

A Game Backend belongs to one project and lives in the **developer's own Supabase project**. CODEWRX sets it up and
checks the plan, and keeps none of its players' data.

- **Setup is the user's, in the panel** (it opens only while `enabled` is on): ⋯ project menu → **Game Services** →
  **Supabase**. They connect Supabase (sign-in
  page, kept for that browser session only), pick a Supabase project, name the game and press **Set up**. The
  panel installs the kit into their Supabase (`codewrx` and `codewrx_private` schemas, one `codewrx` Edge Function,
  a daily cron job) and writes `gameId`, `supabaseRef`, `supabaseUrl`, `publishableKey`, `services` and
  `kitVersion` into `game-backend.json`. **Never do any of this from code**, and never create tables, policies or
  functions in their Supabase.
- **It needs an active monthly CODEWRX plan.** Credits alone are not enough. When a plan ends, a 14-day notice
  starts, then the backend goes offline: calls answer `refused` `backendOffline`. Simple boards and CODEWRX sign-in
  are not affected.
- **Other panel sections:**
  - **Sign-in**: the game name players see and, with a Game Backend, **Advanced: Discord Activity** (the Discord
    application's Client ID and Secret, and the Activity URL mapping).
  - **Who can play**: *Anyone*, *Discord player* or *Discord Invite Only*.
  - **Players**: each player's saves, scores and purchases.
  - **Leaderboards**: simple and custom boards, each marked with its home. Custom boards are made with **New board**, or
    all at once with **Import boards** from a JSON file. When a game needs several custom boards, write that file for the
    user, e.g. `server/game-backend-boards.json`, and tell them to import it:
    `[{ "boardId": "fastest-lap", "name": "Fastest lap", "sortOrder": "low", "scoreFormat": "time", "reset": "weekly" }]`.
    Only `boardId` and `name` are required; the other fields are `sortOrder` (`high`, `low`), `scoreFormat` (`number`,
    `time`), `keep` (`best`, `latest`, `total`), `minimumScore`, `maximumScore`, `reset` (`never`, `daily`, `weekly`,
    `monthly`, `manual`) and `kind` (`casual`, `competitive`), the first value being the default. Any other field is
    refused. At most 200 boards a file; boards the game already has are left as they are.
  - **Shop**: section 9.
  - **Multiplayer**: checks the game server's address, for multiplayer rooms and voice.
  - **Use it in your game**: how to call the client from this project.
- **Game code uses the same client.** It routes each call to its home by itself: a custom board and a simple board
  are both read by `boardId`. A call that needs a Game Backend the game does not have answers `refused`
  `notConfigured`; handle it, and tell the user which panel section sets it up.
- **Kit version:** `kitVersion` older than the App Builder's kit shows *Update available* in the panel; the user
  updates it there. CODEWRX sign-in together with a Game Backend needs kit 9 or later (`updateRequired` otherwise).

---

## 9. The shop (Xsolla)

Needs a Game Backend **and** the developer's own Xsolla account. The user sets up their Xsolla keys and products in
**Game Services ▸ Shop**, which shows a checklist.

```ts
import { shop } from "@codewrx/discord-game-client/shop";
```

1. The game lists products (no sign-in needed) and calls `buy(productId)` for a signed-in player.
2. Xsolla's Pay Station opens over the game, and the player pays there.
3. Xsolla's paid message reaches the Game Backend, which grants the product.
4. The client sends `purchased` and `entitlementsChanged` within seconds, with no reload or polling.

- **The game never grants anything.** Unlock a product on `purchased` or the player's entitlements, never because
  the Pay Station reported `success`. A purchase is never kept on the device or retried.
- No Xsolla script is loaded in the page; never add one.
- **Test mode** is the default: Xsolla's test cards work and test orders grant products. **Real payments** turns
  on only in the panel, once every checklist item passes; after that, test orders grant nothing.
- Products, prices and IDs come from the panel (`productId`: letters, digits, `_`, `.`, `-`). Never hard-code
  prices.

The full calls and the shop-screen recipe are in `game-client.md` *Shop*, *Recipe: a shop screen*, *Testing
purchases* and *Go-live checklist*.

---

## 10. What to tell the user

| Situation | Say |
|---|---|
| You added sign-in or simple leaderboards | "I turned on CODEWRX game services for this project. Discord sign-in and the leaderboards are ready, with nothing for you to set up: the App Builder makes the boards from `src/config/game-backend.json`." |
| You changed `defaultLeaderboards` | Name the boards and their IDs, and say they appear in **Game Services ▸ Leaderboards** about a second after the file is saved. |
| The game needs saves, profiles, who can play or custom boards | "This needs a Game Backend (your own Supabase, with an active plan): ⋯ menu → **Game Services** → **Supabase** → **Set up**." |
| The game needs a shop | The above, then "add your Xsolla keys and products in **Game Services ▸ Shop**." |
| The game needs multiplayer rooms | A Game Backend plus a game server with their `CODEWRX_API_KEY`, checked in **Game Services ▸ Multiplayer**. |
| `gameClient` is `null` in the preview | If `"enabled"` is `false`: "CODEWRX game services are off for this project (`enabled` in `src/config/game-backend.json`)." That is normal in a new project. Turn it on when the user wants sign-in, leaderboards or another CODEWRX online feature. If it is on: "Open the project in the App Builder once; it gives the game its CODEWRX key." Never edit `playerServices`. |
| The ⋯ menu's **Game Services** row is disabled | "`enabled` is `false` in `src/config/game-backend.json`, so CODEWRX game services are off, as in every new project. I can turn them on for you." |
| The user wants their own sign-in, leaderboards or backend instead of CODEWRX's | Keep or set `"enabled": false`, and say that means no CODEWRX sign-in, simple boards or **Game Services** panel for this project. |

Never tell a user to create boards, set up Supabase, make a Discord application or edit `.env` for sign-in or
simple leaderboards.
