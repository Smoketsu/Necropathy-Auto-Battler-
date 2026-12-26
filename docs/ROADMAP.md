# Roadmap: the auto battler overhaul

Nate, December 2026: *"research the best auto battlers and copy them"*, *"I want
to overhaul the autobattler system entirely here, it's just not great in its
current form"*. This is the plan for the whole system: fights, team building,
economy, run structure and what a player can read. We borrow mechanics that are
proven elsewhere and keep our own names, art and rules. Decisions are rows K1
onward in `DECISIONS.md`.

## What was wrong

1. **Fights had no tells.** A blow landed the instant it started, so nothing
   could be read or animated, and every role fought by the same rules.
2. **No answer to a loss.** No unit was good *against* anything, so the only fix
   for a lost wave was more stars.
3. **Every run was the same run.** You bought what the shop showed. Nothing bent
   the plan.
4. **You could not see why.** No numbers after a fight and no card on an enemy.

## What we borrow

| Game | What it does well | What we take |
|---|---|---|
| [Teamfight Tactics, roles revamp](https://teamfighttactics.leagueoflegends.com/en-us/news/game-updates/roles-revamped-and-item-changes/) | Each role charges its ability by doing its job: tanks by being hit, casters over time; fighters heal on hit | Role rules (phase 1) |
| [Mechabellum](https://thefilibusterblog.com/mechabellum-a-comprehensive-guide-to-all-counters/) | Hard counters between unit types, and [very little hidden information](https://www.pcgamer.com/games/strategy/mechabellum-is-a-conversation-you-should-be-having), so a loss teaches the next answer | Blow and body counters, scouting, the Fight tab (phases 1 and 3) |
| [Backpack Battles](https://backpackbattles.wiki.gg/wiki/Game_Mechanics) | Rising damage to both sides ends stalemates | The Last Hour (phase 1) |
| Teamfight Tactics (augments, streaks, hexes; from general knowledge of the game, not a page read for this plan) | A few big picks define a run; losing in a row pays for the comeback | Boons and streaks (phase 2) |
| [The Bazaar](https://mobalytics.gg/blog/the-bazaar/keywords-and-terms/) | A small set of keywords (burn, poison, shield, haste, slow, freeze) that every item combines | Sigil combining and keywords (phase 5) |

## Built now

**Phase 1, combat.**
- Every basic blow has a wind-up; killing, stunning or lifting the attacker
  cancels it.
- Blade beats Light, Shot beats Swift (Heavy resists), Soul beats Heavy (Swift
  resists): x1.3 or x0.75.
- Roles fight differently: tanks charge Rites by being hit and draw attention,
  skirmishers heal on hit and are hard to spot, ranged units speed up on one
  target, casters and support charge over time.
- Skirmishers placed behind the front row leap to the enemy back line, on both sides.
- The Last Hour: from 25 s, damage climbs 10% a second and healing halves.

**Phase 2, run choices.**
- Boons: a pick of 1 from 3 after every 5th wave, 22 in all. Later start acts
  begin with 4 picks.
- Streaks: extra Bone for winning or losing in a row.

**Phase 3, reading the fight.**
- The board shows what the next wave is made of and which blow hurts it most.
- Pointing at an enemy between fights shows its card.
- The Fight tab lists damage dealt, damage taken and healing for every unit.

## Next, in this order

**Phase 4, choose your next fight.** Once per stage, pick between two paths: the
normal wave, or a harder one ("Cursed Ground": tougher foes or a second act rule)
that pays a sigil, Bone or an extra boon. It makes risk a decision and breaks up
the straight line of waves. Needs: a `path` on the round, one enemy multiplier, a
second picker using the boon screen.

**Phase 5, sigils that combine.** Two basic sigils on one unit forge a stronger
one with a keyword (bleed, chill, barrier, haste). Today a sigil is a stat bump
plus an evolution key. Needs: a combine table, a forge step in the sigil panel,
and the 30 evolution recipes left working.

**Phase 6, placement that matters.** A few marked cells change each stage
(consecrated ground, a high tomb, a grave that raises whoever falls on it), and
some units care who stands beside them.

**Phase 7, kinships with a decision.** Top tiers that ask for a choice or a cost
instead of a larger bonus, and one new kinship for the units from the later acts.

**Phase 8, balance and depth.** A pass over all 15 acts by hand with your playtest
notes, Oath tiers that change rules rather than numbers, and a daily seeded run.

**Your playtest outranks this order.** Phases 4 to 8 are proposals. The things to
look at first: do counters feel strong enough to notice, is a boon every 5 waves
the right pace, and do leaps make the back row feel unsafe in a good way.
