# Necropathy: Ossuary Tactics

An incremental auto battler set in Necropathy's universe: place the undead
horde on a 7 x 4 grid, watch it fight the holy Crimson Covenant (and, later,
all fifteen acts' factions) on its own, and push a wave counter that never
stops climbing. Godot 4.3, GDScript, GL Compatibility. Design: `docs/GDD.md`;
decisions it does not cover: `docs/DECISIONS.md`; agent guide: `CLAUDE.md`.

## How to play (milestone 2: the main screen)

Open the project and press Play: a fresh descent starts on the main screen.

- **Buy** undead from the shop at the bottom (click an offer or press 1-5).
  The price is soul-teal when you can afford it, crimson when you cannot;
  each card shows the tier, the kinship and the copies left in the pool.
  Three copies of a class merge into a 2-star unit, three 2-stars into a 3-star.
- **Place** them: drag a unit from the bench onto your grid (the left one), or
  tap it and then tap a cell. The Army Cap ("Army 2/3") limits the board;
  raise it with the **Level** button (Necromancer Level, also better shop odds).
- **Fight**: the first wave waits for the Fight button (F); after that March On
  starts the next wave 2 s after each fight. Between fights the enemy grid shows
  the NEXT formation; during a fight the board is locked (changes apply next
  wave) but the shop, bench and levels keep working.
- A win pays Bone and advances the wave; a loss drops back one wave into
  **Farm** mode (the crimson tag): you replay that wave for Bone until you press
  **Push**. A stage boss's first clear pays ten times and a free reroll.
- **Class levels** (bottom right) raise every copy of a class; each button shows
  the real change ("HP 108->117") and its cost.
- **Sell** by dragging a unit onto the shop (the cards show "Sell +N") or with S
  on the selected unit. **Reroll** (R) and **Lock** (L) the offers.
- The left rail tracks kinships (counts and thresholds, gold when on) and the
  Bonds you are close to; hover or focus a row for its hint. The right rail
  shows the next boss. Hover any unit or offer for its card.
- Space pauses, Tab cycles the watch speed 1x / 2x / 4x. Everything works with
  arrows + Enter and a gamepad (D-pad + A, X reroll, Y lock, hold B sell, Start
  pause, RB speed, LB fight).

There are no saves yet: each launch is a new descent. The M1 battle view
prototype is still there: `-- --view-board=bonds --view-wave=10 --view-seed=1 --view-speed=1`.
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

### Main screen

```bash
godot --headless -- --autotest --screen-check[=45] --seed=1   # headless screen check
godot -- --screen-bot --screen-speed=2 --seed=3                # watch the bot play the real screen
xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 -- --seed=3 --screen-demo=tour --screen-shots=/tmp/shots
```
The screen check runs the real screen headless: scripted actions (buy, drag,
tap, swap, merge, levels, reroll, lock, sell, every refusal, the board lock in
a fight; `screen: actions ok (N checks)`), then N fights played by RunBot
THROUGH the screen, whose checksum must equal `--bot=N`'s (`matches_bot=yes`).
Baseline seed 1, 45 fights: `best_wave=15 bosses=[10] checksum=2815907607`.
`--screen-demo=<id>` plays a `ScreenDemoData` script with real mouse and key
events and saves screenshots (`tour`; `reckon` plays the bot to wave 26 and
opens the Reckon dialog). With `--meta-save` the check also runs the Shell's
meta actions (Reckon, an Ossuary buy and refund, the pickers, save then load,
the save code; `screen: meta actions ok`).

### Menus and saves (milestone 3)

A launch loads `user://ossuary_save.json`, pays the offline estimate and shows
its card ("While You Slept"), else the title menu (Continue / Ossuary /
Settings / Quit). The game saves after every fight, every Ossuary change, on
quit and when the page is hidden. The right rail holds Reckon (from wave 25,
with the Soul Ash it pays now and what the next stage adds) and the Ossuary
(trees as tabs, Refund all, difficulty and Profane Oath pickers between
descents). Settings: volume, Reduce motion, scientific numbers, 8x watch speed
(after Grim Haste), save code backup / restore, New game. On a phone in
landscape a thumb column (Fight, speed, Pause, Reroll, Lock, Level, Menu)
fills the spare width.

### Web build

```bash
mkdir -p build/web && touch build/.gdignore
godot --headless --export-release "Web" build/web/index.html   # templates: web_nothreads_*.zip
python3 tools/patch_web_audio.py build/web/index.js            # always (also runs the GL patch)
cd build/web && python3 -m http.server 8765                    # open http://localhost:8765
```
CI exports it on every push (artifact `OssuaryTactics-web`); nothing is published.

### Run layer (milestone 2)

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
seed 1: best_wave=69 boss_first_clears=10@40 20@62 30@119 40@144 50@175 60@271 wall=wave 30 checksum=3900164943
seed 2: best_wave=69 boss_first_clears=10@41 20@59 30@84 40@134 50@169 60@262 wall=wave 40 checksum=1763683398
```
(Re-recorded with the Part I systems: the bot now equips the sigils bosses and
minibosses drop and evolves its 3-star units; before them both seeds stopped
at wave 59, checksums 4273193034 / 1131747795.)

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

### Acts IV-V (the Last Line, the Shogunate)

```bash
godot --headless -- --autotest --act=city --wave-from=91 --waves=30 --board=acts45 --board-mult=300
godot --headless -- --autotest --act=shogunate --wave-from=121 --waves=30 --board=acts45 --board-mult=3000
godot -- --view-board=acts45 --view-act=shogunate --view-wave=20   # look at Shogun Kurogane
```
Each act is one data file (`scripts/data/acts/`), its own rule (`scripts/enemies/rules/`:
the escalation clock's reinforcement calls; The Draw's iai cuts), three stages
with their own floors and enemy tables, three minibosses, three bosses with
phases and strike poses, and one unlockable class (Fallen Hero by Paragon,
Bound Oni by Amaterasu). The autotest adds an `act rule:` line. Stage gates:
`docs/BALANCE.md` "Acts IV-V".
`docs/BALANCE.md`. Baselines, 3 descents (with the Part I systems): seed 1
best waves 87 / 89 / 99 checksum=904887949; seed 2 59 / 87 / 99
checksum=913950174 (before them: 59 / 89 / 99 checksum=1935292208 and
69 / 99 / 99 checksum=2970969170).

### Part I systems (logic only, milestone 4)

Evolutions, sigils, Commanders, the Soul meter and ultimates, relics (API in
CLAUDE.md "Part I systems API", decisions S1-S14). `--bot [--commander=ID]
[--ultimate=ID] [--relics=a,b]` adds a `bot: evolutions=... sigils_found=...`
line; `--run-check` / `--meta-check` cover them; the battle view previews them
with `--view-evolve --view-commander=ID --view-ultimate=ID`. The fixed-board
autotest checksum is unchanged (no Commander, ultimate or sigil by default).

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
- `scripts/screen/`: the main screen (MainScreen and its panels, the scripted
  demo, the phone TouchRail) and the Shell with its menus (TitleMenu,
  OssuaryScreen, SettingsScreen, OfflineCard).
- `scripts/view/`: the battle view, unit sprites, the attack effects layer.
- `scripts/data/`: every tunable number.
- `scripts/core`, `fx`, `ui`, `audio`: shared infrastructure copied from
  Gravewatch (SpriteBank and the sharp-pixel shader, the UI kit and type
  tiers, a lean sampled-sound player).
- `assets/`: only the art and sounds in use (Act I units, Covenant enemies,
  their projectiles and effects, the Graveyard floor, the UI kit, fonts).

## Known limits

- Only Act I's three stages exist. The portrait (phone) layout is not built.
- The shop, bench, stars, levels and Bone exist as logic only (no screen yet);
  saves, offline, Reckoning and the Ossuary exist as logic only too (no menus
  yet). Acts I-III exist (waves 1-90; past 90 the campaign wraps to Act I).
  yet). Acts I, IV and V exist; IV and V join the campaign order once
  Acts II-III do (until then `--act=city|shogunate` plays them).
- Balance numbers are first-pass TUNING values.
- No music yet; sound effects only.
- The Web build was checked in headless Chromium (desktop and an 844 x 390
  touch viewport), not on a real phone.

## Credits

Art, sound effects and fonts come from Necropathy and Gravewatch (see
`assets/audio/LICENSES.md` and the OFL texts in `assets/fonts/`).
