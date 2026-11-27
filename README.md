# Necropathy: Ossuary Tactics

An incremental auto battler set in Necropathy's universe: place the undead
horde on a 7 x 4 grid, watch it fight the factions of Part I (the Crimson
Covenant, the Black Tide, the Sanguine Court, the Last Line, the Shogunate;
the other ten acts later) on its own, and push a wave counter that never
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

The campaign (Part I, waves 1-150, and Part II's first two acts, waves 151-210;
then it wraps to Act I with the growth curve still climbing): Act I the Crimson Covenant (waves 1-30: the Desecrated
Graveyard, the Crimson March, the Sanctum; Sir Alaric, Marshal Vael,
Seraphine), Act II the Black Tide (31-60; **Boarding**: part of each wave lands
on your flank after 5 s; Captain Crow, Admiral Marrec, Captain Vandermere),
Act III the Sanguine Court (61-90; **Bloodfeast**: enemies heal on hit; Vargr,
Isolde Vane, Queen Carmilla and the Elder), Act IV the Last Line (91-120; **the
escalation clock**: the city calls reinforcements by tier; Don Marrow, General
Harrow, Paragon), Act V the Shogunate (121-150; **The Draw**: the first enemy
hit of a fight is an iai cut x3; Kage, Shogun Kurogane, Amaterasu), Act VI the
Hall of the Slain (151-180; **Berserkergang**: wounded enemies rage and hit
harder; Hrimgar, Sigrun, Odin with Fenrir, who swallows the wounded), Act VII
the Necropolis Dynasty (181-210; **Rebirth**: the fallen rise once unless an
area blow burns their Name; Anubis, Sekhmet, Osiris and Ammit), Act VIII the Olympian Republic (211-240; **Wrath of the Gods**:
telegraphed strikes hit both armies; Achilles, Zeus, Hades) and Act IX the
Inferno (241-270; **Temptation**: hell's kiss charms your strongest undead to
fight for it for a few seconds; Moloch, Lilith, the Morning Star). Part III
opens with Act XI the Ancient Eye (301-330 once Act X sits before it; **Claims**:
an undead that falls near a claimer rises as a hostile Drowned Thrall wearing
its body, and killing the thrall gives Soul meter back; Abbot Merrow, the
Archivist, Vhal'Neth and her arms) and Act XII the Electronic Empire (331-360;
**Line of Fire**: Empire shots stop on the first undead in their line, so the
front row shields the back, and the guns hit hard; Kestrel, the Motherboard,
Deus Ex Machina). Each stage
fight for it for a few seconds; Moloch, Lilith, the Morning Star), then (built
on this branch, waves 361-420 once Acts X-XII sit before them; here they follow
Act IX) Act XIII the Concord of Stars (**Abduction**: saucers lift your back-row
undead out of the fight for 6 s; the Hive Mother, Vrask'Tal, the Harvester) and
Act XIV the Age of Titans (**Stampedes**: telegraphed herds trample a lane of both
armies and turn back when hurt; Scarmaw, Old Ironbrow, Old Gravejaw). Each stage
has its own floor, enemy table and miniboss. Act-unlocked classes: Powder
Wraith (Vandermere), Blood Spawn (Carmilla), Fallen Seraph (Seraphine),
Fallen Hero (Paragon), Bound Oni (Amaterasu), Draugr Thane (Odin), Ushabti
Sentinel (Osiris), Myrmidon Shade (Hades), Succubus (Lilith), Archfiend (the
Morning Star), Spawn of the Deep (Vhal'Neth), Grave Drone (the Motherboard),
Iron Revenant (Deus Ex Machina), Bone Golem (Warriors' 10,000 kills); every act class evolves
(Magazine Lord, Nosferatu, Ossuary Titan, Seraph of Ruin, Black Paragon, Oni
Lord, Barrow King, Eternal Guard, Legion of Tartarus, Lilim Matriarch, Prince of Hell,
Leviathan, Wraith Drone, Deus Revenant). Part I systems: a 3-star unit holding its paired sigil evolves (gold
Morning Star), Ghost Saucer (the Harvester), Bonehorn (Old Gravejaw), Bone Golem (Warriors' 10,000 kills); every act class evolves
(Magazine Lord, Nosferatu, Ossuary Titan, Seraph of Ruin, Black Paragon, Oni
Lord, Barrow King, Eternal Guard, Legion of Tartarus, Lilim Matriarch, Prince of Hell, Black Mothership, Fossil Tyrant). Part I systems: a 3-star unit holding its paired sigil evolves (gold
ring, costs 2 Army Cap); bosses drop sigils; Commanders, ultimates and relics
are chosen between descents (logic; their panels come next).

The M1 battle view prototype is still there: `-- --view-board=bonds
--view-wave=10 --view-seed=1 --view-speed=1 [--view-act=ID] [--view-mult=X]`
(`--view-mult` scales the board to watch late bosses, e.g. `--view-wave=90
--view-seed=2 --view-mult=150` reaches the Elder; `--view-evolve`,
`--view-commander=ID`, `--view-ultimate=ID` preview the Part I systems).

Under the hood every fight is a `BattleSim`: both armies are one unit type,
stepped at a fixed 20 ticks/s, seeded `run_seed ^ wave`, with no nodes, so it
runs headless at thousands of ticks per second and replays exactly. The
battle view only reads it.

## Autotest and determinism

```bash
godot --headless --import
godot --headless -- --autotest --seed=1 [--waves=10] [--wave-from=1] [--board=default|weak|full|starter|menagerie|bonds|unlocks|acts45|acts67|acts89] [--board-mult=1] [--act=covenant|corsair|court|city|shogunate|norse|dynasty|pantheon|inferno] [--repeat=R]
godot --headless -- --autotest --seed=1 [--waves=10] [--wave-from=1] [--board=default|weak|full|starter|menagerie|bonds|unlocks|acts45|act10] [--board-mult=1] [--act=covenant|corsair|court|city|shogunate|host] [--repeat=R]
godot --headless -- --autotest --seed=1 [--waves=10] [--wave-from=1] [--board=default|weak|full|starter|menagerie|bonds|unlocks|acts45|acts67|acts89|acts1112] [--board-mult=1] [--act=covenant|corsair|court|city|shogunate|norse|dynasty|pantheon|inferno|eye|empire] [--repeat=R]
godot --headless -- --autotest --seed=1 [--waves=10] [--wave-from=1] [--board=default|weak|full|starter|menagerie|bonds|unlocks|acts45|acts67|acts89|acts1314] [--board-mult=1] [--act=covenant|corsair|court|city|shogunate|norse|dynasty|pantheon|inferno|concord|primeval] [--repeat=R]
godot --headless -- --autotest --seed=1 [--waves=10] [--wave-from=1] [--board=default|weak|full|starter|menagerie|bonds|unlocks|acts45|act10|act15] [--board-mult=1] [--act=covenant|corsair|court|city|shogunate|host|wild] [--repeat=R]
tools/determinism_check.sh      # the M1 exit check: 100 runs of one board + seed, one checksum
```

The autotest prints one line per wave (result, ticks, survivors, enemy count,
damage dealt by each side, Rites cast), a summary, a checksum of every
wave's final state, the board's kinships and bonds, Rites by class and one
line per miniboss / boss (phases reached, specials cast, result) and the act
rules' counters (`act rules: boarders=N blood_healed=X escalation_calls=N
reinforcements=N draw_cuts=N berserk=N reborn=N names_burned=N wrath_strikes=N wrath_hit_undead=N wrath_hit_enemy=N
tempted=N`, "none" in Act I). It never touches `user://`.
reinforcements=N draw_cuts=N shafts=N undead_hits=N light_hits=N`, "none" in Act I). It never touches `user://`.
Late bosses (campaign order): `--wave-from=40 --waves=1 --board=bonds
--board-mult=4` (Crow), `--wave-from=90 --waves=1 --seed=2 --board=bonds
--board-mult=150` (Carmilla and the Elder), `--wave-from=110 --waves=1
--board=bonds --board-mult=1500` (Harrow), `--wave-from=150 --waves=1
--board=bonds --board-mult=15000` (Amaterasu), `--wave-from=180 --waves=1
--board=bonds --board-mult=120000` (Odin and Fenrir), `--wave-from=210 --waves=1
--board=bonds --board-mult=700000` (Osiris and Ammit), `--act=pantheon --wave-from=211
--waves=10 --board=bonds --board-mult=1100000` (the Shores of Ilion and Achilles;
docs/BALANCE.md "Acts VIII-IX" for every stage); the `unlocks`, `acts45`, `acts67`
and `acts89` boards field the act-unlocked classes (`acts89` with their evolutions).
--board=bonds --board-mult=15000` (Amaterasu); the `unlocks` and `acts45`
boards field the act-unlocked classes. Act X (the Celestial Host, DECISIONS
A10): `--act=host --wave-from=291 --waves=10 --board=act10 --board-mult=5e8`
(the Empyrean and the Voice; the `act10` board fields a Bound Ophan and a
Throne of Bones); watch it with `--view-act=host --view-wave=300
--view-board=act10 --view-mult=5e8`.
docs/BALANCE.md "Acts VIII-IX" for every stage; `--act=eye|empire --wave-from=301|331`
and "Acts XI-XII" for Part III's first acts); the `unlocks`, `acts45`, `acts67`,
`acts89` and `acts1112` boards field the act-unlocked classes (`acts89` and
`acts1112` with their evolutions).
`acts89` and `acts1314` boards field the act-unlocked classes (`acts89` / `acts1314` with
their evolutions); Acts XIII-XIV at their real waves: `--act=concord|primeval
--wave-from=361|371|381|391|401|411 --waves=10 --board=bonds --board-mult=1.07^(W-1) x k`
(docs/BALANCE.md "Acts XIII-XIV").
--view-board=act10 --view-mult=5e8`. Act XV (the Turning Year, the campaign's
finale, DECISIONS A15): `--act=wild --wave-from=441 --waves=10 --board=act15
--board-mult=5.6e12` (the World-Tree and the Green Mother's Last Claim; the
`act15` board fields an Ossuary Oak and a World-Root Warden); watch it with
`--view-act=wild --view-wave=450 --view-board=act15 --view-mult=8e12`.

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
Baseline seed 1, 45 fights: `best_wave=9 bosses=[] checksum=2063600073` (re-recorded with Act X; before `best_wave=15 bosses=[10] checksum=336415610`)
`--screen-demo=<id>` plays a `ScreenDemoData` script with real mouse and key
events and saves screenshots (`tour`; `reckon` opens the Reckon dialog;
`acts` jumps to Acts II, IV and V with the act-unlocked classes and an evolved
unit, a demo-only shortcut). With `--meta-save` the check also runs the Shell's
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
the best wave every 50 fights, the Part I line (evolutions, sigils) and a
checksum. Baselines, 300 fights (campaign order, Part I systems on):

```
seed 1: best_wave=59 boss_first_clears=10@56 20@66 30@124 40@152 50@243 wall=wave 50 checksum=1202049607
seed 2: best_wave=69 boss_first_clears=10@41 20@59 30@93 40@122 50@189 60@256 wall=wave 60 checksum=1272041802
```
(Re-recorded with Act X (Turning Bones shifts the seeded sigil picks), DECISIONS A10; before: 936750402 / 2733045692 with Acts VI-IX, A6-A9 / J5: new sigils shift every
seeded sigil pick; before: 3794910779 / 1624666051 at Acts VI-VII's merge.)

### Meta layer (logic only, milestone 3)

```bash
godot --headless -- --autotest --meta-check --meta-save          # saves, backup, migration, Reckoning, offline, refunds: META CHECK OK
godot --headless -- --autotest --bot --descents=4 --seed=1       # Reckons and buys Ossuary rows between descents
```
Saves (`user://ossuary_save.json` + a backup), the offline estimate from the
last 10 farm fights, the Reckoning (Soul Ash), the Ossuary, difficulty and the
Profane Oath. The multi-descent bot's table and the tuning are in
`docs/BALANCE.md` ("Part I integrated"). Baselines (integration, DECISIONS
J1-J4): 2 descents seed 1 49 / 77 checksum=3124640388 (the CI run, re-recorded at the
Prestige II merge: masteries, DECISIONS L8, lift a class past level 25 into a +5%
mastery; before 470462448 with Acts VIII-IX's sigils, A8-3); 20 descents (before
Acts VIII-IX and masteries; not re-run since) seed 1 checksum=194584430, seed 2
3951360043, seed 3 1575725106 (wave 150 first cleared in descent 13 / 16 / 12).
Single-descent (`--bot=N`), screen-check and fixed-board baselines do not move
with masteries (no MetaState there).

### Prestige II and endgame (logic only, milestone 5 systems)

```bash
godot --headless -- --autotest --bot --descents=40 --seed=1 --lichdom   # Lichdom cycles with automation
```
Lichdom (Phylacteries), automation, masteries, skip-farm (`FarmSkip`), the
Last Claim, Oath trials and achievements; checked by `--meta-check`
(EndgameCheck). API in CLAUDE.md "Prestige II and endgame API"; the bot's
cycle table in `docs/BALANCE.md` ("Prestige II").

### Part I systems (logic only, milestone 4)

Evolutions, sigils, Commanders, the Soul meter and ultimates, relics (API in
CLAUDE.md "Part I systems API", decisions S1-S14). `--bot [--commander=ID]
[--ultimate=ID] [--relics=a,b]` adds a `bot: evolutions=... sigils_found=...`
line; `--run-check` / `--meta-check` cover them; the battle view previews them
with `--view-evolve --view-commander=ID --view-ultimate=ID`. The fixed-board
autotest checksum is unchanged (no Commander, ultimate or sigil by default).

### Part I on the main screen (DECISIONS W1-W8)

- Right rail: the next boss (long names wrap or drop a tier, full name as a
  tooltip; hover / tap the portrait for the act's rule), Reckon + Ossuary, and
  the Commander box: portrait and name (hover: perk, aura, ultimate), the
  ultimate's state, the Soul meter, Cast (U / pad left stick) and Auto (also
  in Settings; farm, the bot and the checks always auto-cast).
- Class panel tabs Levels / Sigils: the selected unit's slots, the Act IV+
  shop sigil (Buy), the inventory. Equip by drag, tap a sigil then a unit, or
  keys / pad; tap a held sigil to take it off; Pin with the Reliquary. An
  evolution by sigil shows its name in gold with a short flourish. Recipes
  appear only once discovered.
- Act rules banner in the top bar (escalation calls, Boarding, The Draw,
  ultimates); hover / tap the wave label for the act's rule.
- Loadout (Ossuary → Loadout, and Continue on a fresh descent with no
  Commander): Commander, ultimate, relics (buy with Soul Ash, slot them);
  picks only between descents. Codex (title / pause menu): units, evolutions,
  Commanders, records.
- `--screen-check` also equips / unequips / evolves by sigil, buys the shop
  sigil, fits every boss name in the rail, casts manually through the screen
  and matches a headless cast at the same tick (`screen: part1 cast_tick=...`),
  and with the Shell picks a Commander and an ultimate and buys and slots a
  relic. Demo: `--screen-demo=part1`. Web test hook:
  `index.html?ot_flags=--autoplay=11` (the bot plays the real save fast to wave
  11, then hands it back).

### Prestige II on the main screen (DECISIONS X1-X9)

- Right rail, once the endgame is near: Lichdom (gold when open, else the
  wave it opens at) and Claim (the Last Claim, once wave 300 was cleared).
  Lichdom asks first (Cancel focused) with the Phylacteries paid, the unit /
  Bone multiplier before and after, what resets and what stays; then the
  new cycle starts and the Vault opens. Phylacteries show beside Soul Ash in
  the menus once earned.
- Vault (title / pause menu): Automation (buy with Phylacteries, On / Off,
  Bone reserve, Auto-Reckon wave or "Peak", three formation-memory boards)
  and Trials (play an Oath trial on the board, then Claim its reward).
  Automation's actions after a fight show as soul-teal banners; Auto-Reckon
  happens between fights with a gold banner.
- Skip (top bar, while farming): farm waves resolve without being drawn
  (6 ms of each frame), with "Skipping · waves/s · +Bone" in the banner slot;
  any board action, Fight, Push or a prestige stops it cleanly. A minimised
  window skips farm waves by itself.
- Last Claim: the label names its two acts ("Last Claim · VII + III · Wave
  N"), the rail its record and depth. Codex: Masteries and Feats tabs; Records
  add Lichdoms, Phylacteries, the Last Claim record, trials. A newly earned
  feat is a gold banner.
- `--screen-check` also takes a Lichdom from the rail, buys / switches /
  steps automation in the Vault, saves and picks a formation board, sees
  auto-level act after a fight, enters the Last Claim and plays a two-act
  wave, plays a trial on the board (its checksum must equal `Trials.play()`)
  and claims it, checks a skipped farm run against the same fights watched
  (`screen: skip fights=... checksum=... watched=...`) and saves / loads all
  of it (with `--meta-save`). Demo: `--screen-demo=endgame`.

## Tree

- `scripts/combat/`: the simulation (BattleSim, BattleUnit, BattleShot, UnitAI,
  CombatResolver, Rites + `rites/`, SpatialHash).
- `scripts/enemies/`: formations (FormationBuilder), the campaign map
  (Campaign), enemy traits (EnemyTrait + `traits/`), boss kits (BossKit +
  `bosses/`) and the act rules (ActRule + `rules/`).
- `scripts/data/acts/`: one data file per later act (its act row, stages, kinds).
- `scripts/run/`: the descent (RunState, Shop, Merge, Descent, Economy,
  Evolutions, Sigils) and its bot / self-checks (RunBot, RunCheck, Part1Check).
- `scripts/meta/`, `scripts/save/`: the meta layer (MetaState, MetaModifiers,
  Ossuary, Prestige, Offline, Unlocks, Loadout, LoadoutModifiers, MetaBot,
  MetaCheck) and the save file.
- `scripts/screen/`: the main screen (MainScreen and its panels, the scripted
  demo, the phone TouchRail) and the Shell with its menus (TitleMenu,
  OssuaryScreen, SettingsScreen, OfflineCard).
- `scripts/view/`: the battle view, unit sprites, the attack effects layer.
- `scripts/data/`: every tunable number.
- `scripts/core`, `fx`, `ui`, `audio`: shared infrastructure copied from
  Gravewatch (SpriteBank and the sharp-pixel shader, the UI kit and type
  tiers, a lean sampled-sound player).
- `assets/`: only the art and sounds in use (the undead and their evolutions,
  Commanders, the seven acts' enemies and bosses, projectiles and effects, a
  floor per stage, icons, the UI kit, fonts).

## Known limits

- Acts I-IX (waves 1-270) exist; past 270 the campaign wraps to Act I.
  The portrait (phone) layout is not built.
- Sigils, Commanders, ultimates and relics have no screen panels yet (logic,
  bots and checks only); the main screen shows evolved units, sigil drops and
  the cost-based Army Cap.
- Balance numbers are first-pass TUNING values.
- No music yet; sound effects only.
- The Web build was checked in headless Chromium (desktop and an 844 x 390
  touch viewport), not on a real phone.

## Credits

Art, sound effects and fonts come from Necropathy and Gravewatch (see
`assets/audio/LICENSES.md` and the OFL texts in `assets/fonts/`).
