# Roblox-AI-Game.

A Roblox co-op game written in Luau. **Status: the haggling prototype is written and its tests pass. It has not run in Roblox yet.**

## Documents
| File | What it is for |
|---|---|
| [GAME_DESIGN.md](GAME_DESIGN.md) | What the game is |
| [BUILD_PLAN.md](BUILD_PLAN.md) | How to build it, phase by phase, in a new session |
| [PROJECT_STRUCTURE.md](PROJECT_STRUCTURE.md) | Where server, client and shared scripts go |
| [DEVELOPMENT_LOG.md](DEVELOPMENT_LOG.md) | Milestones, decisions and progress |

## Tools
- **Roblox Open Cloud**: creates, uploads and tests the game without Roblox Studio.
- **Rojo**: turns the files in `src/` into a Roblox place, using `default.project.json`.
- **Lune**: runs the tests outside Roblox.

## Build and test
```text
cargo install rojo --locked --version 7.8.1     (a few minutes each, once)
cargo install lune --locked --version 0.11.2
mkdir -p build
rojo build -o build/game.rbxl                   build the game file
lune run tests/run                              run every test
lune run tests/run haggle                       run one file: haggle, shift, balance or game
```

`tools/preview/` draws rough pictures of the built game. Fonts and light differ from Roblox.
