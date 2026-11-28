# Balance notes

## Milestone 3: the wall and the faster second descent (GDD §12.2, §13.1)

Exit: "the bot's waves-per-hour curve shows a clear wall and a faster second
descent". Tool: the multi-descent bot (MetaBot), empty meta save, Necromancer
difficulty, no Oath:

```bash
G=/home/user/tools/godot/Godot_v4.3-stable_linux.x86_64
$G --headless -- --autotest --bot --seed=1 --descents=4
$G --headless -- --autotest --bot --seed=2 --descents=4
```

Policy (all knobs in `MetaData.BOT_*`): RunBot's turn each fight; Reckon once
the Reckoning is open and no new best wave came for 60 fights (or after 800
fights); spend Soul Ash on the cheapest affordable row of `BOT_OSSUARY`,
repeatedly. Hours are sim hours at the 1x pace (each fight's ticks + the 2 s
March On pause), the same clock the offline estimate uses (DECISIONS M3).
"to prev best" = sim hours until this descent reached the previous descent's
best wave.

### Before tuning (first-pass data: Marrow / Bones 4 Soul Ash x1.35, +15%; stall 40 fights)

| seed | descent | best wave | at (h) | fights | Soul Ash | Soul Ash / h | wall | to prev best |
|---|---|---|---|---|---|---|---|---|
| 1 | 1 | 29 | 0.41 | 122 | 5 | 7.6 | 30 | - |
| 1 | 2 | 58 | 0.71 | 229 | 23 | 25.9 | 59 | 0.4 h |
| 1 | 3 | 59 | 0.60 | 180 | 24 | 30.8 | 60 | 0.6 h |

Descent 1 Reckoned at Seraphine's door (the bot needs ~50 farm fights to beat
her; a 40-fight stall was too impatient), then 5 Soul Ash bought one level:
descent 2 reached wave 29 no faster (0.4 h vs 0.41 h). No exit.

### After tuning (three changes)

1. `MetaData.BOT_STALL_FIGHTS` 40 -> 60: the bot waits out a boss gate the
   levels can close (I4: Seraphine falls ~50 fights after the bot reaches her).
2. Necrotic Marrow / Sharpened Bones: 2 Soul Ash x1.3 per level (was 4 x1.35),
   Grave Tithe 3 x1.3 (was 5 x1.35): a first Reckoning (~25-35 Soul Ash) buys
   3-4 levels of each.
3. Necrotic Marrow / Sharpened Bones +20% per level (was +15%): one first
   Reckoning is about x1.6 HP and x1.6 damage, enough for the lap-2 Seraphine
   (wave 60) that stopped seed 1's second descent at +15%.

The Soul Ash formula stays the GDD's (0.5 x (W/10)^2.2 x M).

| seed | descent | best wave | at (h) | fights | Soul Ash | Soul Ash / h | wall | to prev best |
|---|---|---|---|---|---|---|---|---|
| 1 | 1 | 59 | 1.41 | 320 | 24 | 14.7 | 30 | - |
| 1 | 2 | 89 | 1.56 | 358 | 61 | 33.0 | 59 | 0.5 h |
| 1 | 3 | 99 | 1.14 | 323 | 77 | 56.2 | 100 | 0.8 h |
| 1 | 4 | 89 | 0.44 | 183 | 67 | 92.8 | 90 | - |
| 2 | 1 | 69 | 1.39 | 374 | 35 | 22.5 | 40 | - |
| 2 | 2 | 99 | 1.45 | 364 | 77 | 47.0 | 60 | 0.4 h |
| 2 | 3 | 99 | 1.06 | 281 | 85 | 65.0 | 100 | 1.1 h |
| 2 | 4 | 99 | 0.82 | 222 | 93 | 87.0 | 100 | 0.8 h |

Curves (best wave every 0.5 sim h):
```
seed 1 d1: 0.5:29 1.0:49 1.5:59      d2: 0.5:58 1.0:79 1.5:85   d3: 0.5:69 1.0:89   d4: 0.5:89
seed 2 d1: 0.5:39 1.0:57 1.5:69      d2: 0.5:79 1.0:88 1.5:99   d3: 0.5:79 1.0:89   d4: 0.5:87 1.0:99
```

