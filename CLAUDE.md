# CLAUDE.md: Necropathy: Ossuary Tactics

Guidance for Claude Code (and any agent) in this repo. Read this, then
`README.md` (what runs, the tree) and `docs/GDD.md` (the design).
`docs/DECISIONS.md` lists every decision the GDD does not cover: **append a
row when you make one.**

## What this is

An auto battler with incremental meta progression in Necropathy's universe:
you place Necropathy's undead on a 7 x 4 grid, they fight the 15 acts'
factions on their own, one fight a round; a lost fight costs a life and the
run moves on to the next wave anyway; at 0 lives the run ends and its depth
pays Soul Ash for the Ossuary (permanent upgrades), so the next run goes
further. Godot 4.3, statically typed GDScript, GL Compatibility, 1280 x 720
landscape and a 720 x 1280 portrait layout (DECISIONS P1-P8).

Sister repos, both **read only** (copy files out with `cp`; never edit them,
never run Godot or git in them):
- `/home/user/Vampire-Survivors-Clone-Lol`: Necropathy, the main game (art,
  audio, enemy data, the horde AI and combat resolver this sim is modelled on).
- `/home/user/Tower-Defence-Necropathy`: Gravewatch, the tower-defense spin-off
  (the model for this repo's structure; SpriteBank, the UI kit and the attack
  effects were copied from it).

## Owner decisions (override the GDD; DECISIONS D1-D6, B1, Z1-Z15)

- Grid 7 x 4; placement-only (continuous movement after the start).
- No link to the Necropathy save (own `user://`).
- The act-unlocked units have Bonds too (DECISIONS B1, superseding D5: the main
  game's "Synergies for the later classes": nine pairs, Winter's Edge, the
  Unhallowed Legion and the Rain of Ruin; 25 Bonds); the name stays
  "Necropathy: Ossuary Tactics".
- **A normal auto battler, incremental meta (Dec 2026; DECISIONS Z1-Z15).** A
  run is one succinct thing: a planning phase, then Fight, every round; a loss
  costs a life (two for a stage boss, an act's final boss gives one back) and
  the run moves on anyway; NO fight is ever replayed; at 0 lives the run ends
  and pays Soul Ash. Runs are endless (waves 1-450, then two-act waves past
  450). Removed for good: Farm mode, Push, offline Bone, Skip animations,
  automation, class levels bought with Bone, the Reckoning as a mid-run reset.
  Kept: Lichdom (rare, between runs, Phylacteries = a multiplier only), start
  acts with a kit, a standard economy (base income + win bonus + interest,
  flat prices). Do not reintroduce any idle system.

- **The auto battler overhaul (Dec 2026; DECISIONS K1-K11, plan and next phases in
  docs/ROADMAP.md).** Wind-ups, blow / body counters, role rules, back-line leaps,
  the Last Hour, boons, streaks, scouting and the Fight tab; phase 4, Cursed Ground (CG1-CG5); phase 6, placement (PM1-PM7); phase 7, top-tier vows and the Turncoats (KV1-KV7);
  phase 5, sigil forging (SF1-SF6; screen `act_forge()`, `equip_or_offer()`, demo `forge`, bot flag `--forge=off`).

## Non-negotiable conventions

1. Every script starts with a header comment; **every** member variable,
   constant, exported field and data row key is commented with what it is,
   its units and its range.
2. All tunable numbers in `scripts/data/*.gd` (no logic there), tagged
   `# GDD §N` or `# TUNING (not in GDD)`. Rite numbers live in their unit
   row's `rite_args`.
3. Static typing everywhere.
4. One path per concern: damage / healing / barriers / statuses / kills ->
   `CombatResolver`; the Rite meter -> `Rites`; targeting / movement / basic
   actions -> `UnitAI`; projectiles -> `BattleSim.fire()`; enemy growth ->
   `Economy.enemy_scale()`; formations -> `FormationBuilder`; kinships and
   Bonds -> `Synergies` (one hook per effect); wave -> stage -> `Campaign`.
5. Deterministic per seed: the battle's only randomness is `sim.rng` (seeded
   `run_seed ^ wave`), its only clock `sim.tick`; formations use their own
   RNG seeded from `(run_seed, wave)`. No wall clock, instance ids or unseeded
   RNG in gameplay. Loops walk units by id; area queries return units sorted
   by id. Units are created once per wave and never reused inside it, so a
   stored `BattleUnit` stays valid: check `alive`.
6. The sim never depends on rendering: no nodes in `scripts/combat/`. Visuals
   (`scripts/view/`) only read the sim and its `events`; they never write sim
   state or use `sim.rng`.
7. No physics engine for units (the spatial hash and the separation pass).
   Prefer textures over per-frame polygons / circles (`SpriteBank.draw_disc()`,
   the ring / streak / slash masks). No shader that reads the screen. Never
   call `AudioServer.add_bus()` (use `set_bus_count()`, as `Sfx` does).
8. Autotest friendly: new systems work headless, never touch `user://` under
   `--autotest`, and add a line to the summary for anything new.
9. Commits: no model names; end with the `Co-Authored-By:` and
   `Claude-Session:` lines you were given.

## Commands

```bash
G=/home/user/tools/godot/Godot_v4.3-stable_linux.x86_64   # download 4.3-stable Linux x86_64 if missing
$G --headless --import                                   # must print no errors
$G --headless -- --autotest --seed=1                     # 10 waves, default board (~0.5 s; checksum 3238666480)
$G --headless -- --autotest --seed=2 --board=weak --waves=20 --act=covenant
tools/determinism_check.sh                               # 100 identical runs (RUNS, PROCS, SEED, BOARD, WAVES env)
# Look at it: Godot renders under xvfb (llvmpipe) and Movie Maker writes PNG frames:
xvfb-run -a -s "-screen 0 1280x720x24" $G --rendering-driver opengl3 --fixed-fps 30 --write-movie /tmp/f.png --quit-after 300
```
Autotest flags: `--seed=N` (1), `--waves=N` (10), `--wave-from=N` (1; e.g.
`--wave-from=10 --waves=1` plays Sir Alaric, `--wave-from=150` Amaterasu, `--wave-from=180` Odin and Fenrir, `--wave-from=210` Osiris),
`--board=ID` (`BoardData.TEST_BOARDS`: default / weak / full / starter /
menagerie / bonds / unlocks / acts45 / acts67 / acts89 / act10 / acts1112 / acts1314 / act15 /
later_a / later_b / later_c), `--bonds-off=a,b|all` (Bonds switched off: the on / off measure), `--board-mult=X` (1; board HP / damage x
X, for late bosses), `--act=ID` (`CampaignData.ACTS` id: covenant / corsair /
court / city / shogunate / norse / dynasty / pantheon / inferno / host / eye / empire / concord / primeval / wild; "" = campaign order), `--repeat=R` (play the set R
times, exit 1 unless identical). The battle view takes `--view-board=ID
--view-wave=N --view-seed=N --view-speed=0..2 --view-act=ID --view-mult=X` and
the Part I previews `--view-evolve --view-commander=ID --view-ultimate=ID`.
Main screen: `--screen-check[=N]` (headless screen check, under --autotest),
`--screen-bot`, `--screen-speed=0..2`, `--screen-demo=ID --screen-shots=DIR`
(see "Main screen"). Run layer: `--bot[=N]` (a bot run to 0 lives, at most N
fights, with `--seed` / `--repeat` / `--start-act=N`, `--commander=ID
--ultimate=ID --relics=a,b`) and `--run-check` (round rules, money rules and the
Part I self-check). Meta layer: `--bot --runs=N [--lichdom]` (multi-run bot)
and `--meta-check --meta-save`. Run at most 4
Godot processes at once (4-core machine).

**Done means:** `--import` clean; the autotest on two seeds shows zero
`SCRIPT ERROR` / `ERROR:` / `WARNING:` lines; `tools/determinism_check.sh`
passes; a change meant not to touch combat keeps the seed-1 checksum (see
README "Baseline"); a visible change is checked by eye (xvfb frames above, or
a Web export in Playwright); everything committed and pushed.

## Tree

