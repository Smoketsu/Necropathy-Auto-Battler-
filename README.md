# Necropathy: Ossuary Tactics

An auto battler with incremental meta progression, set in Necropathy's
universe: place the undead horde on a 7 x 4 grid, watch it fight the fifteen
acts' factions (waves 1-450, then on) round after round until your lives run
out; how far the run got pays Soul Ash for permanent upgrades, so the next
run goes further. Godot 4.3, GDScript, GL Compatibility. Design:
`docs/GDD.md` (revised by owner decision, Dec 2026); decisions it does not
cover: `docs/DECISIONS.md` (the core loop: rows Z1-Z15); agent guide:
`CLAUDE.md`.

## How to play

Open the project and press Play: a run starts on the main screen.

- **A round:** plan, then press **Fight** (F). Planning: the shop at the bottom
  is fresh every round for free; **buy** (click an offer or 1-5), **reroll**
  (R, 2 Bone) or **lock** (L) it, **sell** by dragging a unit onto the shop or
  with S (you get everything it cost back), raise the **Necromancer Level**
  (Army Cap and better shop odds), equip sigils, and **place** units: drag
  from the bench onto your grid (the left one), or tap then tap. Three copies
  merge into a 2-star, three 2-stars into a 3-star. Between fights the enemy
  grid shows the NEXT formation; during a fight the board is locked.
- **Win or lose, the run moves on** to the next wave: no fight is ever
  replayed. Every round pays Bone: 5 (+1 every 10 rounds, at most +3), +1 for
  a win (+3 for a stage boss), +1 interest per 10 Bone you hold when the fight
  ends (at most +5). The top bar shows the Bone and the next round's income
  (hover it for the parts).
