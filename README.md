# Necropathy: Ossuary Tactics

An incremental auto battler set in Necropathy's universe: place the undead
horde on a 7 x 4 grid, watch it fight the holy Crimson Covenant (and, later,
all fifteen acts' factions) on its own, and push a wave counter that never
stops climbing. Godot 4.3, GDScript, GL Compatibility. Design: `docs/GDD.md`;
decisions it does not cover: `docs/DECISIONS.md`; agent guide: `CLAUDE.md`.

## What runs now (milestone 1, "Combat prototype")

Open the project and press Play: a fixed test board (three Skeleton Warriors,
a Crypt Warder, an Undead Mage, two Skeletal Archers, a Grave Mender) fights
Covenant formations wave after wave. A win advances the wave, a loss drops
back one; the next wave starts by itself after 2 s. The button in the top bar
cycles the watch speed 1x / 2x / 4x. Act I content (milestone 2): the twelve
base classes with their Rites, the seven Kinships and fourteen Bonds
(`scripts/combat/synergies.gd`), Act I's three stages (waves 1-30, then they
wrap) with their own enemy tables, three minibosses and Sir Alaric, Marshal
Vael and Grand Inquisitor Seraphine with telegraphed attacks and phases.
Acts II and III (waves 31-90, then the campaign wraps): the Black Tide (the
Smuggler's Cutter, the Treasure Galleon, the Maelstrom; its rule Boarding
lands part of each wave on your flank after 5 s) and the Sanguine Court
(Ravensmoor, the Witchwood, Castle Sanguis; Bloodfeast heals enemies on hit),
each stage with its own floor, enemy table, miniboss and boss (Captain Crow,
Admiral Marrec, Captain Vandermere, Vargr, Isolde Vane, Queen Carmilla and
the Elder), plus four act-unlocked classes (Powder Wraith, Blood Spawn, Bone
Golem, Fallen Seraph). View flags: `-- --view-board=bonds --view-wave=10
--view-seed=1 --view-speed=1 [--view-mult=X]` (`--view-mult` scales the board
to watch late bosses, e.g. `--view-wave=90 --view-seed=2 --view-mult=150`
reaches the Elder).

Under the hood every fight is a `BattleSim`: both armies are one unit type,
stepped at a fixed 20 ticks/s, seeded `run_seed ^ wave`, with no nodes, so it
runs headless at thousands of ticks per second and replays exactly. The
battle view only reads it.

## Autotest and determinism

```bash
godot --headless --import
godot --headless -- --autotest --seed=1 [--waves=10] [--wave-from=1] [--board=default|weak|full|starter|menagerie|bonds] [--board-mult=1] [--act=covenant] [--repeat=R]
tools/determinism_check.sh      # the M1 exit check: 100 runs of one board + seed, one checksum
```

The autotest prints one line per wave (result, ticks, survivors, enemy count,
damage dealt by each side, Rites cast), a summary, a checksum of every
wave's final state, the board's kinships and bonds, Rites by class and one
line per miniboss / boss (phases reached, specials cast, result) and the act
rules' counters (`act rules: boarders=N blood_healed=X`). It never touches
`user://`. Late bosses: `--wave-from=40 --waves=1 --board=bonds
--board-mult=4` (Crow), `--wave-from=90 --waves=1 --seed=2 --board=bonds
--board-mult=150` (Carmilla and the Elder); the `unlocks` board fields the four
act-unlocked classes.

### Baseline (seed 1, default board, 10 waves)

```
summary: wins=5 losses=5 timeouts=0 ticks=2481
checksum=1259972472
```
(Act I content changed it from M1's 3628673546: the default board now has the
Bone and Clergy kinships, and waves follow the stage tables with the opening,
the miniboss and Alaric.)
A change that must not affect combat keeps this checksum.

### Run layer (logic only, milestone 2)