```
scripts/combat/   battle_sim.gd (BattleSim: one wave), battle_unit.gd (BattleUnit, both sides),
                  battle_shot.gd, unit_ai.gd, combat_resolver.gd, rites.gd + rite.gd + rites/<id>.gd,
                  spatial_hash.gd, auras.gd (Auras: Commander aura, Soul meter, ultimates)
scripts/enemies/  formation_builder.gd, campaign.gd (Campaign), enemy_trait.gd + traits/<id>.gd,
                  boss_kit.gd (BossKit) + bosses/<id>.gd, boss_strikes.gd (BossStrikes), kit_moves.gd (KitMoves),
                  act_rule.gd (ActRule) + rules/<rule_id>.gd (Boarding, Bloodfeast, escalation, The Draw, Wrath, Temptation)
scripts/combat/   synergies.gd (Synergies: kinships + Bonds)
scripts/run/      economy.gd (round pay, interest, prices, the enemy curve), run_state.gd, shop.gd, merge.gd, descent.gd,
                  run_bot.gd (--bot), run_check.gd (--run-check)
scripts/meta/     meta_state.gd, meta_modifiers.gd (the one path), ossuary.gd, prestige.gd (the end of a run),
                  unlocks.gd, meta_bot.gd (--bot --runs=N), meta_check.gd (--meta-check),
                  loadout.gd + loadout_modifiers.gd (Commander / ultimate / relic picks and their one path),
                  lichdom, masteries, last_claim, trials, achievements, endgame_check (Prestige II)
scripts/run/      policy.gd (the bot's sigil and unit-score helpers)
scripts/run/      placement.gd (marked cells, neighbours), evolutions.gd, sigils.gd, part1_check.gd (Part I checks, in --run-check / --meta-check)
scripts/save/     save_game.gd (SaveGame: JSON, version + migrate, backup slot)
scripts/screen/   main_screen.gd (MainScreen), top_bar, kin_rail, boss_rail, board_panel, shop_panel,
                  class_panel, unit_slot, offer_card, detail_card, icon_art, screen_demo (--screen-demo),
                  touch_rail, portrait_tabs, commander_panel, sigil_panel, sprite_portrait; shell.gd (Shell: save, menus),
                  title_menu, ossuary_screen, loadout_screen, codex_screen, trials_screen, settings_screen, run_over_card
scripts/view/     battle_view.gd (standalone M1 view / embedded in the board), unit_sprite.gd, battle_vfx.gd
scripts/data/     acts/<act>_act_data.gd (one per later act: ACT, STAGES, KINDS), campaign_data,
                  shop_data, unit_data, enemy_data, board_data, formation_data, economy_data, combat_data, meta_data, ossuary_data,
                  evolution_data, sigil_data, commander_data, ultimate_data, relic_data,
                  battle_vfx_data, sound_data, sprite_data, walk_data, idle_data, attack_data (generated), boss_pose_data, ui_art_data
scripts/core/     sprite_bank.gd   scripts/fx/ sharp_pixel.gdshader, unit_layer.gd
scripts/ui/       ui_theme.gd, kit_style_box.gd, input_hints.gd, num_fmt.gd (NumFmt), menu_screen.gd, confirm_dialog.gd,
                  ui_motion.gd, touch_support.gd, touch_button.gd, orientation.gd   scripts/audio/ sfx.gd (autoload: effects + stage songs,
                  `Sfx.play_music(stage_id)`, Music bus, `Settings.music`; data song_data.gd, DECISIONS N2;
                  Web: songs fetched from music/ beside the page, `Sfx._songs_fetched()`, DECISIONS Q1-Q2)
scripts/core/     settings.gd (autoload Settings), save_backup.gd   scripts/data/ menu_data, confirm_data, ui_motion_data,
                  touch_data, save_backup_data
scripts/autotest.gd, scripts/main.gd (scenes/main.tscn)   tools/determinism_check.sh
```

## Extension points (new content in NEW files; shared edits small and additive)

**Unit class** — a row in `UnitData.UNITS` (every key documented at the top of
that file: name, sprite, role, kinship, tier, hp, damage, interval, range,
speed, radius, mass, armour, attack "melee"|"shot"|"blast", shot, shot_speed,
splash, heal, ward, crit, prefers {role: bonus}, undead_mult, rite, rite_args,
sound). Copy its art from the sister repos (`assets/sprites/summons/<id>.png`
and `<id>_walk.png`) and add its height to `SpriteData.HEIGHTS`; a projectile
sprite goes in `SpriteData.FLAT_SIZES`; a sound id in `SoundData.SOUNDS` (with
its `.ogg` takes). Board entries are `{kind, cell: Vector2i(col, row), mult}`;
`mult` (HP and damage) is where stars x levels x Soul Ash go.

**Rite** — `scripts/combat/rites/<id>.gd`, `extends Rite`, one shared instance
(no per-unit state; keep that on the unit), overriding
`func cast(sim: BattleSim, u: BattleUnit, args: Dictionary) -> bool`
(false = nothing to do, the meter stays full). Name it in the row's `rite`,
its numbers in `rite_args`. Tools: `u.target`, `UnitAI.in_reach(a, b)`,
`UnitAI.score(sim, u, e)`, `sim.foes_near(side, pos, r)`,
`sim.allies_near(side, pos, r)` (both `-> Array[BattleUnit]`, sorted by id),
`sim.fire(src, dst, dmg, splash_px)`, `sim.rng`, and the resolver below. Emit
a view event with `if sim.record_events: sim.emit({...})`.

**CombatResolver** (static, the one path):
`damage(sim, src, dst, amount: float, area := false, dot := false) -> float`,
`bleed(sim, src, dst, dps, seconds)`, `extend_status(sim, dst, id, seconds)`,
`heal(sim, src, dst, amount) -> float`, `ward(sim, src, dst, amount) -> float`,
`apply_status(sim, src, dst, id: String, seconds: float, power := 1.0)`,
`status_mult(sim, u, key: String) -> float`, `stopped(sim, u) -> bool`,
`has_status(sim, u, id) -> bool`, `kill(sim, dst, src)`. A new damage rule
(kinship, Bond, act rule) is ONE factor in `damage()`, in the documented order.
Charge the Rite meter only with `Rites.charge(u, amount)`.

**Status** — a row in `CombatData.STATUSES` (keys stops / move / attack /
dmg_out / dmg_in / boss_half); apply it with `CombatResolver.apply_status()`.
Every read already goes through `status_mult()` / `stopped()`; a status with a
new kind of effect adds its key there. Give it a look in `BattleView._play_events()`
("status" event) / `BattleVfx`.

**Enemy kind** — a row in `EnemyData.KINDS` (UnitData's keys + `rank`
fodder|elite|miniboss|boss) and its art; list it in a stage's table in
`CampaignData.STAGES` (`role: [[kind, weight, first wave in the stage], ...]`).
A passive is a `trait` (+ `trait_args`): `scripts/enemies/traits/<id>.gd`
`extends EnemyTrait` (shared instance, state in `u.vars`), hooks
`setup(sim, u)`, `step(sim, u)` (every tick after the units act),
`incoming(sim, u, src, amount) -> float` (one damage factor),
`on_attack(sim, u, t)` (after each basic attack). Reuse `aura` (any buff
status around it), `shield_front`, `lash`. A row key `hit_status`
[status, s, power] makes every basic hit apply a status (units too).

**Boss / miniboss** — a row of rank "boss" / "miniboss" with `kit` +
`kit_args`, and `scripts/enemies/bosses/<id>.gd` `extends BossKit`,
overriding `start(sim, u, id: String) -> bool` (begin special `id`; false =
not now) and optionally `on_phase(sim, u, phase: int)`. kit_args: `phases`
(HP fractions, e.g. [0.66, 0.33]), `first_s`, `cooldown_s`, `phase_cooldown`
[per phase], `attacks` [[id, first phase], ...] (taken in turn), plus the
kit's own numbers. Helpers (static on BossKit): `windup(sim, u, s, pose)`,
`pose(sim, u, p, s)`, `circle(sim, u, pos, r, s, fn)`, `line(sim, u, a, b,
width, s, fn)`, `cone(sim, u, dir, r, half, s, fn)` (each emits the telegraph
and calls `fn` after `s` if the boss lives), `in_circle / in_line / in_cone`,
`densest(sim, u, r)`, `deepest(sim, u)`, `dash(sim, u, to, s, half_w, dmg,
stun_s)`, `charge(sim, u, t)` (charge_* kit_args), `ticks(s)`. Strike pose 3
on every basic blow is automatic; pose art in `BossPoseData` + `SpriteData.HEIGHTS`.
Put it in a stage row's `miniboss` / `boss`. Mid-fight units:
`sim.spawn(side, kind, pos, mult)`; delayed effects: `sim.later(s, fn)`.

