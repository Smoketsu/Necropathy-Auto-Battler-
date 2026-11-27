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
cycles the watch speed 1x / 2x / 4x.

Under the hood every fight is a `BattleSim`: both armies are one unit type,
stepped at a fixed 20 ticks/s, seeded `run_seed ^ wave`, with no nodes, so it
runs headless at thousands of ticks per second and replays exactly. The
battle view only reads it.

## Autotest and determinism

```bash
godot --headless --import
godot --headless -- --autotest --seed=1 [--waves=10] [--board=default|weak|full] [--act=covenant] [--repeat=R]
tools/determinism_check.sh      # the M1 exit check: 100 runs of one board + seed, one checksum
```

The autotest prints one line per wave (result, ticks, survivors, enemy count,
damage dealt by each side, Rites cast), a summary and a checksum of every
wave's final state. It never touches `user://`.

### Baseline (seed 1, default board, 10 waves)

```
summary: wins=5 losses=5 timeouts=0 ticks=2370
checksum=3628673546
```
A change that must not affect combat keeps this checksum.

### Run layer (logic only, milestone 2)

```bash
godot --headless -- --autotest --run-check                 # money rules: RUN CHECK OK
godot --headless -- --autotest --bot[=300] --seed=1 [--repeat=R]   # the bot plays one descent
```
The bot summary (`bot:` lines) gives the best wave, fights, Bone earned /
spent, the board's stars, the class levels, the wave it walled at, the best
wave every 50 fights and a checksum. Seed 1, 300 fights (Act I enemies
repeat past wave 30, prices x1.35 per act): best wave 75, wall at wave 69,
checksum=1140317397.

## Tree

- `scripts/combat/`: the simulation (BattleSim, BattleUnit, BattleShot, UnitAI,
  CombatResolver, Rites + `rites/`, SpatialHash).
- `scripts/enemies/formation_builder.gd`: enemy formations from templates.
- `scripts/run/`: the descent (RunState, Shop, Merge, Descent, Economy) and
  its bot / self-check (RunBot, RunCheck).
- `scripts/view/`: the battle view, unit sprites, the attack effects layer.
- `scripts/data/`: every tunable number.
- `scripts/core`, `fx`, `ui`, `audio`: shared infrastructure copied from
  Gravewatch (SpriteBank and the sharp-pixel shader, the UI kit and type
  tiers, a lean sampled-sound player).
- `assets/`: only the art and sounds in use (Act I units, Covenant enemies,
  their projectiles and effects, the Graveyard floor, the UI kit, fonts).

## Known limits

- The shop, bench, stars, levels and Bone exist as logic only (no screen yet);
  no bosses, kinships, Bonds, menus or saves yet (milestones 2-3).
- Balance numbers are first-pass TUNING values.
- No music yet; sound effects only.
- The Web export preset and shell are copied from Gravewatch but the Web build
  has not been exported or tested in this repo yet.

## Credits

Art, sound effects and fonts come from Necropathy and Gravewatch (see
`assets/audio/LICENSES.md` and the OFL texts in `assets/fonts/`).