```bash
godot --headless -- --autotest --run-check                 # money rules: RUN CHECK OK
godot --headless -- --autotest --bot[=300] --seed=1 [--repeat=R]   # the bot plays one descent
```
The bot summary (`bot:` lines) gives the best wave, fights, Bone earned /
spent, the board's stars, the class levels, the first fight's result, the
fight of each stage boss's first clear (`wave@fight`), the wave it walled at,
the best wave every 50 fights and a checksum. Baselines, 300 fights (Act I
repeats past wave 30, prices x1.35 per lap):

```
seed 1: best_wave=59 boss_first_clears=10@40 20@59 30@130 40@143 50@243 wall=wave 50 checksum=1372482404
seed 2: best_wave=59 boss_first_clears=10@42 20@65 30@98 40@147 50@234 wall=wave 50 checksum=924087088
```
(Acts II-III changed them: waves 31+ are the Black Tide, so the waves past 30
are Crow at 40 and Marrec at 50 instead of Act I's second lap. Before:
seed 1 checksum=4273193034, seed 2 checksum=1131747795.)

### Meta layer (logic only, milestone 3)

```bash
godot --headless -- --autotest --meta-check --meta-save          # saves, backup, migration, Reckoning, offline, refunds: META CHECK OK
godot --headless -- --autotest --bot --descents=4 --seed=1       # Reckons and buys Ossuary rows between descents
```
Saves (`user://ossuary_save.json` + a backup), the offline estimate from the
last 10 farm fights, the Reckoning (Soul Ash), the Ossuary, difficulty and the
Profane Oath. The multi-descent bot's table and the tuning are in
`docs/BALANCE.md`. Baselines with Acts II-III, 4 descents: seed 1 best waves
59 / 77 / 79 / 99 (walls: Vandermere 60, Vargr's stage 78, Isolde 80, Isolde
80 beaten in descent 4) checksum=975628690; seed 2 59 / 79 / 79 / 99
checksum=314508010; 3 descents seed 3: 59 / 69 / 88 checksum=4074614526.
(Before Acts II-III, 3 descents on Act I laps: seed 1 59 / 89 / 99
checksum=1935292208; seed 2 69 / 99 / 99 checksum=2970969170.)

## Tree

- `scripts/combat/`: the simulation (BattleSim, BattleUnit, BattleShot, UnitAI,
  CombatResolver, Rites + `rites/`, SpatialHash).
- `scripts/enemies/`: formations (FormationBuilder), the campaign map
  (Campaign), enemy traits (EnemyTrait + `traits/`) and boss kits (BossKit +
  `bosses/`).
- `scripts/run/`: the descent (RunState, Shop, Merge, Descent, Economy) and
  its bot / self-check (RunBot, RunCheck).
- `scripts/meta/`, `scripts/save/`: the meta layer (MetaState, MetaModifiers,
  Ossuary, Prestige, Offline, Unlocks, MetaBot, MetaCheck) and the save file.
- `scripts/view/`: the battle view, unit sprites, the attack effects layer.
- `scripts/data/`: every tunable number.
- `scripts/core`, `fx`, `ui`, `audio`: shared infrastructure copied from
  Gravewatch (SpriteBank and the sharp-pixel shader, the UI kit and type
  tiers, a lean sampled-sound player).
- `assets/`: only the art and sounds in use (Act I units, Covenant enemies,
  their projectiles and effects, the Graveyard floor, the UI kit, fonts).

## Known limits

- The shop, bench, stars, levels and Bone exist as logic only (no screen yet);
  saves, offline, Reckoning and the Ossuary exist as logic only too (no menus
  yet). Acts I-III exist (waves 1-90; past 90 the campaign wraps to Act I).
- Balance numbers are first-pass TUNING values.
- No music yet; sound effects only.
- The Web export preset and shell are copied from Gravewatch but the Web build
  has not been exported or tested in this repo yet.

## Credits

Art, sound effects and fonts come from Necropathy and Gravewatch (see
`assets/audio/LICENSES.md` and the OFL texts in `assets/fonts/`).
