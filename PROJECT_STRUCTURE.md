# Project structure

The folders exist, but they hold no scripts yet. File names below are examples.

```text
default.project.json      Rojo map from these folders to Roblox
src/
  server/                 -> ServerScriptService.Server
    init.server.luau        starts the services
    Services/               ShopService, CustomerService, DataService, DialogueService
  client/                 -> StarterPlayer.StarterPlayerScripts.Client
    init.client.luau        starts the controllers
    Controllers/            input, camera, sound
    UI/                     screens and buttons
  shared/                 -> ReplicatedStorage.Shared
    Config/                 prices, customers, upgrades, fallback lines
    Modules/                pure rules, such as the haggle calculation
    Types/                  shared Luau types
tests/                    tests for the pure rules (not shipped in the game)
```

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