Reading: descent 1 walls (its most lost pushes are at Seraphine, wave 30, or
the lap-2 Alaric, wave 40; it tops out at 59 / 69). Descent 2 reaches descent 1's best ~3x
faster (0.5 h vs 1.4 h) and goes 30 waves further. Soul Ash per hour climbs
every descent (15 -> 33 -> 56 -> 93 on seed 1). Descents 3-4 meet the next
wall at waves 90-100 (lap-3 / lap-4 bosses, all still Act I's stages): a
fourth descent's Reckoning can come early (seed 1 d4 stopped at 89 after a
60-fight stall), so the stall rule is a bot policy, not a player model.

Open (at the time): only Act I existed, so every wall past wave 30 was a re-lapped Act I
boss (superseded by "Part I integrated" below); Head Start, Legion of Bone and the Oath are barely bought by the bot's
cheapest-first policy at these Soul Ash amounts and are untested for balance.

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

## Part I integrated: the multi-descent bot over Acts I-V (DECISIONS J1-J4)

All three branches merged (Acts II-III, Acts IV-V, the Part I systems): the
campaign order is waves 1-150 (I-V), then Act I again with the curve still
climbing. `--autotest --bot --descents=20 --seed=S` (MetaBot: Reckons after 60
fights without a new best or at 800 fights, buys Ossuary rows cheapest-first;
no Commander, ultimate or relic; sigils and evolutions on). Best wave of each
descent (the wall, the wave with the most lost pushes, in brackets):

| seed | d1 | d2 | d3 | d4 | d5 | d6 | d7 | d8 | d9 | d10 | d11 | d12 | d13 | d14 | d15 | d16 | d17 | d18 | d19 | d20 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 49 (50) | 89 (78) | 109 (80) | 99 (100) | 117 (116) | 129 (130) | 137 (138) | 129 (130) | 129 (130) | 119 (120) | 149 (118) | 149 (150) | 159 (160) | 149 (150) | 159 (120) | 159 (160) | 159 (160) | 159 (160) | 159 (160) | 159 (160) |
| 2 | 59 (40) | 79 (70) | 88 (89) | 109 (100) | 109 (80) | 117 (105) | 119 (120) | 109 (110) | 136 (118) | 139 (140) | 139 (140) | 146 (147) | 147 (120) | 149 (120) | 137 (119) | 159 (160) | 149 (140) | 169 (160) | 138 (120) | 169 (170) |
| 3 | 59 (39) | 79 (80) | 88 (89) | 117 (108) | 109 (110) | 137 (110) | 119 (120) | 118 (110) | 145 (120) | 149 (120) | 149 (137) | 159 (160) | 149 (150) | 118 (119) | 159 (160) | 147 (148) | 169 (170) | 176 (177) | 174 (175) | 159 (160) |

Wave 150 (Amaterasu, the first Lichdom gate) first falls in descent 13 / 16 /
12 (17-21 sim hours of play in all); checksums 194584430 / 3951360043 /
1575725106 (seeds 1-3, 20 descents), 7-8 min wall each. Every one of the 15
bosses is beaten by every seed (Shogun Kurogane and Amaterasu from descent
11-16). Per-descent Soul Ash climbs 16-24 -> ~200-300.

Reading against GDD §12.2: each boss is a real gate that falls (the walls
march boss by boss: Crow / Marrec 40-50, Vargr / Isolde 70-80, Don Marrow /
Harrow / Paragon 100-120, Kage / the Shogun 130-140, then the wrapped Act I
lap's Sir Alaric at 160); no rule ends every run (Boarding, Bloodfeast, the
escalation clock and The Draw are all passed). Two soft spots, left for the
final balance pass rather than tuned here: the FIRST descent stalls at 49-59
(GDD: 60-80; Crow and Marrec wall it, as before the merge), and descents 7-11
plateau at Paragon / Kage (120-130) for several Reckonings. No balance row
was changed in the integration (no J balance rows).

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

## Prestige II: Lichdom cycles (DECISIONS L1-L9)