- **Lives** (top bar): a run starts with 4. A lost fight costs one, a lost
  stage boss two; beating an act's final boss gives one back. At 0 the run is
  over: the results card shows the wave reached, rounds, bosses beaten and the
  **Soul Ash** paid (it grows with the wave reached). Then **Ossuary** (spend
  it, pick the next run's start act, difficulty, Oath and Loadout) or
  **Descend** (the next run at once). Abandon (pause menu, confirmed) ends a
  run by the same rule. The right rail shows what ending now would pay.
- **Start act:** once an act's final boss has fallen, a run may start at the
  next act, arriving with a kit (Necromancer Level 7, 70 Bone to draft with, 4
  free rerolls), so a run stays about 15-30 minutes as you grow.
- **Placement:** three cells are marked each stage, on both grids (Consecrated Ground,
  the High Tomb, the Open Grave), and the 12 base classes care who stands beside them.
  Tap a marked cell or a unit for its rule; green beads help, red ones hinder
  (`--screen-demo=placement`).
- **Vows:** a kinship at its top tier asks you for one of two vows, each a gain with a
  cost (Spirit: Rites 80% faster but 20% more damage taken, or 35% less damage taken but
  no faster Rites). Tap its row in the Kin tab to swap the vow between fights, free. An
  evolved unit counts twice toward its kinships, and the classes won from later acts are
  Turncoats as well: their first hit on each foe is harder (`--screen-demo=vows`).
- **Boons:** after every 5th wave you pick 1 of 3 boons for the rest of the run
  (a later start act begins with 4 picks). Your boons show in the left rail.
- **Cursed Ground:** before wave 8 of every stage you choose the next fight: the
  normal wave, or a harder one (foes +60%, or +45% and a second act's rule) that
  pays an extra boon, 2 sigils or 25 Bone if you win. A loss costs the usual life.
- **Counters:** Blade blows beat Light bodies, Shot beats Swift (Heavy resists),
  Soul beats Heavy (Swift resists). The corner of the board says what the next
  wave is made of; point at a foe for its card. Skirmishers placed behind row 1
  leap to the enemy back line. After 25 s the Last Hour makes every blow stronger.
- **Fight tab** (bottom right): what each unit dealt, took and healed last fight.
- Winning 3+ or losing 2+ fights in a row pays extra Bone.
- **March** (off by default) starts each round by itself after a 2 s pause.
- **Portrait** (a phone held upright, any window taller than wide; DECISIONS
  P1-P8): the enemy grid sits above yours, the bench under the board, and a
  tab bar at the bottom (Shop, Kin, Boss, Army) opens one drawer at a time
  above the bench: the shop (offers, Reroll, Lock, Level), the kinships and
  Bonds, the boss rail (the run's Soul Ash, Ossuary, the Commander, Soul meter
  and Cast), the army and sigils. Tap the open tab to close it. Drag a unit
  onto the tab bar to sell it. The layout switches live when the device turns.
- The left rail tracks kinships (counts and thresholds, gold when on) and the
  Bonds you are close to (25 Bonds, the active ones first); hover or focus a
  row for its hint. The right rail shows the next boss. The Army tab (bottom
  right) lists each owned class's best copy, its stats and the copies toward
  the next star. Hover any unit or offer for its card.
- Space pauses, Tab cycles the watch speed 1x / 2x / 4x. Everything works with
  arrows + Enter and a gamepad (D-pad + A, X reroll, Y lock, hold B sell, Start
  pause, RB speed, LB fight).

The campaign: fifteen acts of 30 waves, waves 1-450; a run goes on past 450
with the growth curve still climbing (the **Last Claim**: two acts' rules in
every wave). Part I: Act I the Crimson Covenant (waves 1-30:
the Desecrated Graveyard, the Crimson March, the Sanctum; Sir Alaric, Marshal
Vael, Seraphine), Act II the Black Tide (31-60; **Boarding**: part of each wave
lands on your flank after 5 s; Captain Crow, Admiral Marrec, Captain
Vandermere), Act III the Sanguine Court (61-90; **Bloodfeast**: enemies heal on
hit; Vargr, Isolde Vane, Queen Carmilla and the Elder), Act IV the Last Line
(91-120; **the escalation clock**: the city calls reinforcements by tier; Don
Marrow, General Harrow, Paragon), Act V the Shogunate (121-150; **The Draw**:
the first enemy hit of a fight is an iai cut x3; Kage, Shogun Kurogane,
Amaterasu). Part II: Act VI the Hall of the Slain (151-180; **Berserkergang**:
wounded enemies rage; Hrimgar, Sigrun, Odin with Fenrir), Act VII the
Necropolis Dynasty (181-210; **Rebirth**: the fallen rise once unless an area
blow burns their Name; Anubis, Sekhmet, Osiris and Ammit), Act VIII the
Olympian Republic (211-240; **Wrath of the Gods**: telegraphed strikes hit both
armies; Achilles, Zeus, Hades), Act IX the Inferno (241-270; **Temptation**:
hell's kiss charms your strongest undead for a few seconds; Moloch, Lilith, the
Morning Star), Act X the Celestial Host (271-300; **Hallowed Light**: sweeping
shafts dim the undead inside; Seraiel, the Throne, the Voice). Part III: Act XI
the Ancient Eye (301-330; **Claims**: an undead that falls near a claimer rises
as a hostile Drowned Thrall wearing its body; Abbot Merrow, the Archivist,
Vhal'Neth), Act XII the Electronic Empire (331-360; **Line of Fire**: Empire
shots stop on the first undead in their line; Kestrel, the Motherboard, Deus Ex
Machina), Act XIII the Concord of Stars (361-390; **Abduction**: saucers lift
your back-row undead out of the fight for 6 s; the Hive Mother, Vrask'Tal, the
Harvester), Act XIV the Age of Titans (391-420; **Stampedes**: telegraphed herds
trample a lane of both armies and turn back when hurt; Scarmaw, Old Ironbrow,
Old Gravejaw) and Act XV the Turning Year (421-450; **the Turning Year**: the
seasons turn inside the fight; the Stag King, the Summer Queen, the Green
Mother, who borrows the other acts' rules). Each stage has its own floor, enemy
table and miniboss. Act-unlocked classes: Powder Wraith (Vandermere), Blood
Spawn (Carmilla), Fallen Seraph (Seraphine), Fallen Hero (Paragon), Bound Oni
(Amaterasu), Draugr Thane (Odin), Ushabti Sentinel (Osiris), Myrmidon Shade
(Hades), Succubus (Lilith), Archfiend (the Morning Star), Bound Ophan (the
Voice), Spawn of the Deep (Vhal'Neth), Grave Drone (the Motherboard), Iron
Revenant (Deus Ex Machina), Ghost Saucer (the Harvester), Bonehorn (Old
Gravejaw), Ossuary Oak (the Green Mother), Bone Golem (Warriors' 10,000 kills);
every act class evolves (Magazine Lord, Nosferatu, Ossuary Titan, Seraph of
Ruin, Black Paragon, Oni Lord, Barrow King, Eternal Guard, Legion of Tartarus,
Lilim Matriarch, Prince of Hell, Throne of Bones, Leviathan, Wraith Drone, Deus
Revenant, Black Mothership, Fossil Tyrant, World-Root Warden). Part I systems: a
3-star unit holding its paired sigil evolves (gold ring, costs 2 Army Cap);
bosses drop sigils; Commanders, ultimates and relics are chosen between
runs.

The M1 battle view prototype is still there: `-- --view-board=bonds
--view-wave=10 --view-seed=1 --view-speed=1 [--view-act=ID] [--view-mult=X]`
(`--view-mult` scales the board to watch late bosses, e.g. `--view-wave=90
--view-seed=2 --view-mult=150` reaches the Elder; `--view-evolve`,
`--view-commander=ID`, `--view-ultimate=ID` preview the Part I systems).

Under the hood every fight is a `BattleSim`: both armies are one unit type,
stepped at a fixed 20 ticks/s, seeded `run_seed ^ wave`, with no nodes, so it
runs headless at thousands of ticks per second and replays exactly. The
battle view only reads it.

The 12 Act I classes and their evolved forms play posed attacks (wind-up, slash, a short hold on contact,
recovery) baked from their own sprites: poses in `tools/attack_rigs/*.json`, rebuilt with
`python3 tools/attack_strips.py` (numpy, opencv-python-headless, pillow) and an `--import`.
Every other unit leans and lunges in code; the dead are thrown from the blow (DECISIONS AA1-AA4).

## Autotest and determinism

```bash
godot --headless --import
godot --headless -- --autotest --seed=1 [--waves=10] [--wave-from=1] [--board=default|weak|full|starter|menagerie|bonds|unlocks|acts45|acts67|acts89|act10|acts1112|acts1314|act15|later_a|later_b|later_c] [--bonds-off=a,b|all] [--board-mult=1] [--act=covenant|corsair|court|city|shogunate|norse|dynasty|pantheon|inferno|host|eye|empire|concord|primeval|wild] [--repeat=R]
tools/determinism_check.sh      # the M1 exit check: 100 runs of one board + seed, one checksum
```

The autotest prints one line per wave (result, ticks, survivors, enemy count,
damage dealt by each side, Rites cast), a summary, a checksum of every
wave's final state, the board's kinships and bonds, damage dealt and units
fallen by class, the share of each class's damage from Bond mark bonuses
(`mark bonus lift: archer=+11.0% ...`), Rites by class and one
line per miniboss / boss (phases reached, specials cast, result) and the act
rules' counters (`act rules: boarders=N blood_healed=X escalation_calls=N
reinforcements=N draw_cuts=N berserk=N reborn=N wrath_strikes=N tempted=N
shafts=N claimed=N shielded=N abducted=N stampedes=N turns=N ...`, "none" in
Act I). It never touches `user://`.
Late bosses (campaign order): `--wave-from=40 --waves=1 --board=bonds
--board-mult=4` (Crow), `--wave-from=90 --waves=1 --seed=2 --board=bonds
--board-mult=150` (Carmilla and the Elder), `--wave-from=110 --waves=1
--board=bonds --board-mult=1500` (Harrow), `--wave-from=150 --waves=1
--board=bonds --board-mult=15000` (Amaterasu), `--wave-from=180 --waves=1
--board=bonds --board-mult=120000` (Odin and Fenrir), `--wave-from=210 --waves=1
--board=bonds --board-mult=700000` (Osiris and Ammit); a whole act at its real
waves: `--act=<id> --wave-from=W --waves=10 --board=bonds
--board-mult=1.07^(W-1) x k` (docs/BALANCE.md, one section per act). The
`unlocks`, `acts45`, `acts67`, `acts89`, `act10`, `acts1112`, `acts1314` and
`act15` boards field the act-unlocked classes (with evolutions from `acts89`
on); e.g. `--act=wild --wave-from=441 --waves=10 --board=act15
--board-mult=5.6e12` (the World-Tree and the Green Mother's Last Claim), watched
with `--view-act=wild --view-wave=450 --view-board=act15 --view-mult=8e12`.
The `later_a` / `later_b` / `later_c` boards carry the eleven later-class Bonds
(DECISIONS B1-B6): `--wave-from=301 --waves=10 --board-mult=4e8`, and
`--bonds-off=<id>` for the same run without one (docs/BALANCE.md "Later-class
Bonds"; `--screen-demo=bonds` / `bonds_portrait` show them on the screen).

### Baseline (seed 1, default board, 10 waves)

```
summary: wins=9 losses=1 timeouts=0 ticks=2309
checksum=3238666480
```
(Re-recorded with the combat overhaul, DECISIONS K1-K6; seed 2: 2382855180.
Before: 79440478, recorded with the core loop rework, DECISIONS Z4: the enemy curve gained an
early ramp, x0.5 at wave 1 to x1 at wave 50, so every early wave is weaker;
before 1259972472. Seed 2 with `--board=weak --waves=20 --act=covenant`:
389061651.) A change that must not affect combat keeps this checksum.

### Main screen

```bash
godot --headless -- --autotest --screen-check[=200] --seed=1  # headless screen check
godot -- --screen-bot --screen-speed=2 --seed=3                # watch the bot play the real screen
xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 -- --seed=3 --screen-demo=tour --screen-shots=/tmp/shots
```
The screen check runs the real screen headless: scripted actions (buy, drag,
tap, swap, merge, the Necromancer Level, reroll, lock, sell, every refusal, the
board lock in a fight, lives and income in the top bar, a lost boss round and
the run's last life; `screen: actions ok (N checks)`), then a whole run (at most
N fights) played by RunBot THROUGH the screen, whose checksum must equal the
bot's (`matches_bot=yes`). Baseline seed 1: `fights=30 best_wave=29 lives=0
over=true checksum=4008159475` (the same as `--bot --seed=1`).
`--screen-demo=<id>` plays a `ScreenDemoData` script with real mouse and key
events and saves screenshots (`run`: a whole run, the results card, the
Ossuary, Descend and the second run; `abandon` the pause menu's Abandon and its
dialog; `tour`;
`acts` jumps to Acts II, IV and V with the act-unlocked classes and an evolved
unit, a demo-only shortcut; `portrait` plays the portrait screen: the shop
drawer, tap-tap and drag placement, selling on the tab bar, every tab, a
fight, Sir Alaric, every menu, then a rotation; `rotate` only the rotation;
`rects` prints the targets' layout rects for browser drivers). The check runs
its actions in landscape, then the portrait layout's checks (`screen: layouts
ok`: the column, every drawer, a round trip to landscape) and the actions
again in portrait, and the bot run goes through the portrait screen
(`--layout=portrait|landscape` forces a layout anywhere; a tall window or
`xvfb-run ... --resolution 720x1560` shows the portrait demo). It first runs the
Shell's meta actions (a whole run to 0 lives, the results card, the Ossuary from
it: a buy, the start-act picker with the kit, refund, the Loadout; Descend; a
second run abandoned from the pause menu; a Lichdom in the Ossuary; a wave past
450; an Oath trial; with `--meta-save` also save then load mid-run, the same
round and lives, and the save code; `screen: meta actions ok`).

### Menus and saves

A launch loads `user://ossuary_save.json` (version 5; a version-4 save of the
idle loop keeps its meta, drops its run and gets the retired Ossuary rows'
Soul Ash back, DECISIONS Z11) and shows the title menu (Continue / Ossuary /
Trials / Codex / Settings / Abandon / Quit), or the results card when the saved
run had ended. The game saves after every fight, every Ossuary change, on quit
and when the page is hidden; a reload resumes the run at the same round with
the same lives. The Ossuary: trees as tabs, Refund all, and between runs the
start act, difficulty and Profane Oath pickers, the Loadout, Descend and (once
open) Lichdom. Settings: volume, music, Reduce motion, scientific numbers, 8x
watch speed (after Grim Haste), auto ultimate, save code backup / restore, New
game. On a phone in landscape a thumb column (Fight, speed, Pause, Reroll, Lock,
Level, Menu) fills the spare width. In portrait every menu reflows to the
720-wide column (the header on two rows, tab rows that wrap, narrower panels and
fewer grid columns: `MenuData.PORTRAIT` through `MenuScreen.lay()`), and an open
menu is rebuilt when the device turns.

### Web build

```bash
mkdir -p build/web && touch build/.gdignore
godot --headless --export-release "Web" build/web/index.html   # templates: web_nothreads_*.zip
python3 tools/patch_web_audio.py build/web/index.js            # always (also runs the GL patch)
sh tools/web_music.sh build/web                                # always: the songs beside the page (music/<stage>.ogg)
cd build/web && python3 -m http.server 8765                    # open http://localhost:8765
```
CI exports it on every push (artifact `OssuaryTactics-web`, `music/` included); nothing is published.
**To publish, copy the whole of `build/web/` recursively** (`index.*` AND the `music/` folder): the
45 songs are not in `index.pck` on the Web; a stage's song is fetched from `music/` beside the page
when the board reaches it (DECISIONS Q1-Q2; without the folder the game plays on silently).
`tools/ot_music_check.js` checks that in Chromium (song requests, a blocked `music/`, output level).
`tools/ot_web_shot.js` drives it in headless Chromium: viewport px taps, plus
`ltap:x,y` / `ldrag:x1,y1,x2,y2` in layout px (a real CDP touch drag on a touch
viewport) and `resize:WxH` (a rotation); `?ot_flags=--layout=portrait` forces a layout.

### Run layer

```bash
godot --headless -- --autotest --run-check                       # round rules, money rules, the clamp: RUN CHECK OK
godot --headless -- --autotest --bot --seed=1 [--repeat=R] [--start-act=N]   # the bot plays one run to 0 lives
#   --placement=on|blind|off       marks and neighbours; blind = the bot ignores them, off = they do not exist (default on)
#   --vows=0|1                    which of a top kinship tier's two vows the bot keeps (default 0, the first)
#   --paths=never|always|careful   when the bot takes Cursed Ground (default careful: with 3 lives or more)
```
A run (DECISIONS Z1-Z6): lives, a round's pay (base + win bonus + interest),
flat prices, the start-act kit, no replayed fight. Bone stays a float holding a
whole number, clamped at 1e300 (DECISIONS O1-O3). The bot summary (`bot:`
lines) gives the start and best wave, rounds, wins / losses, lives left after
each loss (`wave:lives`), boss first clears (`wave@round`), Bone earned /
spent, the board, minutes at 1x (fight time + 15 s planning a round), the Soul
Ash the run's end pays, the Part I line, the Cursed Ground fights
(`wave:curse:reward:W|L`) and a checksum. Baselines (fresh run, no
meta):

```
seed 1: start=1 best_wave=29 rounds=30 minutes=16.4 checksum=4008159475
seed 2: start=1 best_wave=19 rounds=20 minutes=9.6 checksum=444179124
seed 3: start=1 best_wave=29 rounds=30 minutes=15.8 checksum=3786170380
```

### Meta layer

```bash
godot --headless -- --autotest --meta-check --meta-save          # end of a run, Ossuary, Lichdom, masteries, migrations: META CHECK OK
godot --headless -- --autotest --bot --runs=40 --seed=1 [--lichdom]   # runs back to back with the Ossuary in between
```
The end of a run pays Soul Ash (`Prestige.end_run()`), the Ossuary, difficulty,
the Profane Oath, start acts, Lichdom (Phylacteries, between runs), masteries
(lifetime kills), the Last Claim past wave 450, Oath trials and achievements;
`--meta-check` also migrates a real version-4 save (`tools/fixtures/save_v4.json`).
The multi-run bot prints per run the start wave, wave reached, rounds, minutes,
Soul Ash, bosses, losses, what it bought and its board, each Lichdom, the
progression curve and a checksum; its tables are in `docs/BALANCE.md`.
Baseline (the CI run) `--bot --runs=4 --seed=1`: waves 29 / 44 / 54 / 57,
checksum=1663004634.

### Part I systems (logic only, milestone 4)

Evolutions, sigils, Commanders, the Soul meter and ultimates, relics (API in
CLAUDE.md "Part I systems API", decisions S1-S14). `--bot [--commander=ID]
[--ultimate=ID] [--relics=a,b]` adds a `bot: evolutions=... sigils_found=...`
line; `--run-check` / `--meta-check` cover them; the battle view previews them
with `--view-evolve --view-commander=ID --view-ultimate=ID`. The fixed-board
autotest checksum is unchanged (no Commander, ultimate or sigil by default).
All 54 Necropathy characters are Commanders (DECISIONS N1); `--screen-demo=commanders`
screenshots the Loadout's scrolling list and the Codex tab.

### Part I on the main screen (DECISIONS W1-W8)

- Right rail: the next boss (long names wrap or drop a tier, full name as a
  tooltip; hover / tap the portrait for the act's rule), the Soul Ash the
  run's end pays now, the record, the Ossuary, and
  the Commander box: portrait and name (hover: perk, aura, ultimate), the
  ultimate's state, the Soul meter, Cast (U / pad left stick) and Auto (also
  in Settings; the bot and the checks always auto-cast).
- Class panel tabs Army / Sigils: the owned classes (best stars, stats, copies
  toward the next star); the selected unit's slots, the
  shop sigil (Buy), the inventory. Equip by drag, tap a sigil then a unit, or
  keys / pad; tap a held sigil to take it off; Pin with the Reliquary. Forge:
  select a unit that holds a sigil, pick another, and the gold row shows what
  the two become (or drop one sigil on the other). It is permanent and keeps
  both stats, both evolutions and adds their keywords (Bleed, Chill, Barrier,
  Haste). `--screen-demo=forge` shows it; `--bot --forge=off` measures without. An
  evolution by sigil shows its name in gold with a short flourish. Recipes
  appear only once discovered.
- Act rules banner in the top bar (escalation calls, Boarding, The Draw,
  ultimates); hover / tap the wave label for the act's rule.
- Loadout (Ossuary → Loadout, and Continue on a fresh run with no
  Commander): Commander, ultimate, relics (buy with Soul Ash, slot them);
  picks only between runs. Codex (title / pause menu): units, evolutions,
  Commanders, masteries, feats, records.
- `--screen-check` also equips / unequips / evolves by sigil, buys the shop
  sigil, fits every boss name in the rail, casts manually through the screen
  and matches a headless cast at the same tick (`screen: part1 cast_tick=...`),
  and with the Shell picks a Commander and an ultimate and buys and slots a
  relic. Demo: `--screen-demo=part1`. Web test hook:
  `index.html?ot_flags=--autoplay=11` (the bot plays the real save fast to wave
  11, or to the run's end, then hands it back).

### Lichdom, trials and the Last Claim on the screen (DECISIONS Z8, Z13)

- Lichdom: between runs, a gold Lichdom button in the Ossuary once wave 100
  was won in the cycle; it asks first (Cancel focused) with the Phylacteries
  paid, the unit multiplier before and after, what resets and what stays.
  Phylacteries earned show beside Soul Ash in the menus.
- Trials (title / pause menu): play an Oath trial on the board, then Claim its
  reward.
- Past wave 450 the label names the wave's two acts ("Last Claim · VII + III ·
  Wave N"). Codex: Masteries (lifetime kills toward the next level) and Feats
  tabs; Records add Lichdoms, Phylacteries, the Last Claim record, trials. A
  newly earned feat is a gold banner. Demo: `--screen-demo=endgame`.

## Tree

- `scripts/combat/`: the simulation (BattleSim, BattleUnit, BattleShot, UnitAI,
  CombatResolver, Rites + `rites/`, SpatialHash).
- `scripts/enemies/`: formations (FormationBuilder), the campaign map
  (Campaign), enemy traits (EnemyTrait + `traits/`), boss kits (BossKit +
  `bosses/`) and the act rules (ActRule + `rules/`).
- `scripts/data/acts/`: one data file per later act (its act row, stages, kinds).
- `scripts/run/`: the run (RunState, Shop, Merge, Descent, Economy,
  Boons, Paths, Evolutions, Sigils) and its bot / self-checks (RunBot, Policy, RunCheck,
  OverhaulCheck, Part1Check, SynergyCheck).
- `scripts/meta/`, `scripts/save/`: the meta layer (MetaState, MetaModifiers,
  Ossuary, Prestige (the end of a run), Lichdom, Masteries, LastClaim, Trials,
  Achievements, Unlocks, Loadout, LoadoutModifiers, MetaBot, MetaCheck,
  EndgameCheck) and the save file.
- `scripts/screen/`: the main screen (MainScreen and its panels, the scripted
  demo, the phone TouchRail, the portrait PortraitTabs) and the Shell with its menus (TitleMenu,
  OssuaryScreen, BoonScreen, PathScreen, RunOverCard, TrialsScreen, LoadoutScreen, CodexScreen, SettingsScreen).
- `scripts/view/`: the battle view, unit sprites, the attack effects layer.
- `scripts/data/`: every tunable number.
- `scripts/core`, `fx`, `ui`, `audio`: shared infrastructure copied from
  Gravewatch (SpriteBank and the sharp-pixel shader, the UI kit and type
  tiers, the portrait / landscape pick `Orientation`, a lean sampled-sound player).
- `assets/`: only the art and sounds in use (the undead and their evolutions,
  Commanders, the seven acts' enemies and bosses, projectiles and effects, a
  floor per stage, icons, the UI kit, fonts).

## Known limits

- Balance numbers are TUNING values from the bot (docs/BALANCE.md); the
  MetaBot buys no relics or Commanders, so a player who does goes faster.
- Wave 450 was not reached by the bot in this pass (80 runs: best 254 on seed
  1, four Lichdoms); the projection is in docs/BALANCE.md.
- The Web build was checked in headless Chromium (desktop, 844 x 390 touch,
  and portrait 390 x 844, 412 x 915 and 820 x 1180 touch), not on a real phone.
  On a tablet in portrait the 720-wide column is centred (side bands stay empty).

## Credits

Art, sound effects, music and fonts come from Necropathy and Gravewatch (see
`assets/audio/LICENSES.md` and the OFL texts in `assets/fonts/`). The 45 stage songs
are Necropathy's original music (`tools/audio/compose.py` there), rendered with the
GeneralUser GS v1.471 soundfont by S. Christian Collins (free for any music use; the
soundfont itself is not shipped). The board's stage picks the song (`Sfx.play_music()`,
DECISIONS N2); Settings has a Music slider.
