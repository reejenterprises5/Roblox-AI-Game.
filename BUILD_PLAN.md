# Build plan (for a new session)

Goal: a small, playable co-op game that real players can test cheaply. Read README.md,
GAME_DESIGN.md, PROJECT_STRUCTURE.md and DEVELOPMENT_LOG.md first.

## Start here
1. Work from branch `claude/fervent-goldberg-25jwnf` unless it has been merged into `main`.
2. **Ask the owner to confirm the concept** and the three open questions in GAME_DESIGN.md.
   Do not write game code before that.
3. Ask whether the owner has Roblox Studio installed on a Windows or Mac computer.
   Nobody can play-test without it.

## Who does what
| Claude | Owner |
|---|---|
| Writes the code, settings, tests and simple block-built map | Opens the place file in Studio and plays it |
| Runs tests on the pure game rules | Reports what felt fun, confusing or broken, with screenshots |
| Prepares store text and settings | Owns the Roblox account, ID checks, publishing and all spending |

Claude cannot run Studio in the cloud session, so untested parts must be reported as untested.

## Phases
Each phase ends with a commit, a DEVELOPMENT_LOG.md entry and an owner check.

### 1. Tools
- Install Rojo, plus a Luau runner for tests. Building Rojo with `cargo` can be slow; use a
  long timeout and run nothing heavy beside it.
- Build a `.rbxlx` place file from `default.project.json` and send it to the owner.
- **Done when:** the owner opens the file in Studio with no errors.

### 2. Prototype: is haggling fun?
- One counter, one customer, four haggle moves, coins, pre-written lines. No AI, no saving.
- Haggle rules in `src/shared/Modules`, with tests.
- **Done when:** the owner plays 10 customers and wants to keep going. If not, change the
  haggling before building anything else.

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
- R15 avatars only (set in Studio: Avatar > Settings > R15 Only).
- **Done when:** three people who have never seen it can play without help.

### 6. Release test
- Owner completes the age check and rating questionnaire, then releases to ages 16+ (free).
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
