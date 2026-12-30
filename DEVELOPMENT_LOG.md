# Development log

## Milestones
| # | Milestone | Status |
|---|---|---|
| 0 | Repository, documents and folders | Done (2026-12-30) |
| 1 | Concept chosen | Done (owner left it to Claude, 2026-12-30) |
| 2 | Tools work and an empty place builds | Done (2026-12-30) |
| 3 | One-customer prototype | Code done and tested outside Roblox; not uploaded or played |
| 4 | Full 10-minute loop with upgrades and saving | Not started |
| 5 | Co-op and AI customer lines | Not started |
| 6 | Phone polish, tutorial and analytics | Not started |
| 7 | Release to ages 16+ and first player test | Not started |
| 8 | Decide: stop, improve or expand | Not started |

## Decisions
| Date | Decision | Why |
|---|---|---|
| 2026-12-30 | Server decides all money and results | Prevents cheating |
| 2026-12-30 | Work without Roblox Studio, through Open Cloud | The owner has no computer for it and wants automation |
| 2026-12-30 | AI writes dialogue only | Keeps prices fair and works when AI is down |
| 2026-12-30 | A fifth button, SELL | The four moves only change the offer; the player needs a way to take it |
| 2026-12-30 | 3 customer types in the prototype, not 1 | Working out what each one likes is the skill being tested |
| 2026-12-30 | Fixed camera, no avatar or walking yet | Haggling is the only question in phase 2, and it frees the phone screen. So the R15 setting is not needed until avatars appear |
| 2026-12-30 | Each player has their own shift and sees their own customer | Simple and safe; the shared shop comes in phase 4 |
| 2026-12-30 | Lune for tests | It checks property names against Roblox's list and can open the built place file |

## Entries (newest first)
### 2026-12-30: phases 1 and 2 (code)
- Done: Rojo 7.8.1 and Lune 0.11.2 built with cargo (GitHub downloads are blocked in this
  environment). The original `default.project.json` built without changes; settings and remotes
  were then added. Wrote the haggling rules, ten-customer shift, server, shop, customers and screen.
- Tested by Claude: 31 automated tests pass. They cover the rules, cheating messages, double taps,
  message floods, and full shifts played through the built file in a pretend Roblox. Buttons fit
  and do not overlap at four screen sizes. Rough pictures were checked by eye.
- Balance with pretend players: selling at once earns 234 coins a shift, always Charm 395,
  reading the customer 535 (88% of the maximum). First patience values were too generous (91%),
  so they were lowered.
- Not tested: anything inside Roblox itself, real phones, sounds, speed, strict type checking
  (no Luau type checker installed), and whether it is fun.
- Problems: Roblox's docs say never to share a generated key with third-party app providers, and
  not to use prefill links to request other people's keys. So the owner makes a key for their own
  automation by hand, saves it only in the secure form, and can delete it at any time.
- Checked in Roblox's scope list: `universe:write`, `universe:publish`, `universe-places:write` and
  `universe.place.luau-execution-session:write` all exist. The labels on the key page may differ.
- Next: owner makes the account and key; upload privately; owner plays 10 customers.

### 2026-12-30: planning
- Created the documents, folder structure and Rojo project file. No game code.
- Rojo was not installed in this session (an install attempt was stopped), so
  `default.project.json` was checked as valid JSON but not with Rojo.

## Entry template
```text
### YYYY-MM-DD
- Done:
- Tested (how, and by whom):
- Problems:
- Next:
```
