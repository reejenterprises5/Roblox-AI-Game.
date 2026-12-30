# Game design

> **First version of the concept.** The owner left the choice to Claude (2026-12-30) and can
> change it at any time. Working title: **Weird Customers**.

## One sentence
One to four friends run a small shop where strange customers haggle over every sale.

## Who it is for
Friends who play together on phones and computers. The first release is for ages 16+
(no fee). The content stays mild, so it can later open to younger players.

## Core loop (about 10 minutes)
1. **Stock** the shelves.
2. **Serve** a strange customer who wants something and makes an offer.
3. **Haggle** by tapping a move: Charm, Joke, Hold firm or Walk away.
4. **Earn** coins, or lose the customer when their patience runs out.
5. **Upgrade** the shop, which attracts stranger and richer customers.

### Haggle rules in the prototype
| Move | Raise | Patience cost | Risk |
|---|---|---|---|
| Charm | Small | Small | None |
| Joke | Big | Gives some back if it lands | Can flop: no raise, big patience loss |
| Hold firm | Big | Big | None |
| Walk away | Biggest | Medium | Once per customer; they may leave for good |

- **SELL** takes the current offer at any time. Each customer has a secret limit, shown after the sale.
- Repeating a move is weaker and more annoying. Patience at zero means no sale.
- Each customer loves one move and hates another. Their greeting hints at it.
- There is no countdown yet: a customer waits until you act.
- A shift is 10 customers of 3 types, then a summary. Exact numbers are in `HaggleConfig.luau`.

## Why play together
One player can haggle while others restock, calm the queue or catch shoplifters.
It must also be fun alone.

## Why come back
New customer types, shop upgrades, a collection book of customers, and a daily special guest.

## The AI feature
- AI writes what customers **say**. Game code decides prices, moods and results.
- Players tap moves; they do not type to the AI in the first version.
- Each customer visit is short and timed. Nothing is remembered between sessions.
- Every AI customer shows a clear "AI-powered" notice.
- If the AI is slow, limited or down, the customer uses a pre-written line.

These limits are meant to avoid Roblox's 18+ "extended AI interaction" rating. The
Content Ratings Questionnaire makes the final decision.
Source: https://create.roblox.com/docs/en-us/generative-AI

## Making money (only after the game is fun)
| Item | Type |
|---|---|
| Shop themes and decorations | Pass |
| Extra shop space for looks | Pass |
| "Call a rare customer" | Repeat purchase, with the result shown before paying |
| Private server | Subscription |

No paid random rewards, and nothing that makes the free game feel broken. Players use R15
avatars only, which is required for the higher U.S. 18+ cash-out rate.

## Not in the first version
Typing to the AI, trading, player-versus-player, several maps, seasonal events, paid items.

## Style (Claude's choice)
Bright, blocky cartoon with funny, slightly spooky customers. Built from plain parts, so it
runs well on phones and can be made without Studio.

## Still to check
Whether the name is already used on Roblox, before release.