`--autotest --bot --descents=40 --seed=1 --lichdom` (this branch has Acts I-V
only: waves 1-150, then the campaign wraps to Act I with the curve still
climbing; Acts VI+ were not in the worktree). The bot Reckons as before (60
fights without a new best, or Auto-Reckon once bought), takes the Lichdom
after 2 descents without a new cycle best, buys automation cheapest-affordable
in `BOT_AUTOMATION` order. Masteries count from descent 1 (+5% per level).

| cycle | descents | sim hours | best wave | Phylacteries (+) | total | automation bought |
|---|---|---|---|---|---|---|
| 1 | 13 | 19.7 | 169 | 3 | 3 | auto-level, auto-equip, formation memory |
| 2 | 6 | 7.1 | 179 | 3 | 6 | auto-shop |
| 3 | 6 | 7.5 | 229 | 4 | 10 | Auto-Reckon |
| 4 | 10 | 5.1 | 287 | 5 | 15 | - |
| 5 | 5 | 2.9 | 349 | 6 | 21 | - |

Reading against GDD §9.1 / §13.1: the first Lichdom takes ~20 sim hours of
continuous 1x play (13 descents; wave 150 first falls in descent 10), i.e.
2-5 days at 4-10 h of play a day; offline time pays Bone only, so idle days
stretch it. The second cycle is clearly faster (7 h, 6 descents) and goes
further; later cycles keep shortening without running away (with a cubic
Phylactery formula, tried first, cycle 5 paid 324 Phylacteries and every
descent hit the 800-fight cap: rejected, L1). Auto-Reckon "at the peak" makes
descents ~0.5 h from cycle 3 on (its minimum time; Soul Ash per hour still
climbs). Masteries lift the first descent from 49 to 69 (GDD target 60-80).
Untested: the Lichdom pace with Acts VI-XV in the campaign (waves past 150
are wrapped Act I laps here), Last Claim depth (the bot never enters it), the
automation prices against a human's choices.

Oath trials at their data (fixed): Hardened Faith 8/10 waves, Purge the
Unholy 8/10 (both lost: hard), Vengeful Dead, Blunted Bones, Tide and Blade
5/5 (won).

Seed 2 (`--descents=16 --seed=2 --lichdom --repeat=2`, identical on repeat,
checksum 2949398029): first Lichdom after 16 descents, 22.3 sim hours, best
wave 179, +3 Phylacteries. Seed 1, 40 descents: checksum 3271053968.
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

## The full curve: Lichdom cycles over the fifteen acts (DECISIONS L10, re-run after O1)

`--autotest --bot --descents=200 --seed=S --lichdom` with all fifteen acts in
campaign order (waves 1-450, then Act I laps with the growth still climbing;
the bot never enters the Last Claim), re-run after the overflow fix (DECISIONS
O1-O3: Bone and costs are floats; before, Bone per win overflowed int64 from
about wave 470 once ~29 Phylacteries multiplied it, and paid 1 Bone a win). No
balance data changed. Both runs stopped after 24 cycles (~103 descents).

Seed 1:

| cycle | descents | sim hours | best wave | Phylacteries (+) | total | automation bought |
|---|---|---|---|---|---|---|
| 1 | 10 | 16.2 | 159 | 3 | 3 | auto-level, auto-equip, formation memory |
| 2 | 7 | 8.3 | 179 | 3 | 6 | auto-shop |
| 3 | 8 | 10.2 | 239 | 4 | 10 | Auto-Reckon |
| 4 | 10 | 5.1 | 279 | 5 | 15 | - |
| 5 | 10 | 5.3 | 348 | 6 | 21 | - |
| 6 | 5 | 3.1 | 419 | 8 | 29 | - |
| 7 | 5 | 3.7 | 550 | 11 | 40 | - |
| 8 | 4 | 3.2 | 699 | 13 | 53 | - |
| 9 | 4 | 3.4 | 800 (bot cap) | 16 | 69 | - |
| 10-24 | 3 each | 2.6-2.8 each | 800 (bot cap) | 16 each | 85 ... 309 | - |

Seed 2:

| cycle | descents | sim hours | best wave | Phylacteries (+) | total | automation bought |
|---|---|---|---|---|---|---|
| 1 | 10 | 14.3 | 159 | 3 | 3 | auto-level, auto-equip, formation memory |
| 2 | 10 | 15.9 | 209 | 4 | 7 | auto-shop, Auto-Reckon |
| 3 | 8 | 4.0 | 229 | 4 | 11 | - |
| 4 | 6 | 3.0 | 269 | 5 | 16 | - |
| 5 | 7 | 3.8 | 349 | 6 | 22 | - |
| 6 | 4 | 2.5 | 418 | 8 | 30 | - |
| 7 | 4 | 3.1 | 549 | 10 | 40 | - |
| 8 | 4 | 3.2 | 690 | 13 | 53 | - |
| 9 | 4 | 3.4 | 800 (bot cap) | 16 | 69 | - |
| 10-24 | 3 each | 2.6-2.8 each | 800 (bot cap) | 16 each | 85 ... 309 | - |

Wave 450 first falls in cycle 7's second descent on both seeds: descent 52
after 50.0 sim hours of continuous 1x play (seed 1, best 539 in that descent),
descent 47 after 45.2 sim hours (seed 2, best 549).

What the fix changed: cycles 1-6 are identical to the pre-fix run (same
descents, hours, waves, Phylacteries: nothing overflowed there), and so is the
descent and the hour of the first wave-450 clear. From cycle 7 the old numbers
(479 / 509 / 536 on seed 1, 478 / 519 on seed 2: "+30-70 waves a cycle") were
the overflow's wall, not the game's: Bone per win had collapsed to 1, so class
levels stopped. Corrected, cycle 7 reaches ~550, cycle 8 ~700, and from cycle 9
every descent that starts from wave 1 wins every fight up to the bot's
`MetaData.BOT_MAX_FIGHTS` = 800 cap (best wave 800 at fight 800, no lost push);
the 0.5 h Auto-Reckon descents in between (Head Start 50) end at ~430-445.
So nothing walls past wave 450: the late game runs away from the enemy curve
(E(w) = 1.07^(w-1)) once ~40+ Phylacteries (x1.25 each) and uncapped Bone
compound, and the true depth past 800 is not measured (the bot's cap, not the
game's). Phylacteries per cycle top out at +16 because the bot's best is
pinned at 800.

Reading for the owner's open question on late-cycle pace: the early game is
untouched (first descent walls at 49-50, Alaric / Vael / Seraphine first clear
in descent 1, wave 150 in descent ~9-10, 14-16 sim h). The first clear of wave
450 still needs 7 Lichdom cycles and ~45-50 sim hours (2-3 weeks at a few hours
a day). After it, the corrected curve is steeper than recorded before: each
cycle takes ~3 sim hours and from cycle 9 (~60 sim h) the bot is effectively
unbounded. If the late game should stay a climb (GDD §9.1's 2-5 days a cycle),
candidates for the final balance pass: a steeper E(w) past wave 450 (or past
300), a Phylactery curve that flattens (diminishing x1.25), or Bone growth
below enemy growth also counting the Phylactery factor. No change made here:
the corrected curve does not stall before 450, so the brief's rule was "do not
tune".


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

**The Lichdom curve with them** (`--bot --descents=62 --seed=1 --lichdom`,
checksum 3880071435 -> 1276108360; zero errors). The run splits from the old one
in descent 5 (Act V waves, where the bot first fields 2-star later-class pairs);
with the eleven Bonds switched off (`--bonds-off=...`) the 11-descent baseline
reproduces 3646119702 exactly, so the change is theirs alone:

| cycle | descents | sim hours | best wave | Phylacteries (+) | total |
|---|---|---|---|---|---|
| 1 | 11 | 17.2 | 159 | 3 | 3 |
| 2 | 11 | 17.8 | 209 | 4 | 7 |
| 3 | 11 | 5.5 | 249 | 4 | 11 |
| 4 | 5 | 2.6 | 269 | 5 | 16 |
| 5 | 7 | 3.8 | 349 | 6 | 22 |
| 6 | 5 | 3.2 | 430 | 8 | 30 |
| 7 | 5 | 3.9 | 559 | 11 | 41 |
| 8 | 4 | 3.2 | 706 | 14 | 55 |
| 9 (open) | 3 | 3.0 | 800 (bot cap) | 16 | 55 |

The same shape as "The full curve" above: the early cycles slightly slower (the
seeded picks moved), cycles 6-8 a few waves further, the run-away to the bot cap
still from cycle 9; nothing new runs away.
