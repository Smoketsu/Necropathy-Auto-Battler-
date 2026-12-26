# Balance notes

## Vows (DECISIONS KV1-KV7)

`--bot --runs=10`, seeds 1-8, fresh save. Wave reached, averaged over all 80
runs, then over runs 8-10.

| | all runs | runs 8-10 |
|---|---|---|
| before | 61.9 | 86.2 |
| **a bot that keeps every first vow (`--vows=0`)** | 62.3 | 87.2 |
| every second vow (`--vows=1`) | 62.2 | 86.9 |

Runs stay as long as they were, so foes are untouched. 37 of the 80 runs kept a vow
(Clergy 25, Spirit 11, Flesh 9); no bot run reached the top of the other kinships.

**Each vow against the tier below it.** A fixed board of four of the kinship's classes (Clergy's three) and
three or four others, waves 6, 14 and 26, 8 seeds: how much stronger the foes can get
before the board loses, relative to the same board with the lower tier.

| Kinship | First vow | Second vow |
|---|---|---|
| Bone | Never Rest +3% | Bone Fury +3% |
| Constructs | Bulwark +4% | Overdrive +8% |
| Flesh | Funeral Feast +7% | Gorged +7% |
| Spirit | Open Veil +3% | Half Seen +9% |
| Champions | The Long Hunt +3% | Death Duel +6% |
| Clergy | Sanctuary +8% | Martyrs +1% |
| Bound | Shackles +2% | Unbound +12% |
| Turncoats | No Mercy +12% | Sold Secrets +3% |

The probe only counts who wins, so vows that keep others alive (Martyrs, Shackles,
Sold Secrets on a wider board) read low. First drafts that fell below the lower tier
(Bone Fury at +35%, Bulwark as armour, Shackles at -15% damage) were raised.

## Placement (DECISIONS PM1-PM7)

`--bot --runs=10`, seeds 1-8, fresh save. Wave reached, averaged over all 80
runs, then over runs 8-10.

| | all runs | runs 8-10 |
|---|---|---|
| no placement (`--placement=off`, the game before) | 61.1 | 84.6 |
| marks and neighbours, foes as before | 66.0 | 88.0 |
| the same, foes x1.05 | 63.4 | 87.3 |
| **the same, foes x1.1 (`FOE_MULT`)** | 61.9 | 86.2 |
| x1.1, a bot that ignores placement (`--placement=blind`) | 56.9 | 80.2 |

So runs stay as long as they were, and looking at the board is worth 5 waves. One
seed's average moves by 5 waves or more either way, so a wave of difference is
noise. Also tried: neighbour effects cut by a third (64.5), weaker marks on top of
that (64.5), and foes that walk to their own marks first (66.4): none of them
mattered as much as the foes' strength.

## Sigil forging (DECISIONS SF1-SF6)

`--bot --runs=10`, seeds 1-4, fresh save. Wave reached, averaged over all 40
runs, then over runs 8-10.

| | all runs | runs 8-10 |
|---|---|---|
| before | 56.5 | 77.8 |
| more sigils, no forging (`--forge=off`) | 56.4 | 77.9 |
| forging | 62.5 | 85.6 |

The extra sigils alone change nothing; pairing them up is worth about 6 waves.
The bot forges whatever comes into its strongest unit, so a player who picks the
pair should get more. A first run finds 4-5 sigils and forges 1-2; a run past wave
80 finds about 25 and forges 9-13. Each keyword on EVERY unit of the `default` and
`full` test boards (waves 11-29, seeds 1-4, 40 fights a cell) won 0-4 more fights
at one or two levels: Barrier and Bleed most, Haste least (Rites and kills come
late in a short fight), which is why Haste is the strongest while it lasts.

## Cursed Ground (DECISIONS CG1-CG5)

`--bot --runs=10`, seeds 1-4, fresh save. "Best" = the best wave so far, averaged
over all 40 runs, then over runs 8-10; "won" = the Cursed Ground fights won.

| bot (`--paths=`) | best, all runs | best, runs 8-10 | won |
|---|---|---|---|
| `never` | 55.7 | 75.6 | - |
| `careful` (3 lives or more) | 56.7 | 78.0 | 140 of 158 (89%) |
| `always` | 54.5 | 74.7 | 149 of 178 (84%) |

