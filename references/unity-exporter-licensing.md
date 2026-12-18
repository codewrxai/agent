## Unity Exporter — Licensing

> Section numbers (§N) refer to [`unity-exporter-cli.md`](https://raw.githubusercontent.com/codewrxai/agent/main/references/unity-exporter-cli.md) unless the section is in this document.

### ⚠️ The Babylon Toolkit licence decides whether your export is interactive at all

**This is the single most consequential thing in this document, and it fails silently.**

The exporter checks `ToolkitManager.IsPro()` **per component**. Without a Pro licence the export still
succeeds, still writes a `.gltf`, still emits all the scene-level metadata — and **silently omits the native
Unity-system components and all physics**. No error. One line in the Editor log:

```
Pro Tools Disabled: Exporting standard community edition content
```

| | Community (no `license.json`, no codewrx key) | Pro |
|---|---|---|
| Geometry, materials, textures, lightmaps, probes | ✅ | ✅ |
| Scene metadata (skybox, IBL, fog, gravity, navigation) | ✅ | ✅ |
| `camera`, `light` components | ✅ | ✅ |
| Animation clips, skins, morph targets | ✅ | ✅ |
| **Script components** (`EditorScriptComponent`) | ✅ | ✅ |
| **Every `physics` and `collision` block** (Rigidbody, static colliders, CharacterController) | ❌ dropped | ✅ |
| **Animator** (`TOOLKIT.Animator`) | ❌ dropped | ✅ |
| **AudioSource** | ❌ dropped | ✅ |
| **NavMeshAgent** | ❌ dropped | ✅ |
| **CharacterController** | ❌ dropped | ✅ |
| **ParticleSystem** | ❌ dropped | ✅ |
| **LineRenderer / TrailRenderer / SpriteRenderer / TilemapRenderer** | ❌ dropped | ✅ |
| **Canvas / UIDocument** (UI) | ❌ dropped | ✅ |
| **Terrain** | ❌ dropped | ✅ |
| **VideoPlayer** | ❌ dropped | ✅ |
| **PostProcess volumes** (and URP default volumes) | ❌ dropped | ✅ |
| **LOD groups** | ❌ dropped | ✅ |
| **Camera anti-aliasing** (FXAA / SMAA / TAA, and MSAA on a post chain) | ❌ dropped | ✅ |

*(Gates in `CVTools.cs`, toolkit source 9.27.1: 3807 LOD, 4222 camera AA, 4231 default volumes, 4518, 4553,
4608, 4647, 4683, 4738, 4773, 4808, 5028, 5043, 5132, and 5250–5254, which nulls physics + collision.)*

**Measured proof — the same scene exported both ways.** 4 crates, each with a Rigidbody and a BoxCollider:

| | Community (no `license.json`) | Pro (`EnterprisePartner`) |
|---|---|---|
| `metadata.license` | `"community"` | `"professional"` |
| `Main Camera` / `Directional Light` | `['camera']` / `['light']` | `['camera']` / `['light']` |
| `Crate_0` … `Crate_3` | **`NONE`** | `['script']` **+ full `physics` + `collision` blocks** |

Under Pro each crate carries `extras.metadata.physics` (`type: "rigidbody"`, `mass`, `ldrag`, `adrag`,
`freeze` constraints, `gravity`, `kinematic`, …) and `extras.metadata.collision` (`BoxCollider`, `boxsize`,
`restitution`, `dynamicfriction`, `staticfriction`, …). Under community **none of it is written** — the Unity
scene file had 4 `Rigidbody` entries and the community glTF contained zero. Same scene, same command, same
exporter; only the licence differed.

#### Always check the licence BEFORE trusting an export

```bash
unity command script eval 'return "pro=" + ToolkitManager.IsPro() + " type=" + ToolkitManager.GetLicenseType() + " name=" + ToolkitManager.GetLicenseName();' --project-path "$PROJ"
```

Or read it back out of the exported file — the tier is baked in as `scenes[0].extras.metadata.license`:

```bash
python3 -c "import json;print(json.load(open('Export/scenes/Level01.gltf'))['scenes'][0]['extras']['metadata']['license'])"
# -> "community"  or  "professional"
```

**If it says `community` and you expected interactive content, the export is incomplete — stop and fix the
licence rather than shipping it.**

#### How `license.json` is validated — the exact rules

`Assets/[Config]/license.json` holds `{ secret, key, s1, s2 }`. `secret` decrypts to a pipe-delimited
`plan|licensee|organization|product|project|expires`. The file is then accepted only if `key` matches
`hash(plan + "-" + seed)` — and **the seed is what binds a licence to a machine or project**:

| Plan | Decryption seed | Consequence |
|---|---|---|
| `EnterprisePartner` | **`PlayerSettings.companyName`** | Project Settings ▸ **Company Name** must match the licence exactly, character for character |
| `Indie`, `SmallBusiness`, `PremiumContent` | **`PlayerSettings.productGUID`** | Bound to **that one Unity project**. A `license.json` copied into a different project will not validate |

If the hash fails you get `Invalid Pro Tools License Hash Key` and fall back to community.

Once decrypted, `BuildProject` applies a **second, per-plan** gate — and these read Unity **sign-in** state,
not `companyName`:

| Plan | Additional requirement | Field actually compared |
|---|---|---|
| `Indie` | Signed into Unity, and the licensee is you | `CloudProjectSettings.userName` (your Unity **email**) == licence `licensee` |
| `SmallBusiness`, `PremiumContent` | Signed in, and you are the licensee **or** hold a seat | `userName` == `licensee`, or == seat 1 / seat 2 |
| `EnterprisePartner` (org ≠ `*`) | Project linked to the cloud org | `CloudProjectSettings.projectId` non-empty **and** `CloudProjectSettings.organizationName` == licence `organization` |

> **`PlayerSettings.companyName` is only a *seed*, and only for EnterprisePartner.** It is never compared for
> the other plans. It *is* written into every export as `scenes[0].extras.metadata.licensee` — which is a
> record, not a check. (A community export shows whatever `companyName` happens to be, e.g. `DefaultCompany`.)

> **Worked example (verified).** An `EnterprisePartner` licence with `org = "*"`:
> `pro=True type=EnterprisePartner name='<Licensee Name>' org=* expires=never isLicensee=False isOrganization=False
> hasDeveloperSeat=True`. It passes headless for two independent reasons — the wildcard org skips the
> `projectId`/`organizationName` gate entirely, and the developer holds a seat. Note `isLicensee` and
> `isOrganization` are both **False** and it still works: those are not required when a seat or wildcard covers
> you. Making it validate required setting Project Settings ▸ **Company Name** to the licence's `name` (`<Licensee Name>`) — the
> EnterprisePartner seed — exactly as the seed table above requires.

#### Headless licensing — what works and what does not

**Verified in a resident `-batchmode` Editor:**

```
CloudProjectSettings.userName         : 'you@example.com'       <- POPULATED
CloudProjectSettings.organizationName : ''                      <- EMPTY
CloudProjectSettings.projectId        : ''                      <- EMPTY
```

| Plan | Headless verdict |
|---|---|
| `Indie`, `SmallBusiness`, `PremiumContent` | ✅ **Works** — `userName` is available, so the email gate passes |
| `EnterprisePartner` with a specific org | ❌ **Blocked** — `projectId` and `organizationName` are both empty, so the org gate fails |
| `EnterprisePartner` with org `"*"` | ✅ Works — a wildcard org is never org-checked |

So for headless CI, prefer a **codewrx API key** (below — no file, no seed, no sign-in), a seat-based plan, or a
wildcard-org Enterprise licence. Note also that
`HasDeveloperSeat()` short-circuits on `IsPro()`, so the built-in owners list only helps **after** a valid
licence file is already loading.

#### The codewrx API key — Pro with no licence file (exporter 9.39.0+)

**This is the simplest path to Pro, and the one to use for agent and CI work.** A developer with an active codewrx
monthly plan makes a key in codewrx **Settings ▸ API Keys** (`cwx_` + 43 base64url characters, shown once, up to
10 active keys, revocable at once). The Editor checks it with codewrx and holds **`SmallBusiness`** for the Editor
session. There is:

- **no `license.json`** — a subscriber legitimately has no licence file at all;
- **no Project Settings ▸ Company Name match** and **no `productGUID` binding** — the seed rules above do not apply,
  so the same key works in every project and on every machine;
- **no Unity sign-in** — no Unity email is sent; the key is the identity;
- **no expiry date** — `GetExpirationDate()` is `"never"`; entitlement is checked with codewrx instead.

**Where the key comes from** — the first one set wins:

| Source | Use |
|---|---|
| Environment variable **`CODEWRX_API_KEY`** of the Editor process | CI and agents. Wins over the saved key. The Editor reads its *own* environment, so set it before the Editor starts |
| EditorPrefs **`BabylonToolkit.CodewrxApiKey`** | Per machine, saved with *Tools ▸ Babylon Toolkit ▸ Developer Options ▸ codewrx API Key…* (also linked from the Scene Exporter's licence foldout), or `ToolkitManager.SaveCodewrxApiKey(key)` (a blank value removes it) |

`CODEWRX_APP_URL` overrides the App Builder address (default `https://codewrx.ai`).

> 🔴 **The key is a secret.** Never write it under `Assets/`, into the project, a client web app,
> `game-backend.json` or a `VITE_` variable. The game's web app never needs it — its backend is tied to the
> owner's account by its own pass.

**When it is checked.** Automatically, **once, at the start of `BuildProject`** whenever a key is set — so a plain
`bt export_level` with `CODEWRX_API_KEY` set exports as Pro. Explicitly with `unity command bt license --refresh true`,
the window's check button, or `ToolkitManager.HasActiveCodewrxKey(force: true)`. It is blocking HTTP (15 s timeout),
cached for the session, and **never called from `IsPro()`**.

**What codewrx answers** (`POST <CODEWRX_APP_URL>/api/codewrx/key-check`, `Authorization: Bearer <key>`, service
`unity_pro_tools`):

| Answer | Editor session | `keyCheck` line |
|---|---|---|
| 200 `active` | Grants `SmallBusiness` | `active` |
| 200 `notice` — the plan ended and its 14-day notice is open | Still grants `SmallBusiness` | `notice until <date>` |
| 403 `subscription_required` — no active plan, notice over | Clears **only the key's own grant**; renew the plan in codewrx Settings | `refused: subscription_required` |
| 401 `unknown_key` — mistyped or revoked | Clears only the key's own grant; make a new key | `refused: unknown_key` |
| 429, 503, no network | **Changes nothing** — a fault never takes a grant away and is not cached, so the next call retries | `unreachable: <reason>` |

A refusal never touches a `license.json` licence: a project with a valid file stays Pro.

After a grant: `IsPro()` → `true`, `GetLicenseType()` → `"SmallBusiness"`, `GetLicenseName()` → `"codewrx key …abcd"`,
`GetLicenseSource()` → `"codewrx key"`, `GetExpirationDate()` → `"never"`, and `IsLicensee()` / `HasDeveloperSeat()`
→ `true`, so every per-plan gate in `BuildProject` passes. The Editor log says
`Pro Tools Active: SmallBusiness (codewrx key …abcd, active)`. (An App Builder automation grant still reports
`PremiumContent`, source `automation`.)

**Agent pattern** — key in the shell, refresh, gate on `IsPro()`:

```bash
export CODEWRX_API_KEY="cwx_…"     # the user's key; set before the Editor starts, never written to a file
unity command bt license --refresh true --project-path "$PROJ"
# license    : SmallBusiness (codewrx key)
# pro        : True
# name       : codewrx key …abcd
# codewrxKey : cwx_…abcd (CODEWRX_API_KEY)
# keyCheck   : active
unity command script eval 'return ToolkitManager.IsPro();' --project-path "$PROJ"   # gate the export on True
```

`bt status` carries the same `license : <type> (<source>)` line, where the source is `automation`, `codewrx key`,
`subscription email`, `license.json` or `none`. If `pro` is `False`, read `keyCheck`: `refused: …` is the owner's
to fix in codewrx Settings, `unreachable: …` is worth one retry, `no key` means the Editor was started without
`CODEWRX_API_KEY` (restart it from a shell that has it, or have the user save the key in the window).

#### Legacy: the email subscription check

`ToolkitManager.HasActiveSubscription(email)` asks codewrx whether the **signed-in Unity email** has an active
subscription and grants `PremiumContent` for the session. It is kept for Editors already in the field; **new
pipelines use the codewrx API key**. It needs a signed-in Unity account, and a build shipped without its endpoint
key logs `Pro Tools: subscription checking is not configured in this build.` and changes nothing. Like the key
check it only ever grants, is never called from `IsPro()`, and a fault leaves any `license.json` working.

#### Legacy: `GenerateDeveloperLicense()`

`CanvasToolsExporter.GenerateDeveloperLicense()` posts the signed-in Unity email to the old licence request path
(developer id `"3D-APP-BUILDER"`) and returns an `int` web-request result, never proof of anything. **Do not build
a pipeline on it** — use the codewrx API key. If something calls it, re-check `ToolkitManager.IsPro()` afterwards.

#### Where the licence lives

`Assets/[Config]/license.json` — an encrypted file, generated in-Editor by
`Tools ▸ Babylon Toolkit ▸ Developer Options ▸ Generate Project License`. It is **per project**, so a newly
created project has none and defaults to community. A **codewrx API key** grants Pro for the Editor session
without any file (above), and so, for older setups, does the legacy email check. A session grant is never
called from `IsPro()` and never revokes a licence file.

**For agent and CI work:** set `CODEWRX_API_KEY` in the Editor's environment (or copy a valid `license.json` into
`Assets/[Config]/` as part of project setup), and gate the pipeline on `IsPro()` returning true before exporting
anything you intend to ship.