**Act (campaign rows)** — ONE data file `scripts/data/acts/<act_id>_act_data.gd`
with `const ACT` (the ACTS row: id, name, numeral, its three stage ids, rule
text, `rule_kinds` weighted x RULE_WEIGHT_MULT in waves 6-9, `rule_id`,
`rule_args`), `const STAGES` (three rows: name, floor, miniboss, boss, table,
plus the act's own keys) and `const KINDS` (its enemy rows), and ONE line in
`CampaignData.ACT_FILES` (the list order is the campaign order: 30 waves per
act). `CampaignData.ACTS` / `STAGES` and `EnemyData.KINDS` are the merged
static lists every reader uses (Act I stays in `COVENANT_*`); Campaign
(`locate(wave, act)`, `stage()`, `act_row()`, `wave_kind()`, `label()`),
FormationBuilder, the economy's act number and the battle view's floor pick it
up by order; past the last act the campaign wraps to Act I. **Act rule** (GDD
§5.2; DECISIONS J1): `scripts/enemies/rules/<rule_id>.gd` `extends ActRule`, a
FRESH instance per fight (`sim.rule`, made by `ActRule.for_fight()` from
`sim.act`; null = no rule, as Act I), hooks `board(sim, enemy_board) -> Array`
(before the enemies are built: hold some back, count them in `sim.pending`,
bring them in with `sim.later()` / `spawn()`), `setup(sim)`, `step(sim)` (after
the kits), `hit(sim, src, dst, amount) -> float` (ONE resolver factor after the
crit), `on_dealt(sim, src, dst, amount, dot)` (after a hit lands), `on_kill(sim,
src, dst, area)` (after that hit killed; Rebirth),
`full_strength()` (waves 6-9), `count(key, n)` / `report()` (the autotest's
`act rules:` line). `BattleSim.new(..., wave, act := "")` ("" = the wave's act
in campaign order). Act traits in `scripts/enemies/traits/<act>/`, kits in
`scripts/enemies/bosses/<id>.gd`; shared kit helpers `BossStrikes` (picks,
telegraphed circles, squads, rally), `KitMoves` (`call_in`, `slam`,
`barrage`, `picks`), Boarding's static `land()` (a crew on the undead flank),
the Grappler's `pull()`, the werewolf's `transform()` (a unit changes row
mid-fight; the view follows its sprite). Enemy traits also have `on_death(sim,
u)`; generic traits `mark_strike` (a caster's telegraphed circle), `aura`,
`shield_front`, `lash`. A boss row may carry `"sigil": id` (its first-clear
drop; otherwise a seeded pick).

**Role rules / counters** — `RoleData` (scripts/data/role_data.gd): ROLES (guard, Rite
charge, aggro, lifesteal, focus) and COUNTERS; read by UnitAI, Rites and
`CombatResolver.blow(row)` / `guard(row)` / `counter(src, dst)`. A basic action goes
`UnitAI._wind_up()` -> `_land()`; break it only with `UnitAI.cancel_windup()`.

**Boon** — a row in `BoonData.BOONS` (keys documented there) with existing effect
keys; `Boons` (scripts/run/boons.gd) is the one reader: `apply_units()` on board
entries, `fight()` -> `sim.boon`, `run_value(s, key)` for the run layer,
`grant(s, n)` / `pick(s, id)`. A new "fight" key is read in ONE sim place. Checks:
`OverhaulCheck` (in `--run-check`); demo `--screen-demo=choices`.

**Cursed Ground** — `PathData` (wave, curse multipliers, REWARDS, PATHS cards) read by
`Paths` (scripts/run/paths.gd): `waiting(s)`, `offer(s) -> {curse, act, reward}` (pure per
seed and wave), `pick(s, "normal"|"cursed")` into `s.path`, `enemy_mult(s)` / `act_key(s)`
(Descent.enemy_board() / begin()), `settle(s, won)` (Descent.finish(), result key
`path_reward`). Screen: `act_path(id)`, `choice_waits()`, signal `choice_requested` ->
`Shell.open_choice()` -> BoonScreen or PathScreen. A new reward = a REWARDS row with an
existing key (boons / sigils / bone) or one more line in `settle()`. Bot flag
`--paths=never|always|careful`; demo `--screen-demo=paths`; checks in `OverhaulCheck._paths()`.

**Placement** — `PlacementData` (MARKS, NEIGHBOURS, FOE_MULT; keys documented there) read by
`Placement` (scripts/run/placement.gd): `marks(run_seed, wave) -> {cell: id}` (pure per stage),
`apply(marks, board)` (last step of `Descent.sim_board()`), `apply_foes(marks, board)`
(`Descent.enemy_board()`), `links(board)` / `links_at(s, uid, cell)` for the beads. A new mark = a MARKS
row (stat keys of `LoadoutModifiers.STAT_AURAS`, `reach`, `raise`) + art in `assets/sprites/marks/`; a new
neighbour rule = a NEIGHBOURS row. The bot's side is `Policy.settle()`. Bot flag
`--placement=on|blind|off`; demo `--screen-demo=placement`; checks in `OverhaulCheck._placement()`.

**Vow** — the top threshold of a kinship is a choice (`SynergyData.KINSHIPS[id]["vows"]`: name, icon, desc = gain
then cost, fx = effect keys that REPLACE the lower tier's; the first is the default without a choice). `Vows`
(scripts/run/vows.gd): `open(s)` (kinships at the top), `waiting(s)`, `pick(s, kid, id)` into `s.vows`, `kept(s, kid)`.
Read in the sim by `Synergies.effects(kid, tier, vows)` alone (`BattleSim.new(..., act, vows)`). Membership is the row's
`classes` (`Synergies.kinships_of(kind)`, may be two); an evolved unit (entry key `evo`) counts `EVOLVED_COUNT`. Screen:
`act_open_vow(kid)`, `act_vow(kid, id)`, signal `vow_requested` -> `Shell.open_vow()` -> VowScreen. Bot flag
`--vows=0|1`; test board and demo `vows`; checks in `OverhaulCheck._vows()`.

**Kinship / Bond** — a `SynergyData.KINSHIPS` row (classes, thresholds, one
effect Dictionary per tier below the top, two vows) or a `SynergyData.BONDS` row (rule "all" |
"distinct" | "any_of", classes, effect keys; ids in `KINSHIP_ORDER` /
`BOND_ORDER`). Every effect key is documented in synergy_data.gd and applied
by ONE Synergies hook (`setup`, `hit_mult`, `guard_mult`, `ward_mult`,
`aim_bonus`, `first_mult`, `on_hit`, `on_status`, `prevent_death`, `on_death`, `status_guard`, `step`);
a new kind of effect is a new key read in one of them. A Rite reads a Bond
flag with `Synergies.on(sim, id)`. `Synergies.evaluate(board) -> {classes,
kinships {id: {count, tier, next, thresholds}}, bonds}` is the UI tracker's
source. Board entries may carry `stars` (default 1; Bonds need 2). A setter
mark is either `mark` (the class's area hits apply it) or `status_mark` (a
status the class applies brings the mark: "held" after a stun, "bleeding"
after a Rogue's bleed); a mark is written only while its Bond is active. The
25 Bonds are asserted by `SynergyCheck` (in `--run-check`); measure a new
one with `--bonds-off=<id>` and the autotest's `mark bonus lift:` line
(docs/BALANCE.md "Later-class Bonds"); badges by `tools/ot_bond_badges.py`.

**Formation template** — a row in `FormationData.TEMPLATES`
(`[[col, row, role], ...]` in fill order, at least `COUNT_MAX` slots, no repeated
cell; role a GDD §3.2 role or "any") and its id in `FormationData.ORDER`.
`FormationBuilder.build(act: String, wave: int, run_seed: int, template := "") -> Array`.

**Board / sim** — `BattleSim.new(board: Array, enemy_board: Array, run_seed: int, wave: int, act := "")`,
then `run()` (headless) or `step()` per tick; read `done`, `winner`
(`BattleUnit.UNDEAD` / `ENEMY`), `timed_out`, `tick`, `units`, `shots`,
`events`, `survivors(side)`, `dealt_by(side)`, `checksum()`.
`BattleSim.cell_pos(side, cell) -> Vector2`.

**Attack animation of a class** (DECISIONS AA1-AA4) — write
`tools/attack_rigs/<sprite key>.json` (the sprite cut into parts, poses, the
`hit` frame, the slash trail; a second attack goes in `attack2`), then run
`python3 tools/attack_strips.py` (needs numpy, opencv-python-headless, pillow)
and `--import`. It writes `assets/sprites/summons/<key>_attack.png` and
regenerates `scripts/data/attack_data.gd` (never edit that by hand). A sprite
without a sheet leans, squashes and lunges instead, so nothing else is needed.
`UnitSprite` plays both: `swing()` on `windup`, `strike()` on `melee` / `shot`,
`cancel_swing()` on `windup_cancel`, `leap()` on `leap`; the contact frame is
always shown on the tick the sim deals the blow. Timings: `BattleVfxData`.

**Visual of a new event** — the sim emits a Dictionary event (see
`BattleSim.events`); `BattleView._play_events()` turns it into a `BattleVfx`
call (numbers in `BattleVfxData`). Nothing visual may change the sim's result:
the seed-1 checksum must not move.

## The campaign: Acts I-XV (waves 1-450, then two-act Last Claim waves; DECISIONS C1-C15, A2-A15, J1-J5, Z8)

| Act (waves) | Data / rule | Stages | Minibosses / bosses | Act-unlocked class |
|---|---|---|---|---|
| I the Crimson Covenant (`covenant`, 1-30) | `campaign_data.gd` / `enemy_data.gd` (`COVENANT_*`); no rule object (Chaplains heal, Purifiers hurt undead: kinds) | graveyard, crimson_march, sanctum | Inquisitor, Templar Commander, Cathedral Guardian / Sir Alaric, Marshal Vael, Seraphine | (Act I bosses open base classes; Seraphine: Fallen Seraph) |
| II the Black Tide (`corsair`, 31-60) | `acts/corsair_act_data.gd`; `rules/boarding.gd` **Boarding**: 25% of the wave (50% in waves 6-9, never the lead) lands on the undead flank after 5 s (marks 1.2 s ahead); boss crews through `land()` | cutter, galleon, maelstrom | Bosun Gorran, Old Hollow-Eye, the Ghost Bosun / Captain Crow, Admiral Marrec, Captain Vandermere | Powder Wraith (Vandermere; `keg_burst`) |
| III the Sanguine Court (`court`, 61-90) | `acts/court_act_data.gd`; `rules/bloodfeast.gd` **Bloodfeast**: an enemy's damaging blow heals it 15% of what landed (30% in waves 6-9) | ravensmoor, witchwood, castle_sanguis | Old Greymane, the Bog Mother, the Chiropteran King / Vargr, Isolde Vane, Queen Carmilla and the Elder | Blood Spawn (Carmilla; `bloodthirst`) |
| IV the Last Line (`city`, 91-120) | `acts/city_act_data.gd`; `rules/escalation.gd` **the escalation clock**: the stage's next tiers called as reinforcements (stage key `calls`; 1 call, 2 in waves 6-9) | skid_row, fort_kessler, liberty_heights | Big Sal, the Mammoth, Atlas / Don Marrow, General Harrow, Paragon | Fallen Hero (Paragon; `hero_slam`) |
| V the Shogunate (`shogunate`, 121-150) | `acts/shogunate_act_data.gd`; `rules/draw.gd` **The Draw**: the first enemy hit of a fight is an iai cut x3 (three in waves 6-9) | province, kurogane, sun_road | Shuten-doji, the General of the Left, the Kirin / Kage, Shogun Kurogane, Amaterasu | Bound Oni (Amaterasu; `kanabo`) |
| VI the Hall of the Slain (`norse`, 151-180) | `acts/norse_act_data.gd`; `rules/berserkergang.gd` **Berserkergang**: an enemy at or below 50% HP (75% in waves 6-9; rows `berserk_always` from the start) rages, status `berserk` | barrow_fields, valgard, vigrid | the Barrow-Wight, the Einherjar Champion, the Fire-Giant of the South / Hrimgar, Sigrun, Odin with Fenrir | Draugr Thane (Odin; `frost_cleave`) |
| VII the Necropolis Dynasty (`dynasty`, 181-210) | `acts/dynasty_act_data.gd`; `rules/rebirth.gd` **Rebirth**: a `rebirth` row (every fodder / elite in waves 6-9) killed by a non-area blow rises once at 50% after 2.5 s | necropolis, lioness_temple, two_truths | the Sand Colossus, the Lion Warden, the Devourer's Whelp / Anubis, Sekhmet, Osiris and Ammit | Ushabti Sentinel (Osiris; `stone_reform`) |
| VIII the Olympian Republic (`pantheon`, 211-240) | `acts/pantheon_act_data.gd`; `rules/wrath.gd` **Wrath of the Gods**: every 9 s (6 s in waves 6-9) two telegraphed circles (the densest knot of the field, the densest undead knot) deal 15% max HP to BOTH armies + the stage's status (stage key `wrath`) | ilion, olympus, underworld | Polyphemus (Shuten-doji's kit), Ares (the General's kit), Cerberus / Achilles (shield and heel, rage), Zeus (colossus), Hades (Reclaiming) | Myrmidon Shade (Hades; `phalanx_thrust`) |
| IX the Inferno (`inferno`, 241-270) | `acts/inferno_act_data.gd`; `rules/temptation.gd` **Temptation**: every 10 s the strongest undead (two in waves 6-9) are kissed and charmed 4 s through `CombatResolver.charm()` | burning_gate, silk_palace, pandemonium | the Gatekeeper, Naamah (and Agrat), the Fallen Seraph General / Moloch, Lilith (demon form), the Morning Star (the Beast) | Succubus (Lilith; `allure`), Archfiend (the Morning Star; `hellfire_cleave`) |
| X the Celestial Host (`host`, 271-300) | `acts/host_act_data.gd`; `rules/hallowed_light.gd` **Hallowed Light**: every 7 s (5 s in waves 6-9) a shaft 80 px wide warns 1.2 s, then sweeps the arena at 50 px/s; an undead inside deals x0.6; waves 6-9 add bands along the front (columns) to the bands across the depth (rows) | silver_stair, wheel_of_thrones, empyrean | the Cherub of the Gate, the Dominion of the Spheres, the Herald of the Seventh Trumpet / Seraiel, the Throne, the Voice | Bound Ophan (the Voice; `orbit_roll`) -> Throne of Bones (Turning Bones) |
| XI the Ancient Eye (`eye`, 301-330) | `acts/eye_act_data.gd` (row key `claimer`); `rules/claims.gd` **Claims**: an undead that falls within 3.5 tiles of a claimer (every enemy in waves 6-9) lies drowned 1 s, then rises as a hostile Drowned Thrall (`eye_thrall`, x0.6 growth, 15 s) wearing its sprite with a teal tint; a slain thrall gives +20 Soul meter; at most 4 (6) a fight | harbour, archive, spire | the Harbourmaster, the Librarian, the Grand Hierophant / Abbot Merrow (the Change), the Archivist (Footnotes), Vhal'Neth (arms; Dreaming x0.85 while one stands; Waking) | Spawn of the Deep (Vhal'Neth; `grasp`) -> Leviathan (Crushing Depths) |
| XII the Electronic Empire (`empire`, 331-360) | `acts/empire_act_data.gd`; `rules/line_of_fire.gd` **Line of Fire**: every enemy shot that is not a blast stops on the first undead body in its line (the front shields the back); enemy shooters' hits x1.15 (x1.35 in waves 6-9) | wastes, assembly, citadel | the Trojan Horse, the Beta Build, Valkyrie 2.0 / Kestrel (Lock-On, decoys, blades), the Motherboard, Deus Ex Machina (Siege Core drones, the Founder) | Grave Drone (the Motherboard; `volley`) -> Wraith Drone (Overclock); Iron Revenant (Deus Ex Machina; `missile_salvo`) -> Deus Revenant (Recoil Frame) |
| XIII the Concord of Stars (`concord`, 361-390) | `acts/concord_act_data.gd`; `rules/abduction.gd` **Abduction**: every 11 s a saucer hangs over the undead deepest in their lines (two in waves 6-9), its beam shows 1.5 s, then the unit is lifted out of the fight for 6 s and comes back where it stood (`CombatResolver.lift()`) | crash_site, proving_moon, ark | the Brood Matriarch, the Warbeast, the Luminous Archon / the Hive Mother (flight form), Vrask'Tal (cloak, skulls, the Last Trophy), the Harvester (Reaping emitters, true form) | Ghost Saucer (the Harvester; `saucer_lift`) -> Black Mothership (Crop Circles) |
| XIV the Age of Titans (`primeval`, 391-420) | `acts/primeval_act_data.gd`; `rules/stampedes.gd` **Stampedes**: every 12 s (9 s in waves 6-9, two herds) a lane along one grid column warns 1.6 s, then a herd runs in from the enemy edge trampling both armies (12% max HP, a stun); every undead it tramples hurts it and a hurt herd turns back over the enemy line (stage key `herd`) | fern_basin, great_plain, last_day | Ironjaw (and her nest), Mother Clubtail, Thunderwing / Scarmaw, Old Ironbrow (his herd, the Break), Old Gravejaw (the swallowing Bite) | Bonehorn (Old Gravejaw; `trample_charge`) -> Fossil Tyrant (Petrified Horns) |
| XV the Turning Year (`wild`, 421-450) | `acts/wild_act_data.gd`; `rules/turning_year.gd` **the Turning Year**: the season turns every 10 s (7 s in waves 6-9; stage key `season`: the Fae Court holds Summer, the World-Tree turns twice as fast): Spring thickets root an undead (`rooted`) until allies cut it free, Summer hastes the enemy (`rally`), Autumn raises every 3rd fallen foe as a Sprout, Winter chills the undead; `force_season()` / `claim()` for the kits | greenwood, fae_court, world_tree | the Huntsman, the Winter Prince, the Gardener of Roots / the Stag King, the Summer Queen, the Green Mother (the Turning, the Burial `buried`, the Last Claim: real act rules borrowed 7 s each) | Ossuary Oak (the Green Mother; `root_lash`) -> World-Root Warden (Heartwood) |

Also Bone Golem (t4 frontline, `bone_bulwark`; `"unlock": {"kills": {"class":
"warrior", "n": 10000}}`). Every unlock condition (wave / boss / kills / ash)
is read by `Unlocks.met()` (units through `Unlocks.open()`, Commanders and
ultimates through `Loadout`). Traits by act: `corsair/` (powder_keg, lunge,
hook), `court/` (ghoul, werewolf, drain, blood_pool), `city/` (vehicle, super),
`shogunate/` (ambush, grapple, smash, cavalry, kitsune, fox_fire), `norse/` (einherjar;
Act VII reuses shared traits), `pantheon/`
(glory), `inferno/` (burn, cultist, kiss: `kiss()` is shared with Naamah), `host/` (lunge, cherub, herald;
`HostMoves.lane()` / `band()`, a still shaft drawn through the `shaft` event), `eye/` (split),
`empire/` (lock_on: `paint()` is shared with Kestrel), `concord/` (cloak, emitter), `primeval/` (pack,
nest); Act XV reuses shared traits (statuses `rooted`, `buried`). Act XI-XII kit helpers:
`Harbourmaster.throw_line()`, `BetaBuild.burst()` (enemy shots through `sim.fire()`, so Line of Fire
applies) / `swing()` (a cone). `sim.spawn()` returns the id the unit will have (Claims dresses its
thrall by it). A kit reaches its own act's rule with `ActRule.find(sim, method)` (alone or inside a
Last Claim pair: the Turning Year's `force_season` / `claim`). **Lift** (Acts XIII-XIV, DECISIONS
A13-1): `CombatResolver.lift(sim, src, dst, seconds) -> bool` is the one path (the
unit leaves every loop with `alive = false` and no death, a lifted enemy counts in
`sim.pending`, it comes back where it stood; never a boss / miniboss, a charmed unit
or a side's last unit; `revive()` skips it; events `lift` / `drop`); Abduction's
`back_row()` / `beam()`, Stampedes' `herd()` (also Old Ironbrow's), Vrask'Tal's
static `leap()` (also Scarmaw's); view event `run` {from, to, ticks, sprite, one}.
**A side is never emptied by a unit that is only away** (DECISIONS L11): the fight's end test
(`BattleSim._check_end()`) counts a lifted unit and a charmed one for its home side.
**Charm** (Acts VIII-IX, DECISIONS A9-1): `CombatResolver.charm(sim, src, dst,
seconds) -> bool` is the one path (the unit's `side` flips and flips back via
`sim.later()`; never a boss / miniboss or a side's last unit; status
`charmed`). Kit helpers: Hades' static `row_of_circles()` (also Moloch's fire
waves). Evolutions Black Paragon / Oni Lord / Legion of Tartarus / Lilim
Matriarch / Prince of Hell / Throne of Bones (`hero_slam` `chain`, `kanabo` `quake_*`). Statuses
`cover`, `power_armour`, `berserk`, `holmgang`, `charmed`; view events `draw` {src, from, to}, `rule` {src,
text}, `shaft` {axis, from, to, w, warn, ticks} (Hallowed Light, Seraiel's Gate, the Throne's Gaze). Each stage has its own floor (`STAGES.floor`), drawn by the battle view
through its one `_set_floor(sim)` (the main screen's board too).

## Run layer API (logic only; DECISIONS Z1-Z6, R6-R7, R10, I1-I2)

One run is a `RunState` (plain data, no nodes); the modules are static
functions on it. All numbers in `ShopData` / `EconomyData`. Enemies come from `FormationBuilder.build("", wave, seed)` (Campaign
order; past the last built wave `LastClaim.enemy_board()`, two acts). Units are
Dictionaries `{uid, kind, stars, paid, cell: [col, row] | [], slot: bench 0..8 | -1, evo, sigils}`.

```
RunState.new_run(seed: int, mm := null, start_act := 1) -> RunState   # fresh run (kit past Act I), first free roll
s.to_dict() -> Dictionary / RunState.from_dict(d) -> RunState / s.checksum() -> int   # JSON-safe
s.bone, s.wave (next fight), s.best_wave, s.start_wave, s.lives, s.max_lives(), s.over, s.result (the results card),
s.necro_level, s.army_cap(), s.act(), s.march_on (off by default), s.offers, s.locked, s.free_rolls, s.units, s.fights
s.board_units() / s.bench_units() -> Array; s.unit(uid) / s.unit_at(cell) / s.unit_in_slot(slot) -> Dictionary
s.place(uid, cell: Vector2i) -> bool             # to the board; swaps; refused past Army Cap
s.to_bench(uid, slot := -1) -> bool              # to the bench; swaps; -1 = first free slot
s.necro_level_cost() -> float (-1.0 at the top); s.level_necro() -> bool
s.spend(amount: float) -> bool; s.gain(amount: float, earned := true)   # the one way Bone comes in (capped)
s.income_preview(won: bool) -> {base, win, interest, bonus, total}       # what the next fight pays (Economy.round_pay())
s.class_preview(kind, stars := 1) -> {hp, damage, heal, ward}           # row x star multiplier (the Army tab)
Shop.buy(s, offer_index) -> bool                 # to the bench, then merges; full bench / no Bone = false
Shop.sell(s, uid) -> float (Bone refunded, all it cost); Shop.sell_value(s, uid) -> float
Shop.reroll(s) -> bool; Shop.reroll_cost(s) -> float; Shop.toggle_lock(s)
Shop.price(s, kind) -> float (flat by tier); Shop.odds(s) -> [t1..t5 %]; Shop.pool_left(s, kind) -> int; Shop.unlocked(s, kind) -> bool
Merge.resolve(s) -> Array (uids that gained a star; Shop.buy calls it)
Descent.begin(s) -> BattleSim                    # stepped: the view sets record_events and steps it
Descent.finish(s, sim) -> {wave, won, bone, pay, first_boss, lives_lost, lives, over, sigils, ults, soul_fills[, result]}
                                                 # pays the round, costs lives, moves on to the next wave; at 0 lives Prestige.end_run()
Descent.play(s) -> Dictionary                    # headless: begin + run + finish
Descent.unit_mult(s, u) -> float                 # THE one composition of a unit's mult (its stars)
Descent.sim_board(s) -> Array                    # {kind, cell, mult, stars} board entries for BattleSim
Economy.round_pay(rounds, won, wave, held, flat := 0, mult := 1.0, streak := 0, more_interest := 0) -> {base, win, interest, bonus, streak, total}
Economy.base_income(rounds), interest(held), necro_level_cost(level), enemy_scale(w), act_of_wave(w), is_boss_wave(w), is_act_end(w)
Economy.cap(x) -> float (THE clamp, EconomyData.NUM_CAP = 1e300); Economy.to_save(x) -> Variant / from_save(v) -> float
```
**Bone is a float holding a whole number** (DECISIONS O1-O3, kept by Z3: amounts are
small now): every Bone amount, cost, price, refund and pay is `float`, rounded with
`roundf` / `ceilf` / `floorf`; affordability is `bone >= cost`;
Bone comes in only through `RunState.gain()` and every curve and sum passes through
`Economy.cap()`. Saves write Bone with `Economy.to_save()` (a number below 2^53, else
exact `[m, e]` bits) and read it with `from_save()`; print it with `NumFmt.short()`
on screen and `%.0f` in logs (never `%d` / `int()`). Soul Ash, Phylacteries and counts stay ints.
Evolution hooks into `Merge._on_star_up()` (see "Part I systems API"). Autotest: `--bot[=fights]` (RunBot),
`--run-check` (RunCheck, the round and money rules and the campaign seams; in CI).

## Meta layer API (logic only; DECISIONS M1-M2, M4, Z7-Z11)

Everything that survives a run is a `MetaState` (plain JSON-safe data); its
effects reach a run ONLY through `MetaModifiers` (`s.meta`), which the run
layer asks (`Descent.sim_board / enemy_board / begin / finish`,
`RunState.army_cap / max_lives / new_run`, `Unlocks`). A RunState without a
MetaState is neutral. Numbers in `MetaData` / `OssuaryData`; wall clock only
in `SaveGame` (the save stamp).

```
# Start of the app
var d := SaveGame.load_save()          # {} = no save (or --autotest): meta = MetaState.new(), run = null
meta = d["meta"]; run = d["run"]       # run.meta is already MetaModifiers.of(meta); null = no run yet
if run == null: run = Prestige.next_run(meta, null, meta.start_act, seed)
if run.over: show its results card (run.result)
# Saving: after each Descent.finish(), after an Ossuary / picker change, on quit / minimise
SaveGame.save(meta, run) -> Error      # no-op (ERR_UNAVAILABLE) under --autotest without --meta-save
# The end of a run (lives out: Descent.finish() calls it; Abandon: the Shell, confirmed)
Prestige.ash_for(w, mm) -> int         # SA = floor(2 x (w / 10)^2.2 x M)
Prestige.end_run(s, abandoned := false) -> {wave, start, rounds, bosses, ash, best_before, abandoned}   # pays once
Prestige.start_acts(meta) -> Array[int]                # Act I + every act whose previous act's final boss fell
Prestige.next_run(meta, old, start_act, seed := 0) -> RunState   # the next run (kit past Act I; the pinned sigil carried)
# Ossuary screen
OssuaryData.TREES / TREE_NAMES; Ossuary.rows(tree) -> Array[String] (built rows only)
OssuaryData.ROWS[id] -> {name, desc, stat, per_level, max_level, cost, cost_growth, built[, compound]}; meta.level(id); Ossuary.cost(meta, id) (-1 = maxed)
Ossuary.buy(meta, id) -> bool; Ossuary.refund_all(meta) -> int; Ossuary.spent(meta) -> int; meta.soul_ash
# Pickers (between runs only: a new run before its first fight)
meta.start_act (Prestige.start_acts()), MetaData.DIFFICULTY_ORDER / DIFFICULTIES[id]; Ossuary.set_difficulty(meta, id); Ossuary.set_oath(meta, tier)
# Flags the view reads
run.meta.watch_8x(), run.meta.oath_tier(), run.meta.enemy_mult(), run.meta.ash_mult(), run.meta.round_bonus(), run.meta.extra_lives()
# Lifetime (Codex / stats screens)
meta.best_wave_ever, meta.runs, meta.soul_ash_total, meta.bosses_cleared, meta.kills {class: n}
```
Autotest: `--bot --runs=N [--lichdom]` (MetaBot: plays runs to their end, buys
Ossuary rows, picks start acts, takes Lichdoms; prints per run the start wave,
wave reached, rounds, minutes at 1x, Soul Ash, purchases, and the progression
curve; see docs/BALANCE.md) and `--meta-check --meta-save` (MetaCheck, with the
real version-4 save in `tools/fixtures/`; in CI). An Ossuary row needing an
unbuilt system is `"built": false`; a new effect is a row + one MetaModifiers
reader called from the one place it applies.

## Main screen (milestone 2; DECISIONS U1-U12)

`scripts/main.gd` opens the `Shell`, which loads the save and calls
`screen.start(state)` on `MainScreen` (a Control); `screen.fight_applied(state)`
is emitted after every `Descent.finish()` (the Shell saves there). The screen owns the RunState and changes it ONLY through the run layer
API, from its `act_*()` methods (`act_buy(i)`, `act_move(uid, {"cell": Vector2i}
| {"slot": int})`, `act_sell(uid)`, `act_reroll`, `act_lock`, `act_level_necro`,
`act_fight`, `act_speed`, `act_march`, `act_pause`, `act_menu`, `act_ossuary`): each returns "" or the short refusal reason (shown in the top bar
with the "denied" sound). Mouse, touch, keys, pad, the bot and the checks all
call them. `move_reason(uid, target)` says in advance whether a move is legal.

Structure: layout rects, sizes, colours, words, timings and key bindings in
`ScreenData` (areas TOP / LEFT / CENTRE / RIGHT / BENCH / SHOP / CLASSES: a
portrait layout is a second set of rects). Panels: `TopBar` (wave label,
banner queue `top.banner(text, colour)` / `top.refuse()`, Bone count-up, Fight
/ speed / March / Pause, lives, the next round's income), `KinRail` (Synergies.evaluate() on
Descent.sim_board()), `BossRail` (next boss, the Soul Ash ending now would pay, the record, Ossuary, the Commander box),
`BoardPanel` (BattleView with `embedded = true`, `zoom` / `screen_centre`, and
a `UnitSlot` over each undead cell), `ShopPanel` (bench UnitSlots, OfferCards,
Reroll / Lock / Level), `ClassPanel` (the Army tab: RunState.class_preview(), copies toward the next star; the Sigils tab), `DetailCard`
(`show_unit_detail` / `show_offer_detail` / `show_text_detail`). Between fights
the board shows `Descent.begin(s)` UNSTEPPED (the next formation; released when
replaced); `act_fight()` (the round's commit; refused once `s.over`) begins the
real sim with `record_events` and the view steps it, emitting `fight_done`; the
screen applies it (`Descent.finish()`), banners the result, the Bone and lives
lost, and when the run ended emits `run_over` (the Shell's results card). Numbers on screen go through `NumFmt.short()`.
Hotkeys are `ScreenData.ACTIONS` (added to the InputMap at startup, handled in
`MainScreen._input`); chips via `InputHints.attach(button, action)`.
Part I panels (DECISIONS W1-W8): `CommanderPanel` in `BossRail.commander_box`
(Soul meter from `current_sim()`, `act_ult()` -> `sim.cast_ultimate()`,
`act_auto_ult()`; `auto_ult()` / `forced_auto()`), `SigilPanel` as the
`ClassPanel`'s "sigils" tab (`act_equip / act_unequip / drop_sigil /
act_buy_sigil / act_pin / pick_sigil`, all through `Sigils`; `_announce_evos()`
plays the evolution moment), act-rule banners from `BattleView.announce`,
`save_requested` (the Shell saves after sigil changes), `SpritePortrait` (a
still or a silhouette). Layout numbers / words in `ScreenData` ("Part I
panels", `PART1_WORDS`) and `MenuData` (Loadout, Codex).

**Portrait** (GDD §10.1; DECISIONS P1-P8): `Orientation` (scripts/ui/orientation.gd) picks the
layout (window taller than wide, or `--layout=`) and swaps the stretch design size to
`ScreenData.P_LAYOUT`; `MainScreen._fit_portrait()` lays the SAME panels out from the `P_*` set
(top bar `set_portrait()`, the turned board `BoardPanel.layout()` / `BattleView.place()`, the bench,
`PortraitTabs` and the drawers via `act_tab(id)`); `_fit_layout()` restores the landscape rects.
A new panel needs a place in both sets (a drawer = a `P_TABS` id + a `P_DRAWER_H` row + an entry in
`_fit_portrait()`'s drawer map). Menus reflow through `MenuScreen.lay(key)` (`MenuData.PORTRAIT`) and
recompose on a rotation. Checks: `_check_layouts()`; demos `portrait`, `rotate`, `rects`.

**Add a panel:** a new script in `scripts/screen/` with `build(screen)` and
`refresh()` (read `screen.s`, call `screen.act_*()`), its rect in `ScreenData`,
then in `MainScreen._ready()` `_place(Panel.new(), ScreenData.RECT)`, `build(self)`
and append it to `panels`. A new action is an `act_*()` method returning a
reason; give it a WORDS entry, an ACTIONS binding if it has a key, and a
`target_rect()` name so demos can click it.

**Test it:** `--autotest --screen-check[=N]` (headless: scripted actions with
`_expect()` checks, then N RunBot fights through the screen; must print
`matches_bot=yes`, i.e. the same checksum as `--bot`; the whole run to 0 lives at the default N). Look at it: `xvfb-run
... --rendering-driver opengl3 -- --seed=3 --screen-demo=tour --screen-shots=DIR`
plays a `ScreenDemoData` script with real mouse / key events (click, drag,
hover, key, idle, fighting, until_wave, bot, fast, march, shot, quit).
`--screen-bot` lets RunBot play the visible screen.

## Menus (DECISIONS V1-V11, Z7, Z13)

The `Shell` (scripts/screen/shell.gd) owns `meta` and the save: load at start
(a saved run that had ended reopens its results card), save after every fight /
Ossuary change / quit / focus loss / Web page hide. It answers MainScreen's
`menu_requested`, `ossuary_requested` and `run_over` (from `act_menu()`,
`act_ossuary()`, the run's last life) and opens at most one menu (`_open()`;
the screen pauses via `set_menu_open()`). Menus extend `MenuScreen` (header
with Back + chip, ornate panel that shrinks to fit, hint strip, `tab_row()`,
`button()`); destructive actions go through `ConfirmDialog.ask()` (Cancel
focused; Abandon, Lichdom, Refund, Quit, New game); motion through `UiMotion`
(instant under --autotest / Reduce motion). `shell.between` = between runs (a new
run before its first fight: the start act, difficulty, Oath and Loadout pickers
are live; `pick_start_act()` / `rebuild()` remake the untouched run; Descend or
the first applied fight end it). The run's end: `abandon()` (pause menu,
confirmed: `Prestige.end_run(s, true)`), `open_results()` (`RunOverCard`: wave,
start act, rounds, bosses, Soul Ash, record, Lichdom line; Ossuary / Descend),
`new_run()` (`Prestige.next_run()` from `meta.start_act`). Lichdom:
`ask_lichdom()` / `lichdom()` between runs, from the Ossuary's Lichdom button.
Words and sizes in `MenuData`. Device options: the `Settings` autoload
(`set_option(key, value)`; `auto_ult`). Screens: TitleMenu (Continue, Ossuary,
Trials, Codex, Settings, Abandon, Quit), OssuaryScreen (start act / difficulty /
Oath pickers, Loadout, Descend, Lichdom; `before_descent_box` shows the picks),
RunOverCard, LoadoutScreen (Commander / ultimate / relics through `Loadout`),
CodexScreen (read from the data tables), TrialsScreen (play / claim Oath
trials), SettingsScreen. Hook still free: `MainScreen.unit_card_hooks`. Web build:
README "Web build" (export, `tools/patch_web_audio.py`, then `sh tools/web_music.sh build/web`; publish
all of `build/web/` including `music/`); Playwright drives it (taps map layout px through the
centred layout; the phone TouchRail adds 140 px).
Trials on the board: `act_trial(id)` plays `Trials.sim()` waves, `trial_done(id,
result)` -> Shell (Claim / Later, `trial_pending`, `claim_trial()`). Feats:
`_toast_feats()` in `_changed()` (Achievements.newly()). Checks: the Shell's
`check_meta()` and `_check_endgame()`, `MainScreen.check_endgame(m)`; demos
`--screen-demo=run`, `abandon`, `endgame`. Boot splash: `tools/ot_splash.py` ->
`assets/ui/splash.png`.

## Part I systems API (milestone 4, logic only; DECISIONS S1-S14)

Evolutions, sigils, Commanders, the Soul meter and ultimates, relics (GDD §3.3,
§8). Numbers in `EvolutionData`, `SigilData`, `CommanderData`, `UltimateData`,
`RelicData` (+ statuses `dread_rally` / `decree` / `exposed` / `eclipse_slow`
in `CombatData`). One path each: unit stats -> `Descent.sim_board()` entry keys;
Commander aura / relics / ultimate pick -> `LoadoutModifiers` (`s.meta.loadout`);
inside a fight -> `Auras` (scripts/combat/auras.gd). With no Commander, relic,
ultimate or sigil everything is neutral (the seed-1 checksum is unchanged).

```
# A unit Dictionary also has "evo" ("" or an EvolutionData id) and "sigils" (held SigilData ids).
# Sigils (RunState: s.sigils inventory, s.sigil_offer, s.sigils_found)
SigilData.ORDER / SIGILS[id] {name, icon, desc, global, stats}; Sigils.slots(u) -> int (1; 3-star 2)
Sigils.equip(s, uid, id) -> String       # "" or the reason; evolves on the spot when 3-star + its sigil
Sigils.unequip(s, uid, id) -> String     # back to the inventory (an evolution is permanent)
# Forged sigils (DECISIONS SF1-SF6): id "a+b"; read any id with row() / parts(), never SigilData.SIGILS[id] unless it is basic
Sigils.row(id) -> {name, icon, desc, ...} ({} = unknown); Sigils.parts(id) -> ids; Sigils.forged_id(a, b) -> String ("" = not both basic)
Sigils.forge_with(u, id) -> held basic sigil or ""; Sigils.forge(s, uid, id, with) -> String   # permanent; evolves like equip()
Sigils.keywords(ids) -> {SigilData.KEYWORDS id: level} -> entry key "keywords" -> BattleUnit.keywords (CombatResolver.keyword*())
Sigils.offer_price(s) -> float; Sigils.buy_offer(s) -> String     # the shop's sigil ("" = none offered)
Sigils.all_held(s) -> Array; Sigils.pin(s, id) -> String (needs the Reliquary; "" unpins); s.meta.state.pinned_sigil
Descent.finish(s, sim)["sigils"]          # ids dropped by that fight (boss and miniboss first clears)
# Evolutions (never hint a recipe before it is known)
Evolutions.known(meta, evo_id) -> bool; meta.evolutions (ids made at least once)
Evolutions.recipe(evo_id) -> {from, partner, sigil, name}   # show only when known()
Evolutions.of_class(kind) -> Array; EvolutionData.EVOLUTIONS[id] {name, sprite, ...}
Evolutions.cap_cost(u) -> int (2 evolved); s.board_cost(); s.fielded_units(); s.sitting_out() -> Array (uids over the cap)
s.evolved -> Array ("evo@fight" this run)
# Commanders / ultimates / relics (between runs, like difficulty; all on the MetaState)
CommanderData.ORDER / COMMANDERS[id] {name, sprite, perk, desc, aura, unlock}
Loadout.commander_locked(meta, id) -> String ("" = open, else "Reach wave 30" / "Beat ..." / "60 Soul Ash")
Loadout.pick_commander(meta, id) -> String ("" = picked; id "" = none); meta.commander
UltimateData.ORDER / ULTIMATES[id] {name, icon, desc, unlock, args}
Loadout.ultimate_locked(meta, id) -> String; Loadout.pick_ultimate(meta, id) -> String; meta.ultimate
RelicData.ORDER / RELICS[id] {name, icon, desc, cost, effects}; Loadout.price(id) -> int
Loadout.buy(meta, id) -> String           # relics and {"ash": N} Commanders, kept forever (meta.owned)
Loadout.equip_relic(meta, id) -> String; Loadout.unequip_relic(meta, id); meta.relics; run.meta.relic_slots() -> int
# Soul meter and the cast (in a fight; the view reads, the player casts)
sim.soul / UltimateData.SOUL_MAX; sim.ultimate; sim.ult_queued; sim.ults_cast
sim.cast_ultimate() -> bool               # queues the cast for the next tick (false: no ultimate / not full / queued)
sim.auto_ult = 0                          # manual casting (Descent.begin() sets UltimateData.AUTO_FOES: auto)
sim.commander                             # the Commander id the view draws behind the back row (never a unit)
BattleUnit.evo                            # evolved: the view draws the gold rim; event {"type": "ultimate", "id"}
```
Autotest: `--bot [--commander=ID] [--ultimate=ID] [--relics=a,b]` (locks
bypassed) prints `bot: evolutions=... sigils_found=... held=... ults=...
soul_fills=...`; the multi-run bot prints it per run. `--run-check`
and `--meta-check` include `Part1Check`. View preview: `--view-evolve
--view-commander=ID --view-ultimate=ID`.

**Add an evolution:** a row in `EvolutionData.EVOLUTIONS` (from, name, sprite,
sigil, optional partner, mult, set, rite_args), its sigil row in `SigilData`
(+ `ORDER`), the art (`summons/<id>.png` + `_walk`) and its `SpriteData.HEIGHTS`.
**Add a sigil:** a `SigilData.SIGILS` row with a `keyword` and existing stat keys (a new key:
one more line in `Sigils.entry_mods()` and a board-entry key read in
`BattleSim._add_unit()`). A boss row may carry `"sigil": id` (its first-clear drop).
**Add a Commander:** a `CommanderData.COMMANDERS` row (+ `ORDER`, art) with an
existing aura key; a new key is read in ONE place (`LoadoutModifiers` for the
run layer, an `Auras` hook for the sim). All 54 exist (DECISIONS N1); unit-stat auras
(`hp` / `damage` / `haste` / `crit` / `armour` / `rite`, scoped by the row's `for`)
go through `LoadoutModifiers.apply_aura()`, fight auras `status_time` / `boss_dmg` through `Auras`. **Add an ultimate:** an
`UltimateData.ULTIMATES` row (+ `ORDER`), a `match` branch in `Auras.cast()`,
an effect strip `effects/<id>.png`. **Add a relic:** a `RelicData.RELICS` row
with existing effect keys (a new key: one reader, listed in relic_data.gd).

## Prestige II and endgame API (logic only; DECISIONS L1, L6-L9, Z8, Z10)

Lichdom and Phylacteries, masteries, the Last Claim, Oath trials, achievements
(GDD §7.4, §9.1, §9.3-§9.5). Numbers in `LichdomData`, `TrialData`,
`AchievementData`. State in MetaState's "p2" block; effects through
`MetaModifiers` (`phylactery_mult()` in unit HP / damage, `mastery_mult(kind)` in
`Descent.sim_board()`, the Last Claim record in `ash_mult()`). No automation.

```
# Lichdom (between runs only; the Ossuary's button; then rebuild the untouched run and save)
Lichdom.preview(meta) -> {open, phylacteries, best, open_at, total, mult_now, mult_after, resets, keeps}
Lichdom.can(meta) -> bool; Lichdom.lichdom(meta) -> bool; Lichdom.phylacteries_for(w) -> int
meta.phylacteries_total (power), meta.lichdoms, meta.cycle_best()
# Masteries (a class's lifetime kills 250 / 1500 / 6000; kept through Lichdom)
Masteries.row(meta, kind) -> {level 0..3, kills, next (kills, -1 at 3), bonus}; Masteries.of(meta, kind); Masteries.record(meta)
# The Last Claim (every wave past LastClaim.last_wave() = built stages x 10: 450 with all 15 acts)
LastClaim.is_claim_wave(w), active(run), acts(seed, wave) -> [a, b], act_key(run), enemy_board(run); meta.last_claim_best
# Oath trials (fixed seed and board; never read the meta)
Trials.rows(meta) -> [{id, name, desc, waves, reward, won}]; Trials.sim(id, i) -> BattleSim (wave i, to step / view)
Trials.play(id) -> {id, won, waves_won, waves, checksum}; Trials.claim(meta, id, result) -> String (reward text, "" = none new)
# Achievements (derived from lifetime counters, never stored)
Achievements.rows(meta) -> [{id, name, desc, value, n, earned}]; Achievements.earned(meta) -> Array
Achievements.newly(meta, before: Array) -> Array   # earned() diffed around a fight: the banners
```
Act rules for two acts: `BattleSim.new(..., act = "a+b")` -> `rules/claim_pair.gd`
(each act's own rule; every ActRule hook chained, `on_kill` included: a new hook must be forwarded there too; a kit finds its own act's rule inside a pair with `ActRule.find(sim, method)`). Autotest: `--bot --runs=N --lichdom`
(MetaBot takes a Lichdom after `LichdomData.BOT_LICH_STALL` runs without a new
cycle best; prints a `lichdom N:` line per cycle: runs, hours, best wave,
Phylacteries); `--meta-check` runs `EndgameCheck`
(scripts/meta/endgame_check.gd). A never-stepped or half-run BattleSim must be
`release()`d (or run out) or it leaks.

## Status (Acts I-XV, waves 1-450 then on; the core loop reworked into a normal auto battler, Dec 2026)

Built:
- The battle sim (20 ticks/s, 45 s Dawn, targeting, body-blocking, enemies
  always advance, one resolver, statuses as data, Rites by name), formation
  templates, the rendered battle view, autotest, determinism check, CI.
- The campaign: Acts I-XV (waves 1-450; past 450 two-act Last Claim waves),
  45 stages with their floors, tables, minibosses and bosses, 14 act rules,
  30 classes with their Rites and evolutions, 8 kinships and 25 Bonds.
- The run (DECISIONS Z1-Z6): lives, one fight a round, no replays, base
  income + win bonus + interest, flat prices, the Necromancer Level, the
  shop, merges, sigils, start acts with a kit, the results card.
- The meta (Z7-Z11): Soul Ash at the end of every run, the Ossuary (compounding
  Marrow / Bones, Grave Wards, Grave Tithe...), difficulty, the Profane Oath,
  unlocks, Commanders, ultimates, relics, masteries by lifetime kills, Lichdom
  between runs, the Last Claim record, Oath trials, achievements, saves
  (version 5, migration from the idle loop's version 4).
- Screens in both layouts: the main screen (lives and income in the top bar,
  the run's Soul Ash on the rail, the Army / Sigils panel), the title / pause
  menu (Abandon), the Ossuary (start act picker, Lichdom), the results card,
  Loadout, Codex, Trials, Settings. Web build (CI artifact `OssuaryTactics-web`).
- Bots and checks: RunBot (one run), MetaBot (runs back to back), `--run-check`,
  `--meta-check`, `--screen-check` (a whole run through the screen).

Next: owner playtests (the Z15 numbers to confirm); a polish pass on the new
screens; the MetaBot buys no relics or Commanders yet; wave 450 has not been
shown by the bot (80 runs: best 254; docs/BALANCE.md projects 7-9 Lichdom
cycles).
