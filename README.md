# Astral Court Developer Toolkit

A dependency-free Luau module for prototyping two-player Roblox card duels. Reproduce a match with two ordered decks and a log of accepted actions. No game assets, accounts or network services are required.

## Try a duel in Roblox Studio

Create a folder in ServerScriptService. Add sibling ModuleScripts named Duel, Tests and Benchmark and paste in the corresponding .lua files. Add a Script alongside them with this code.

```lua
local Duel = require(script.Parent.Duel)
local cards = {
    bolt = {cost = 1, damage = 4},
    mend = {cost = 1, heal = 3},
}
local match = Duel.new(cards, {"bolt","mend"}, {"mend","bolt"})
assert(match:act(1, 0, "play", 1))
assert(match:act(1, 1, "pass"))
assert(match:act(2, 2, "play", 1))
print(match:view(2).players[2].hp) -- 19
```

## Rules and integration

- Each deck is an ordered array of 1–100 card IDs. Shuffle on the server before construction if needed. The first entry is drawn first.
- Each player starts at 20 HP. Seat 1 starts. At the start of each turn the active player's mana cap increases by one up to 10, mana refills and one card is drawn. Empty draws deal increasing fatigue damage starting at one.
- Define integer cost (0–10), optional damage to the opponent and optional healing to self (0–20 each). Healing caps at 20. Reaching zero HP ends play.
- Call `match:view(seat)` for a fresh snapshot with public player stats and only that seat's hand. A nil winner means play continues.
- Call `match:act(seat, revision, "play", slot)` with a one-based hand index or use `"pass"` without a slot. Each accepted action returns true and increments revision. Removed cards shift later slots down. Rejections return false and a reason. Refresh the snapshot on stale input.
- For multiplayer, resolve seats from server-side player membership. Never trust a client-supplied seat. Rate-limit requests, send each player their own snapshot and enforce turn timers in your host code. This module does not provide networking, persistence or matchmaking.

## Verification and profiling

Run `luau Tests.lua` and `luau Benchmark.lua` from this folder, or use Lua 5.3 with its default module path. In Studio, require the Tests or Benchmark ModuleScript from a server Script. Tests run on first require. Benchmark runs 10,000 scripted matches and returns a function for additional runs.

Compare runs on the same runtime and machine. The benchmark measures match construction, 13 actions and one final snapshot per match. It excludes rendering and networking. Drawing advances a cursor instead of shifting the deck. Request snapshots only when state changes to limit allocations.

## Contributing

Include the smallest failing deck pair and action sequence with bug reports. Add a regression test when changing a rule. Keep private assets and player data out of examples.

MIT licensed. See LICENSE.
