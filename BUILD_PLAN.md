# Build plan (for a new session)

Goal: a small, playable co-op game that real players can test cheaply. Read README.md,
GAME_DESIGN.md, PROJECT_STRUCTURE.md and DEVELOPMENT_LOG.md first.

## Start here
1. Work from branch `claude/fervent-goldberg-25jwnf` unless it has been merged into `main`.
2. The owner has no game idea of their own, no computer with Roblox Studio, and wants the work
   automated ("completely automated by you", 2026-12-30). So Claude makes the design and
   technical choices. Do not ask the owner to choose between designs; decide, and log why.
3. Phases 1-3 can be written and tested before the owner has a Roblox account. Start at once.

## Who does what
| Claude | Owner (only what Roblox requires from a person) |
|---|---|
| Design, code, map, tests, icon, store text | Makes a Roblox account and passes the age check |
| Creates the private game and uploads each version | Makes one API key and saves it in Claude's secure form |
| Runs automated tests in Roblox's cloud | Plays each version on a phone and says if it is fun |
| Prepares the release and analytics reviews | Approves going public, and any spending |

Automated tests can prove that the rules work. They cannot prove that the game is fun or that
the screen looks right on a phone, so report those as untested until the owner has played.

## How it runs without Studio
All calls go to `https://apis.roblox.com` with an `x-api-key` header. Documented, not yet tried:
| Job | Endpoint | Scope |
|---|---|---|
| Create the private game | `POST /universes/v1/universes/create` (`isPublish: false`) | `universe:write` |
| Upload a version | `PATCH /assets/v1/assets/{placeId}` with the place file | `universe:publish`, `universe-places:write` |
| Run tests in the cloud | Luau Execution tasks (5 min each) | `universe.place.luau-execution-session:write` |

- Recheck scope names on the API key page: Roblox's own pages name some of them differently.
- Get the key with the `request_credential` tool: host `apis.roblox.com`, header `x-api-key`,
  no prefix. Never ask for it in chat and never save it in this repository.
- Ask for the key once there is a prototype to upload, with simple phone-browser steps. Give
  the key only the scopes above, and an expiry date.
- "Publish" through the API updates the game file. A new game stays private to the owner
  until its audience is changed. Check that it is private after the first upload.
- Avatar type (R15 only) and similar Studio settings must be set in the place file. Verify them
  with a cloud test.
- If creating the game by API fails, look for another official way before asking the owner.
- Some instance types cannot be updated this way (for example `PartOperation`,
  `SurfaceAppearance`). Build the map from plain parts.

## Phases
Each phase ends with a commit, a DEVELOPMENT_LOG.md entry and a short report to the owner.

### 1. Tools
- Install Rojo, plus a Luau runner for tests. Building Rojo with `cargo` can be slow; use a
  long timeout and run nothing heavy beside it.
- Build a place file from `default.project.json`.
- **Done when:** the place file builds and an example test passes.

### 2. Prototype: is haggling fun?
**Status 2026-12-30: written and tested outside Roblox. Waiting for the owner's account and key,
then upload it and have the owner play.**

- One counter, one customer, four haggle moves, coins, pre-written lines. No AI, no saving.
- Haggle rules in `src/shared/Modules`, with tests.
- Upload it privately once the key exists.
- **Done when:** tests pass, and the owner has played 10 customers on a phone and wants to keep
  going. Phase 3 code may start while waiting, but fix the haggling first if it is not fun.

### 3. Full loop
- Stock, queue, 6 customer types, 8 upgrades, collection book, saving.
- Saving must handle failed loads without wiping progress, and leaving mid-save.
- **Done when:** a 10-minute session works and progress survives leaving and rejoining.

### 4. Co-op and AI
- Shared shop for 1-4 players, with a job for everyone.
- AI lines through Roblox's `TextGenerator`, called only from the server. It starts at 100
  requests a minute, so keep a queue, reuse lines and fall back to pre-written ones.
- The visible AI notice from GAME_DESIGN.md.
- **Done when:** the game still works fully with AI switched off, and two people can play.

### 5. Polish
- Works on a phone. First sale within 60 seconds, with no text wall.
- Custom icon and thumbnail. Roblox requires a custom thumbnail for home-page recommendations.
- Analytics for: first sale, first upgrade, leaving point, next-day return.
- R15 avatars only.
- **Done when:** three people who have never seen it can play without help.

### 6. Release test
- Owner completes the age check. Claude drafts the rating answers for the owner to submit.
- Release to ages 16+ (free) **only after the owner says yes**. Roblox documents this step in
  Studio, so first find out whether it can be done in a browser or by API. This is the main
  unsolved step.
- For under-16s later: government ID (or face age check if under 18), 2-step verification, a
  refundable 1,000 Robux fee or a 2-month subscription, and 100 plays by engaged players.
- Optional ad test of $50-$100. **Only the owner approves spending.**
- Add paid items after players are returning.

## Stop or continue
| Players returning next day | Do |
|---|---|
| Below 8% after two rounds of fixes | Stop and try another idea |
| 8-15% | Improve the first 3 minutes and reasons to return |
| Above 15% | Add content and paid items |

For comparison, large games have a median near 10% (GameAnalytics 2026, seen in a search
summary). Do not judge on fewer than about 1,000 new players.

## Rules
- Original names, art and gameplay. No copying other games and no free models with unknown scripts.
- No publishing, spending or account changes without the owner's OK.
- Recheck Roblox's rules before release; they were read on 2026-12-30:
  [publishing](https://create.roblox.com/docs/en-us/production/publishing/kids-and-select),
  [fees](https://create.roblox.com/docs/en-us/production/publishing/publish-games-and-places),
  [AI](https://create.roblox.com/docs/en-us/generative-AI),
  [TextGenerator](https://create.roblox.com/docs/en-us/reference/engine/classes/TextGenerator),
  [discovery](https://create.roblox.com/docs/en-us/discovery).