So it does not make the game easier: taken with care it is worth about a wave or
two, taken blindly it costs about one. The gaps are within the seeds' own spread.
Curses tried: x1.6 / x1.3 (careful 57.9, the second act's rule lost only 8 of 81),
x1.8 / x1.55 (careful 55.8: no better than skipping it), rewards with foes at full
strength x1 (60.2: what the rewards alone are worth). In a new save's first stage
the bot nearly always wins it (wave 8 sits on the early ramp).

## The combat overhaul and boons (DECISIONS K1-K9)

Same bot and settings as below, fresh save, 10 runs a seed (wave reached per run):

| seed | before | wind-ups and counters | with boons and streaks |
|---|---|---|---|
| 1 | 19 19 26 38 39 53 58 67 67 68 | 19 19 26 37 39 47 47 57 64 64 | 34 44 54 54 58 69 73 79 79 82 |
| 2 | 24 24 24 39 44 48 56 57 57 57 | 19 28 38 39 44 47 54 54 54 56 | 19 29 46 47 56 64 64 68 73 78 |
| 3 | 24 26 26 27 39 39 47 57 59 66 | 19 19 19 19 34 35 43 46 57 57 | 19 29 44 44 59 59 59 68 78 79 |

Combat alone made the game about 5% harder; boons put back that and 10-20 waves by
run 10. A run takes 19.7 min on average (target 15-30). The bot picks boons by a
simple rule and never plays to counters, so a player should do better. Not
measured again: the 80-run Lichdom curve below, which will come sooner.

Later acts, the CI gate boards (30 waves an act, no boons), wins before -> after:
II 28 -> 28, III 25 -> 24, IV 18 -> 15, V 22 -> 22, VI 22 -> 21, VII 25 -> 26,
VIII 30 -> 30, IX 30 -> 30, X 22 -> 24, XI 29 -> 29, XII 29 -> 29, XIII 30 -> 30,
XIV 29 -> 29, XV 20 -> 22.

## The core loop rework (owner, Dec 2026; DECISIONS Z1-Z15)

Tool: the multi-run bot, empty meta save, Necromancer difficulty, no Oath, no
Commander / ultimate / relics bought (a player who buys them goes faster):

```bash
G=/home/user/tools/godot/Godot_v4.3-stable_linux.x86_64
$G --headless -- --autotest --bot --seed=1 --runs=80 --lichdom   # ~5 min wall per 20 late runs
```

Policy (DECISIONS Z12): RunBot's turn each round; between runs the cheapest
affordable row of `MetaData.BOT_OSSUARY`, repeatedly; the next run at the deepest
open act at least 30 waves below the cycle's best; a Lichdom after 3 runs without
a new cycle best. Minutes are real time at 1x: each fight's sim time + 15 s of
planning a round (`MetaData.ROUND_PLAN_S`).

### Tuning steps

1. Without class levels and at the full 1.07 curve the fresh bot died at waves
   7-9 (it lost at waves 4-10 with a 1-star board of 8). The early ramp
   (x0.5 at wave 1 to x1 at wave 50, Z4) puts its first runs at 16-26.
2. An additive Marrow / Bones (+20% a level) plateaued the bot at wave ~65 by
   run 12 (the 15th level was worth 5%); compounding +12% a level (x1.17 price)
   keeps each purchase worth about a wave and carries it past wave 100.
3. Lichdom at wave 120 never opened in 40 runs (the bot's wall sits at 103-113,
   Act IV's Fort Kessler); at 100 it opens after 25-35 runs.
4. The start-act kit at Level 6 / 40 Bone lost early from wave 61 (82 in 11 min
   against 94+ from a natural board); Level 7 / 70 Bone keeps deep starts even.

### First runs (fresh save; wave reached / minutes / Soul Ash)

| run | seed 1 | seed 2 | seed 3 |
|---|---|---|---|
| 1 | 19 / 10.5 / 8 | 24 / 13.1 / 13 | 24 / 13.1 / 13 |
| 2 | 19 / 8.7 / 8 | 19 / 8.4 / 8 | 26 / 14.4 / 16 |
| 3 | 26 / 13.5 / 16 | 19 / 8.4 / 8 | 19 / 8.5 / 8 |
| 4 | 38 / 17.1 / 37 | 39 / 17.3 / 39 | 27 / 14.0 / 17 |
| 5 | 39 / 17.8 / 39 | 44 / 20.0 / 52 | 39 / 17.8 / 39 |
| 6 | 53 / 23.2 / 86 | 48 / 21.2 / 69 | 39 / 17.5 / 39 |
| 8 | 67 / 27.1 / 157 | 57 / 22.6 / 110 | 57 / 23.6 / 101 |
| 10 | 68 / 16.9 / 176 (from 31) | 56 / 21.5 / 115 | 66 / 25.6 / 165 |
| 12 | 73 / 19.3 / 237 | 74 / 28.4 / 228 | 74 / 20.0 / 228 |
| 15 | 84 / 23.3 / 345 | 78 / 20.1 / 293 | 83 / 22.1 / 336 |
| 20 | 94 / 15.8 / 525 (from 61) | 94 / 14.7 / 525 (from 61) | 87 / 12.8 / 443 (from 61) |

Sir Alaric (wave 10) falls in run 1-3, Marshal Vael (20) in run 2-4, Seraphine
(30) by run 4-6 (Act II opens as a start act), Vandermere (60) by run ~10,
Carmilla (90) by run ~18-19 (Act IV opens).

### Progression and Lichdom (80 runs)

| seed | 1st Lichdom | 2nd | 3rd | 4th | after 80 runs |
|---|---|---|---|---|---|
| 1 | run 30, 9.5 h, best 108, +6 | run 49, +6.6 h, best 126, +8 | run 61, +4.1 h, best 153, +11 | run 76, +6.2 h, best 207, +17 | best 254, 42 Phylacteries, 28.9 h |
| 2 | run 25, 8.2 h, best 103, +6 | run 44, +6.7 h, best 124, +8 | run 67, +8.3 h, best 174, +13 | - | best 217, 27 Phylacteries, 28.6 h |
| 3 | run 35, 11.3 h, best 111, +7 | run 63, +9.7 h, best 143, +10 | - | - | best 177, 17 Phylacteries, 27.3 h |

Run length: 8-28 minutes at 1x, ~21 on average; the runs right after a Lichdom
started at wave 1 in this data and took 30-59 minutes. The bot's start-act rule
now starts them at 60% of its best ever (`MetaData.BOT_LICH_START_FRAC`); with
it (seed 4, 50 runs: first Lichdom after run 31 at best 104, second after run 44
at best 113, best 131 at run 50, 16.7 h) every run took 8-29 minutes, the
post-Lichdom ones 12-29 (from wave 31).

### Against the targets

- First runs end around wave 15-25: **met** (16-26, Alaric often beaten, Vael
  the next goal).
- A run is roughly 15-30 minutes at 1x: **mostly met**; the first runs are
  shorter (8-14 minutes) and a few runs reach 28.
- Each of the first ~20 runs gets measurably further or richer: **mostly
  met**; a few early runs repeat the previous wave (two 19s in a row on seeds 2
  and 3, a dip after the first start past Act I).
- Bosses are gates: each falls a few runs after the bot first meets it; the
  stretch at waves 103-113 (Fort Kessler) is the long wall that opens the
  Lichdom (~10 runs of +0.5 waves).
- Lichdom after a long stretch: **met** (runs 25-35, 8-11 hours).
- Wave 450 reachable eventually: **not shown by the bot.** Each Lichdom cycle
  goes further (+18, +27, +54 waves on seed 1) and pays more Phylacteries
  (P grows as W^1.5), so the projection reaches 450 in about 7-9 cycles
  (~150 runs, 50+ hours); not run.

## Superseded: the idle curve (before Dec 2026)

The milestone 3 wall-and-Reckon tables, "Part I integrated" (the multi-descent
bot over Acts I-V), "Prestige II: Lichdom cycles" and "The full curve" measured
the idle loop (Farm mode, class levels, Reckonings, automation) that the core
loop rework removed; they are in git history (before commit "Core loop
rework"). The stage-gate probes below measure combat only (a fixed board scaled
by 1.07^(W-1) x k) and still hold from wave 50 on; below wave 50 the real curve
is now lower by the early ramp.

## Acts IV-V: stage gates (DECISIONS A4-4, A5-2)

A bot descent does not reach waves 91-150 yet (Acts II-III are not merged, and
the bot walls at 60-100), so each stage is probed alone at its real waves with
the `bonds` board (12 classes at 2 stars) scaled to the stage's growth:
`--act=ID --wave-from=W --waves=10 --board=bonds --board-mult=1.07^(W-1) x k`,
seeds 1-3. "reg" = regular waves won (of 8), then the miniboss / boss result
(boss HP left when lost). Act I in the same frame for reference.

| stage (first wave) | k 0.5 | k 0.7 | k 1 |
|---|---|---|---|
| Graveyard (1) | reg 8, mb W, Alaric L 29% / W | all W | all W |
| Sanctum (21) | reg 8, mb W, Seraphine L 60-87% | reg 8, Seraphine L 59% / W / L 14% | all W |
| Skid Row (91) | reg 8, mb W, Don Marrow L 15-29% | all W | all W |
| Fort Kessler (101) | reg 6-8, mb W, Harrow L 63-82% | reg 7-8, Harrow L 6-19% | all W |
| Liberty Heights (111) | reg 4-6, mb W, Paragon L 59-96% | reg 7-8, Paragon L 37-91% | reg 8, Paragon L 58% / W / L 7% |
| Burning Province (121) | reg 8, mb W, Kage L 47-82% | all W | all W |
| Castle Kurogane (131) | reg 7-8, mb W, Shogun L 56-98% | reg 8, Shogun W / L 34% / L 26% | all W |
| Road to the Sun (141) | reg 6-7, mb W, Amaterasu L 7-56% | reg 7-8, Amaterasu W | all W |

Reading: every miniboss falls wherever its stage's regular waves fall (as Act
I's do); every boss is a gate a little above its regulars and falls by k 1
(Paragon, the act finale, on two seeds of three: the hardest, like Seraphine is
Act I's). Before the fixes Liberty Heights' waves 6-9 fielded 5-6 tanks (the
tank was a rule kind) and walled at k 0.7 with Paragon at 1000 HP.

## Acts VIII-IX: stage gates (DECISIONS A8-2, A9-2, A9-4)

Same probe as Acts IV-V, at the waves these acts take once Acts VI-VII sit
before them (211-270): `--act=pantheon|inferno --wave-from=W --waves=10
--board=bonds --board-mult=1.07^(W-1) x k`, seeds 1-3 (the `--act` keeps the
wave inside the act, so the curve is the real one). "reg" = regular waves won
(of 8); then the miniboss and the boss (boss HP left when lost).

| stage (first wave) | k 0.5 | k 0.7 | k 1 |
|---|---|---|---|
| Shores of Ilion (211) | reg 8, Polyphemus W / W / L 16%, Achilles L 52-73% | reg 8, mb W, Achilles W / L 28% / L 0% | all W |
| Mount Olympus (221) | reg 8, mb W, Zeus L 33-81% | reg 8, mb W, Zeus W / L 1% / L 20% | all W |
| Asphodel Underworld (231) | reg 8, mb W, Hades L 42-48% | all W | all W |
| Burning Gate (241) | reg 8, mb W, Moloch L 55-95% | reg 8, mb W, Moloch L 37% / L 61% / W | all W |
| Palace of Silk and Ash (251) | reg 5-7, Naamah W / L 75% / W, Lilith L 46-88% | reg 6-8, mb W, Lilith W / L 71% / L 68% | reg 7-8, mb W, Lilith W / W / L 0% |
| Pandemonium (261) | reg 4-6, Seraph General W / L 51% / W, Morning Star L 86-93% | reg 5-8, mb W, Morning Star W / L 85% / L 79% | reg 8, mb W, Morning Star W / L 7% / W |

Reading: every miniboss falls where its stage's regulars fall; every boss is
a gate a little above its regulars and falls by k 1, the act finales (Lilith's
palace, the Morning Star) hardest, as Paragon is Act IV's. Temptation is the
sharpest rule so far: with it off the Palace's regulars at k 0.7 go 6 -> 8 of 8
(seeds 2-3). Before the fixes (A9-4) Lilith still stood at k 1 on two seeds and
waves were lost the instant the last two undead were kissed.
## Act X: stage gates (DECISIONS A10-1, A10-2)

Same probe at the act's real waves (`--act=host --wave-from=271 / 281 / 291
--waves=10 --board=bonds --board-mult=1.07^(W-1) x k`, seeds 1-3), after the
Hallowed Light timing pass (shafts 80 px at 50 px/s, every 7 s / 5 s):

| stage (first wave) | k 0.5 | k 0.7 | k 1 |
|---|---|---|---|
| Silver Stair (271) | reg 8, mb W, Seraiel L 20-51% | reg 8, Seraiel W / L 0% / L 0% | all W |
| Wheel of Thrones (281) | reg 6-7, mb W, Throne L 48-59% | reg 7-8, Throne Dawn 1% / L 10% / W | all W |
| Empyrean (291) | reg 4-5, mb W, Voice L 73-94% | reg 7, Voice W / L 82% / L 69% | reg 8, Voice W / L 3% / W |

Reading: the shape of Acts IV-V (every miniboss falls where its regulars fall;
each boss is a gate a little above them and falls by k 1; the Voice, the act
and Part II finale, is the hardest, two seeds of three at k 1, as Paragon).
The rule dims about 8-9% of undead hits (`act rules: light_hits / undead_hits`
61 / 697, 53 / 801, 97 / 1070 at k 0.7 seed 1). No balance row was changed.
The `act10` board (a Throne of Bones and a Bound Ophan in the bonds board)
clears the Empyrean at k 0.7 on seeds 1-2 (Bound Ophan ~2 rolls a fight).

## Acts XIII-XIV: stage gates (DECISIONS A13-4, A14-3)

Same probe as Acts VIII-IX, at the waves these acts take once Acts X-XII sit
before them (361-420): `--act=concord|primeval --wave-from=W --waves=10
--board=bonds --board-mult=1.07^(W-1) x k`, seeds 1-3. "reg" = regular waves won
(of 8); then the miniboss and the boss (boss HP left when lost). The Ark row is
after the Harvester fix (k 0.5 measured before it).

| stage (first wave) | k 0.5 | k 0.7 | k 1 |
|---|---|---|---|
| Crash Site (361) | reg 7-8, mb W, Hive Mother L 68% / 80% / 22% | reg 8, mb W, Hive Mother W / L 33% / W | all W |
| Proving Moon (371) | reg 8, mb W, Vrask'Tal L 8% / 78% / 44% | reg 8, mb W, Vrask'Tal W / L 3% / W | all W |
| Ark of the Concord (381) | reg 8, mb W, Harvester L 71-85% | reg 8, mb W, Harvester L 38-57% | reg 8, mb W, Harvester W / L 1% / L 2% |
| Fern Basin (391) | reg 6-8, mb W, Scarmaw L 66-92% | reg 7-8, mb W, Scarmaw L 0% / L 29% / W | all W |
| Great Plain (401) | reg 8, mb W, Ironbrow L 63-75% | reg 8, mb W, Ironbrow W / W / L 20% | all W |
| Last Day (411) | reg 6, Thunderwing L 2% / 15% / 83%, Gravejaw L 15-95% | reg 6-7, mb W, Gravejaw L 90% / 74% / W | reg 8, mb W, Gravejaw L 45% / W / W |

Reading: every miniboss falls where its stage's regulars fall; every boss is a
gate above its regulars, the act finales (the Harvester, Old Gravejaw) hardest.
Abduction lifts 8-25 undead a stage set (more as the fights drag); Stampedes
trample about twice as many undead as enemies (the herd enters from the enemy
edge but the undead stand in its lane longer) and turn back 1-6 times a set.
## Act XV: stage gates (DECISIONS A15-1 .. A15-4)

Same probe at the act's real waves (`--act=wild --wave-from=421 / 431 / 441
--waves=10 --board=bonds --board-mult=1.07^(W-1) x k`, seeds 1-3; mb / boss =
result and the boss's HP left):

| stage (first wave) | k 0.5 | k 0.7 | k 1 |
|---|---|---|---|
| Greenwood (421) | reg 7-8, mb W, Stag King L 86-94% | reg 8, Stag King L 0% / 33% / 22% | all W |
| Fae Court (431) | reg 8, mb W, Summer Queen L 51-63% | reg 8, Queen W / L 13% / W | all W |
| World-Tree (441) | reg 4-6, mb W, Green Mother L 78-94% | reg 7-8, Green Mother L 34-85% | reg 8, Green Mother W / W / L 17% (1150 HP; at 1250 HP W on one seed) |

At k 1.2 the Green Mother falls on all three seeds. Reading: the Act X shape
(minibosses fall where their regulars fall; each boss is a gate a little above
them; the Green Mother, the campaign's last boss, is the hardest, two seeds of
three at k 1, as the Voice). The Fae Court's endless Summer (one turn a fight,
two with the Winter Prince) is gentler than the turning stages. Rule counters
at the World-Tree k 1 seed 1: turns 40, thickets 17 (12 cut free), sprouts 15,
claims 2. The `act15` board (a World-Root Warden and an Ossuary Oak in the
bonds board) reaches the Green Mother at k 0.7 and times out at 37% / 6%
(seeds 1-2; Ossuary Oak 8-13 lashes over the stage).

## Acts VI-VII: stage gates (DECISIONS A6-4, A7-4)

Same probe as Acts IV-V (`--wave-from=W --waves=10 --board=bonds
--board-mult=1.07^(W-1) x k`, seeds 1-3; "reg" = regular waves won of 8, then
the miniboss / boss result, boss HP left when lost). Odin's line counts Fenrir
with him (both must fall).

| stage (first wave) | k 0.5 | k 0.7 | k 1 |
|---|---|---|---|
| Barrow Fields (151) | reg 7-8, mb W, Hrimgar L 23-67% | reg 8, Hrimgar W / L 5% / W | all W |
| Valgard (161) | reg 8, mb W, Sigrun L 60-89% | reg 8, Sigrun L 19% / W / L 35% | all W |
| Vigrid (171) | reg 7-8, mb W, Odin L 73-85% | reg 8, Odin W / L 69% / L 71% | reg 8, Odin W / W / L 33% |
| Necropolis of Sand (181) | reg 8, mb W, Anubis T 43% / W / T 0% | all W | all W |
| Temple of the Lioness (191) | reg 6-8, mb W, Sekhmet L 26-47% | all W | all W |
| Hall of Two Truths (201) | reg 7-8, mb W, Osiris L 64-94% | reg 8, Osiris L 4-19% | all W |

Reading: as in Acts IV-V every miniboss falls wherever its stage's regulars
fall, and every boss is a gate a little above its regulars that falls by k 1;
Odin with Fenrir, the Act VI finale, falls on two seeds of three at k 1 (as
Paragon does), Osiris, the Act VII finale, on all three. Fixes from the first
probe: Odin 1000 -> 880 HP and Fenrir 520 / 13 -> 300 / 11 with a gentler
swallow (he walled k 1 on two seeds), Anubis 960 -> 1040 HP (he fell at k 0.5).
The regular waves of both acts are a little easier than Act V's at k 0.5;
left for the final balance pass. The multi-descent bot was not re-run past
wave 150 for these acts (its descents first reach 150 after 12-16 Reckonings).

## Acts XI-XII: stage gates (DECISIONS A11-4, A12-3)

Same probe as Acts VIII-IX, at the waves these acts take once Act X sits
before them (301-360): `--act=eye|empire --wave-from=W --waves=10
--board=bonds --board-mult=1.07^(W-1) x k`, seeds 1-3. "reg" = regular waves
won (of 8); then the miniboss and the boss (boss HP left when lost). After the
Vhal'Neth fixes (A11-4).

| stage (first wave) | k 0.5 | k 0.7 | k 1 |
|---|---|---|---|
| Gullhaven Harbour (301) | reg 8, Harbourmaster W, Merrow L 62-77% | reg 8, mb W, Merrow W / L 34% / L 3% | all W |
| the Hollow Archive (311) | reg 8, Librarian W, Archivist L 70-82% | all W | all W |
| Ul-Thalos (321) | reg 6-7, Grand Hierophant W, Vhal'Neth L 74-87% | reg 7, mb W, Vhal'Neth W / L 76% / L 60% | reg 8, mb W, Vhal'Neth W / L 8% / W |
| the Scrap Wastes (331) | reg 8, Trojan Horse W, Kestrel L 73% / W / L 46% | all W | all W |
| the Assembly Halls (341) | reg 6, Beta Build W, Motherboard L 45-97% | reg 7-8, mb W, Motherboard L 61% / L 14% / W | all W |
| the Iron Citadel (351) | reg 6-8, Valkyrie 2.0 W, Deus Ex Machina L 63-80% | reg 8, mb W, Deus L 6-43% | reg 8, mb W, Deus W / W / Dawn at 0% |

Reading: every miniboss falls where its stage's regulars fall; every boss is a
gate above its regulars and falls by k 1, the act finales (Ul-Thalos, the
Citadel) hardest. Line of Fire stopped 13-65 shots a stage on the front row
(seed 1, k 0.7); Claims raised 4-14 thralls a stage. Before A11-4 Vhal'Neth
stood at k 1 on two seeds with 66-77% left (her arms and blasts on a clump that
could not get round her). The `acts1112` board (the three new classes, each also
evolved) wins 25-28 of the 30 waves of each act at x0.8 on seeds 1-2.

## Later-class Bonds (DECISIONS B1-B6)

Measured on the test boards `later_a` (Pinned Down, Anchor and Stone, Broken
Guard, Carrion Swarm) and `later_b` (Searchlight, Fallen Choir, Black Ice,
Blood in the Water, Aegis of Tartarus), waves 301-310, seeds 1-8, board-mult
4e8 / 3e8 / 2.5e8 (fights of 10-25 s the board mostly wins), the older Bonds
switched off (`--bonds-off=flesh_rampart,killing_field,death_from_above,cold_blood,shatterfall`)
so each finisher's bonus is its new Bond's alone. **Lift** = the finisher's
damage from the mark bonus over the rest of its damage (`BattleUnit.mark_dealt`,
the autotest's `mark bonus lift:` line), pooled over the 24 runs (median in
brackets). The capstones and Aegis: `later_c` / `later_b` with the Bond on vs
`--bonds-off=<id>`, seeds 1-8 x board-mult 4e8 / 2.5e8. Target 5-15%
(Necropathy's pass aimed at 8-12% for a pair's finisher).

| Bond | Setter (here) -> finisher | Final numbers | Lift |
|---|---|---|---|
| Pinned Down | Iron Revenant area hits (shells, Missile Salvo) pin 6 s -> Archer | x1.75 | +11.0% (10.9) |
| Anchor and Stone | Spawn's Grasp stun + 3 s "held" -> Catapult boulder | x1.75, aim 0.8 | +7.6% (7.6) |
| Broken Guard | Oni's Kanabo / Bound stun + 8 s "held" -> Warrior | x2.5, aim 0.8 | +7.5% (7.7) (x1.75 + 3 s: +1.5%) |
| Searchlight | Gargoyle's Swoop mark -> Saucer beam | x2.0, aim 0.6 | +8.0% (8.0) (x1.75: +4%) |
| Carrion Swarm | Abomination's Stomp stagger -> Drone darts | x2.5, aim 0.8 | +7.1% (5.3) (x1.75: +2.5%) |
| Fallen Choir | Banshee's Dirge weaken -> Seraph feathers / dive | x2.5, aim 1.0 | +11.7% (10.9) (x1.6: +1.6%) |
| Black Ice | Frost Wraith (or any) chill / freeze -> Powder Wraith kegs and blade | x1.75 frozen / x1.4 chilled, no aim | +7.2% (6.9) (with aim: -17%) |
| Blood in the Water | Rogue's Dash Strike bleed + 10 s "bleeding" -> Blood Spawn | x3.0, aim 0.9 | +7.2% (4.2; no bleeding hit at all in 13 of 24 runs) (x1.75 + 3 s: +2.8%) |
| Aegis of Tartarus | Warder barriers x1.5 on Myrmidons; Myrmidons start warded 25% | (Shieldwall's shape) | Myrmidons fallen 42 -> 34 in 320 unit-fights (-19%); their damage +0.5%; wins 147 / 146 of 160 |
| The Unhallowed Legion | any 4 of the 12 front-line later classes | +10% damage, Rites +15% | those classes' damage +5.2%; wins 154 / 152 of 160 |
| The Rain of Ruin | any 3 of the 5 ranged later classes | +6% damage, +6% attack speed | those classes' damage +10.8% (Necropathy's +10% / +10%: +21-22%) |

Weakest: Blood in the Water (the Rogue bleeds only through Dash Strike, one or
two a fight, and dashes to the back line while the Blood Spawn holds the
front) and the "held" pair Broken Guard (the main game found "held" weak too):
both carry bigger bonuses and longer lingers than Necropathy's. Every
single-descent baseline is unchanged (the bots field no 2-star later-class
pair early). The act test boards that already held such classes gained Bonds:
`acts67`, `acts1314` the Unhallowed Legion, `acts89` the Legion and Aegis of
Tartarus (their checksums moved), `acts1112` Carrion Swarm; `acts45` and
`act10` are unchanged.

**The Lichdom curve with them** was measured on the idle loop (superseded,
see above; in git history before commit "Core loop rework").
