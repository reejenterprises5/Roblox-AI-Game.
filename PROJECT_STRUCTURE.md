# Project structure

```text
default.project.json      Rojo map from these folders to Roblox, plus game settings and remotes
src/
  server/                 -> ServerScriptService.Server
    init.server.luau        starts the services
    Services/               ShopService (each player's shift), MapService (builds the shop)
                            later: CustomerService, DataService, DialogueService
  client/                 -> StarterPlayer.StarterPlayerScripts.Client
    init.client.luau        starts the controller
    Controllers/            ShopController (taps and answers), CustomerStage (3D customer, camera)
    UI/                     ShopScreen
  shared/                 -> ReplicatedStorage.Shared
    Config/                 HaggleConfig (balance), Customers, CustomerLooks, Items, Lines, ShopMap
    Modules/                pure rules: Haggle (one sale), Shift (ten customers), RateLimiter
    Types/                  HaggleTypes
tests/                    not shipped in the game
  haggle, shift             the rules
  balance                   pretend players with different habits
  game                      plays the built place file through fakeRoblox.luau
tools/preview/            rough pictures of the game
```

Messages: `Remotes.Request` (player to server: the name of an action) and `Remotes.View`
(server to player: everything they may see). The customer's secret limit is sent only after the sale.

## Who does what
| Part | Does | Must never |
|---|---|---|
| **Server** | Money, stock, haggle results, saving, purchases, AI calls | Trust a number sent by a player |
| **Client** | Buttons, camera, sound, animation | Decide prices, rewards or results |
| **Shared** | Settings, types and rules both sides can read | Hold secrets; players can read this code |

## Rules
- The client asks ("I chose Charm"); the server checks and answers ("New offer: 42").
- Limit how often each player can send a request.
- Put balance numbers in `Config`, not inside scripts.
- Keep rules in pure modules so they can be tested outside Roblox.
- Start every file with `--!strict`.
- File endings: `.server.luau` (server script), `.client.luau` (client script), `.luau` (module).
