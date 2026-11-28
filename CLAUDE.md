# CLAUDE.md: Necropathy: Ossuary Tactics

Guidance for Claude Code (and any agent) in this repo. Read this, then
`README.md` (what runs, the tree) and `docs/GDD.md` (the design).
`docs/DECISIONS.md` lists every decision the GDD does not cover: **append a
row when you make one.**

## What this is

An incremental auto battler in Necropathy's universe: you place Necropathy's
undead on a 7 x 4 grid, they fight the 15 acts' factions on their own, the
wave counter climbs, and Reckoning (prestige) resets it for Soul Ash. Godot
4.3, statically typed GDScript, GL Compatibility, 1280 x 720 landscape and a
720 x 1280 portrait layout (DECISIONS P1-P8).

Sister repos, both **read only** (copy files out with `cp`; never edit them,
never run Godot or git in them):
- `/home/user/Vampire-Survivors-Clone-Lol`: Necropathy, the main game (art,
  audio, enemy data, the horde AI and combat resolver this sim is modelled on).
- `/home/user/Tower-Defence-Necropathy`: Gravewatch, the tower-defense spin-off
  (the model for this repo's structure; SpriteBank, the UI kit and the attack
  effects were copied from it).

## Owner decisions (override the GDD; DECISIONS D1-D6, B1)

- Grid 7 x 4; placement-only (continuous movement after the start).
- Offline cap 12 h; no link to the Necropathy save (own `user://`).
- The act-unlocked units have Bonds too (DECISIONS B1, superseding D5: the main
  game's "Synergies for the later classes": nine pairs, Winter's Edge, the
  Unhallowed Legion and the Rain of Ruin; 25 Bonds); the name stays
  "Necropathy: Ossuary Tactics".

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
$G --headless -- --autotest --seed=1                     # 10 waves, default board (~0.5 s)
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
(see "Main screen"). Run layer: `--bot[=N]` (a bot descent of N fights, with
`--seed` / `--repeat`, `--commander=ID --ultimate=ID --relics=a,b`) and
`--run-check` (money-rule and Part I self-check). Meta layer: `--bot
--descents=N` (multi-descent bot) and `--meta-check --meta-save`. Run at most 4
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
scripts/run/      economy.gd (curves, prices), run_state.gd, shop.gd, merge.gd, descent.gd,
                  run_bot.gd (--bot), run_check.gd (--run-check)
scripts/meta/     meta_state.gd, meta_modifiers.gd (the one path), ossuary.gd, prestige.gd, offline.gd,
                  unlocks.gd, meta_bot.gd (--bot --descents=N), meta_check.gd (--meta-check),
                  loadout.gd + loadout_modifiers.gd (Commander / ultimate / relic picks and their one path),
                  lichdom, automation, masteries, last_claim, trials, achievements, endgame_check (Prestige II)
scripts/run/      policy.gd (between-fight policies shared by RunBot and Automation), farm_skip.gd (skip animations)
scripts/run/      evolutions.gd, sigils.gd, part1_check.gd (Part I checks, in --run-check / --meta-check)
scripts/save/     save_game.gd (SaveGame: JSON, version + migrate, backup slot)
scripts/screen/   main_screen.gd (MainScreen), top_bar, kin_rail, boss_rail, board_panel, shop_panel,
                  class_panel, unit_slot, offer_card, detail_card, icon_art, screen_demo (--screen-demo),
                  touch_rail, portrait_tabs, commander_panel, sigil_panel, sprite_portrait; shell.gd (Shell: save, menus),
                  title_menu, ossuary_screen, loadout_screen, codex_screen, vault_screen, settings_screen, offline_card
scripts/view/     battle_view.gd (standalone M1 view / embedded in the board), unit_sprite.gd, battle_vfx.gd
scripts/data/     acts/<act>_act_data.gd (one per later act: ACT, STAGES, KINDS), campaign_data,
                  shop_data, unit_data, enemy_data, board_data, formation_data, economy_data, combat_data, meta_data, ossuary_data,
                  evolution_data, sigil_data, commander_data, ultimate_data, relic_data,
                  battle_vfx_data, sound_data, sprite_data, walk_data, idle_data, boss_pose_data, ui_art_data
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

**Kinship / Bond** — a `SynergyData.KINSHIPS` row (classes, thresholds, one
effect Dictionary per tier) or a `SynergyData.BONDS` row (rule "all" |
"distinct" | "any_of", classes, effect keys; ids in `KINSHIP_ORDER` /
`BOND_ORDER`). Every effect key is documented in synergy_data.gd and applied
by ONE Synergies hook (`setup`, `hit_mult`, `guard_mult`, `ward_mult`,
`aim_bonus`, `on_hit`, `on_status`, `prevent_death`, `on_death`, `status_guard`, `step`);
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

**Visual of a new event** — the sim emits a Dictionary event (see
`BattleSim.events`); `BattleView._play_events()` turns it into a `BattleVfx`
call (numbers in `BattleVfxData`). Nothing visual may change the sim's result:
the seed-1 checksum must not move.

## The campaign: Acts I-XV (waves 1-450, then it wraps to Act I; DECISIONS C1-C15, A2-A15, J1-J5)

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

## Run layer API (milestone 2, logic only; DECISIONS R1-R11, I1-I4)

One descent is a `RunState` (plain data, no nodes); the modules are static
functions on it. All numbers in `ShopData` / `EconomyData`. Enemies come from `FormationBuilder.build("", wave, seed)` (Campaign
order); the act number for prices from `Economy.act_of_wave()` (via
`Campaign.locate()`, laps count as the acts they stand in for). Units are
Dictionaries `{uid, kind, stars, paid, cell: [col, row] | [], slot: bench 0..8 | -1}`.

```
RunState.new_run(seed: int) -> RunState          # fresh descent, first free roll
s.to_dict() -> Dictionary / RunState.from_dict(d) -> RunState / s.checksum() -> int   # JSON-safe
s.bone, s.wave (next fight), s.best_wave, s.necro_level, s.army_cap(), s.act(), s.farm, s.march_on,
s.offers (Array of class ids, "" = bought), s.locked, s.free_rolls, s.units
s.board_units() / s.bench_units() -> Array; s.unit(uid) / s.unit_at(cell) / s.unit_in_slot(slot) -> Dictionary
s.place(uid, cell: Vector2i) -> bool             # to the board; swaps; refused past Army Cap
s.to_bench(uid, slot := -1) -> bool              # to the bench; swaps; -1 = first free slot
s.class_level(kind) -> int; s.class_level_cost(kind) -> float; s.level_class(kind) -> bool
s.necro_level_cost() -> float (-1.0 at the top); s.level_necro() -> bool
s.spend(amount: float) -> bool; s.gain(amount: float, earned := true)   # the one way Bone comes in (capped)
s.class_preview(kind, stars := 1) -> {level, cost, hp: [now, next], damage: [..], heal: [..], ward: [..]}
Shop.buy(s, offer_index) -> bool                 # to the bench, then merges; full bench / no Bone = false
Shop.sell(s, uid) -> float (Bone refunded); Shop.sell_value(s, uid) -> float
Shop.reroll(s) -> bool; Shop.reroll_cost(s) -> float; Shop.toggle_lock(s)
Shop.price(s, kind) -> float; Shop.odds(s) -> [t1..t5 %]; Shop.pool_left(s, kind) -> int; Shop.unlocked(s, kind) -> bool
Merge.resolve(s) -> Array (uids that gained a star; Shop.buy calls it)
Descent.begin(s) -> BattleSim                    # stepped: the view sets record_events and steps it
Descent.finish(s, sim) -> {wave, won, bone, first_boss, farm}   # apply the result, roll the shop
Descent.play(s) -> Dictionary                    # headless: begin + run + finish
Descent.push(s)                                  # leave Farm mode: next fight = best wave + 1
Descent.unit_mult(s, u) -> float                 # THE one composition of a unit's mult (stars x level)
Descent.sim_board(s) -> Array                    # {kind, cell, mult, stars} board entries for BattleSim
Economy.bone_for_win(w), bone_reward(w, first_boss), loss_reward(w, best), class_level_cost(tier, l),
class_level_mult(l), necro_level_cost(level, act), act_of_wave(w), is_boss_wave(w), act_price(base, act)
Economy.cap(x) -> float (THE clamp, EconomyData.NUM_CAP = 1e300); Economy.to_save(x) -> Variant / from_save(v) -> float
```
**Bone is a float holding a whole number** (DECISIONS O1-O3; R2 amended): every Bone
amount, cost, price, refund, reserve and pay is `float` (exact below 2^53, approximate
above), rounded with `roundf` / `ceilf` / `floorf`; affordability is `bone >= cost`;
Bone comes in only through `RunState.gain()` and every curve and sum passes through
`Economy.cap()`. Saves write Bone with `Economy.to_save()` (a number below 2^53, else
exact `[m, e]` bits) and read it with `from_save()`; print it with `NumFmt.short()`
on screen and `%.0f` in logs (never `%d` / `int()`). Soul Ash, Phylacteries and counts stay ints.
Evolution hooks into `Merge._on_star_up()` (see "Part I systems API"). Autotest: `--bot[=fights]` (RunBot),
`--run-check` (RunCheck, the money rules and the campaign seams; in CI).

## Meta layer API (milestone 3, logic only; DECISIONS M1-M7)

Everything that survives a Reckoning is a `MetaState` (plain JSON-safe data);
its effects reach a run ONLY through `MetaModifiers` (`s.meta`), which the run
layer asks (`Descent.sim_board / enemy_board / begin / finish`,
`RunState.army_cap / new_run`, `Unlocks`). A RunState without a MetaState is
neutral (every M2 baseline is byte-identical). Numbers in `MetaData` /
`OssuaryData`; wall clock only in `SaveGame`.

```
# Start of the app
var d := SaveGame.load_save()          # {} = no save (or --autotest): meta = MetaState.new(), run = null
meta = d["meta"]; run = d["run"]       # run.meta is already MetaModifiers.of(meta); null = between descents
if run == null: run = RunState.new_run(seed, MetaModifiers.of(meta))
var card := Offline.collect(run, int(d["away_s"]))   # pays the Bone; card {away_s, counted_s, capped, waves, bone, win_rate}
                                       # show it when card["waves"] > 0; d["from_backup"] = the main file was bad
# Saving: after each Descent.finish(), after an Ossuary / picker change, on quit / minimise
SaveGame.save(meta, run) -> Error      # no-op (ERR_UNAVAILABLE) under --autotest without --meta-save
# Reckon button
Prestige.preview(run) -> {open, ash, next_wave, next_ash, adds, open_at}   # "Reckon now = ash; clearing wave next_wave adds adds"
Prestige.reckon(run) -> RunState       # null if not open; pays Soul Ash, keeps meta; replace run with the result, then save
# Ossuary screen
OssuaryData.TREES / TREE_NAMES; Ossuary.rows(tree) -> Array[String] (built rows only)
OssuaryData.ROWS[id] -> {name, desc, per_level, max_level, ...}; meta.level(id); Ossuary.cost(meta, id) (-1 = maxed)
Ossuary.buy(meta, id) -> bool; Ossuary.refund_all(meta) -> int; Ossuary.spent(meta) -> int; meta.soul_ash
# Pickers (between descents only: before new_run / right after a Reckoning)
MetaData.DIFFICULTY_ORDER / DIFFICULTIES[id] {name, enemy_mult, ash_mult}; Ossuary.set_difficulty(meta, id) -> bool; meta.difficulty
Ossuary.set_oath(meta, tier) -> bool (0..meta.level("profane_oath")); meta.oath
# Flags the view reads
run.meta.watch_8x() -> bool            # offer 8x watch speed
run.meta.oath_tier(), run.meta.enemy_mult(), run.meta.ash_mult()
# Lifetime (Codex / stats screens)
meta.best_wave_ever, meta.reckonings, meta.soul_ash_total, meta.bosses_cleared, meta.kills {class: n}
Offline.rate(meta) -> {s_per_wave, bone_per_wave, win_rate, samples}   # card["bone"] is a float
```
Autotest: `--bot --descents=N` (MetaBot: Reckons, buys Ossuary rows, prints
per-descent best wave / hours / Soul Ash / wall / curve; see docs/BALANCE.md)
and `--meta-check --meta-save` (MetaCheck; in CI). An Ossuary row needing an
unbuilt system is `"built": false`; a new effect is a row + one MetaModifiers
reader called from the one place it applies.

## Main screen (milestone 2; DECISIONS U1-U12)

`scripts/main.gd` opens the `Shell`, which loads the save and calls
`screen.start(state)` on `MainScreen` (a Control); `screen.fight_applied(state)`
is emitted after every `Descent.finish()` (the Shell saves there). The screen owns the RunState and changes it ONLY through the run layer
API, from its `act_*()` methods (`act_buy(i)`, `act_move(uid, {"cell": Vector2i}
| {"slot": int})`, `act_sell(uid)`, `act_reroll`, `act_lock`, `act_level_necro`,
`act_level_class(kind)`, `act_fight`, `act_push`, `act_speed`, `act_march`,
`act_pause`): each returns "" or the short refusal reason (shown in the top bar
with the "denied" sound). Mouse, touch, keys, pad, the bot and the checks all
call them. `move_reason(uid, target)` says in advance whether a move is legal.

Structure: layout rects, sizes, colours, words, timings and key bindings in
`ScreenData` (areas TOP / LEFT / CENTRE / RIGHT / BENCH / SHOP / CLASSES: a
portrait layout is a second set of rects). Panels: `TopBar` (wave label,
banner queue `top.banner(text, colour)` / `top.refuse()`, Bone count-up, Fight
/ speed / March / Pause, Farm + Push), `KinRail` (Synergies.evaluate() on
Descent.sim_board()), `BossRail` (next boss + the reserved Commander slot),
`BoardPanel` (BattleView with `embedded = true`, `zoom` / `screen_centre`, and
a `UnitSlot` over each undead cell), `ShopPanel` (bench UnitSlots, OfferCards,
Reroll / Lock / Level), `ClassPanel` (RunState.class_preview()), `DetailCard`
(`show_unit_detail` / `show_offer_detail` / `show_text_detail`). Between fights
the board shows `Descent.begin(s)` UNSTEPPED (the next formation; released when
replaced); `act_fight()` begins the real sim with `record_events` and the view
steps it, emitting `fight_done`. Numbers on screen go through `NumFmt.short()`.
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
`matches_bot=yes`, i.e. the same checksum as `--bot=N`). Look at it: `xvfb-run
... --rendering-driver opengl3 -- --seed=3 --screen-demo=tour --screen-shots=DIR`
plays a `ScreenDemoData` script with real mouse / key events (click, drag,
hover, key, idle, fighting, until_wave, bot, fast, march, shot, quit).
`--screen-bot` lets RunBot play the visible screen.

## Menus (milestone 3; DECISIONS V1-V11)

The `Shell` (scripts/screen/shell.gd) owns `meta` and the save: load at start,
`Offline.collect()` + `OfflineCard`, save after every fight / Ossuary change /
quit / focus loss / Web page hide. It answers MainScreen's `menu_requested`,
`ossuary_requested`, `reckon_requested` (from `act_menu()`, `act_ossuary()`,
`act_reckon()`) and opens at most one menu (`_open()`; the screen pauses via
`set_menu_open()`). Menus extend `MenuScreen` (copied from Gravewatch: header
with Back + chip, ornate panel that shrinks to fit, hint strip, `tab_row()`,
`button()`); destructive actions go through `ConfirmDialog.ask()` (Cancel
focused); motion through `UiMotion` (instant under --autotest / Reduce motion).
`shell.between` = between descents (pickers live; Descend, the Loadout's Back or
the first applied fight end it). Words and sizes in `MenuData`. Device options: the `Settings`
autoload (`set_option(key, value)`; `auto_ult`). Screens: TitleMenu, OssuaryScreen
(Loadout button; `before_descent_box` shows the picks), LoadoutScreen (Commander /
ultimate / relics through `Loadout`), CodexScreen (read from the data tables),
SettingsScreen, OfflineCard. Hook still free: `MainScreen.unit_card_hooks`. Web build:
README "Web build" (export, `tools/patch_web_audio.py`, then `sh tools/web_music.sh build/web`; publish
all of `build/web/` including `music/`); Playwright drives it (taps map layout px through the
centred layout; the phone TouchRail adds 140 px).
## Prestige II on screen (DECISIONS X1-X9)

Rail: `BossRail.endgame_row` (Lichdom / Claim, shown once a Lichdom is open or
taken or the Last Claim open) -> `MainScreen.act_lichdom()` (emits
`lichdom_requested`; `Shell.ask_lichdom()` dialog, `Shell.lichdom()`) and
`act_claim()` (`LastClaim.enter()`). `VaultScreen` (Shell.open_vault(tab);
tabs automation / trials; public `buy / toggle / step_reserve / step_reckon /
save_slot / use_slot / play / claim`). Codex tabs masteries / feats. Menus show
Phylacteries with `phyl_value = MenuScreen.phyl_of(meta)` (a second header pill).
Skip animations: `act_skip()` toggles `Settings.skip_farm`; `_skip_frame(budget_ms)`
drives `FarmSkip` (budget measured by the screen), `_stop_skip()` before any
board action / Fight / Push / prestige; `web_hidden` (Shell, Web
visibilitychange) or a minimised window skips too. Trials: `act_trial(id)` plays
`Trials.sim()` waves on the board, `trial_done(id, result)` -> Shell (Claim /
Later, `trial_pending`, `claim_trial()`). Auto-Reckon: `auto_reckon_requested`
(deferred, after the fight is saved) -> `Shell.auto_reckon()`. Feats:
`_toast_feats()` in `_changed()` (Achievements.newly()). Automation banners:
`ScreenData.AUTO_WORDS`. Words / sizes: MenuData "Prestige II screens",
ScreenData "Prestige II on the main screen". Check: `MainScreen._check_skip()`,
`check_endgame(m)`, `Shell._check_endgame()`; demo `--screen-demo=endgame`.
Boot splash: `tools/ot_splash.py` -> `assets/ui/splash.png`.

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
Sigils.offer_price(s) -> float; Sigils.buy_offer(s) -> String     # the shop's sigil (Act IV on; "" = none offered)
Sigils.all_held(s) -> Array; Sigils.pin(s, id) -> String (needs the Reliquary; "" unpins); s.meta.state.pinned_sigil
Descent.finish(s, sim)["sigils"]          # ids dropped by that fight (boss first clear, miniboss 25%)
# Evolutions (never hint a recipe before it is known)
Evolutions.known(meta, evo_id) -> bool; meta.evolutions (ids made at least once)
Evolutions.recipe(evo_id) -> {from, partner, sigil, name}   # show only when known()
Evolutions.of_class(kind) -> Array; EvolutionData.EVOLUTIONS[id] {name, sprite, ...}
Evolutions.cap_cost(u) -> int (2 evolved); s.board_cost(); s.fielded_units(); s.sitting_out() -> Array (uids over the cap)
s.evolved -> Array ("evo@fight" this descent)
# Commanders / ultimates / relics (between descents, like difficulty; all on the MetaState)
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
soul_fills=...`; the multi-descent bot prints it per descent. `--run-check`
and `--meta-check` include `Part1Check`. View preview: `--view-evolve
--view-commander=ID --view-ultimate=ID`.

**Add an evolution:** a row in `EvolutionData.EVOLUTIONS` (from, name, sprite,
sigil, optional partner, mult, set, rite_args), its sigil row in `SigilData`
(+ `ORDER`), the art (`summons/<id>.png` + `_walk`) and its `SpriteData.HEIGHTS`.
**Add a sigil:** a `SigilData.SIGILS` row with existing stat keys (a new key:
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

## Prestige II and endgame API (milestone 5 systems, logic only; DECISIONS L1-L9)

Lichdom and Phylacteries, automation, masteries, skip-farm, the Last Claim,
Oath trials, achievements (GDD §5.4, §7.4, §9.1, §9.3-§9.5). Numbers in
`LichdomData`, `TrialData`, `AchievementData`. State in MetaState's "p2" block
(save version 3); effects through `MetaModifiers` (`phylactery_mult()` in
unit HP / damage and `bone_mult()`, `mastery_mult(kind)` in `Descent.sim_board()`,
the Last Claim record in `ash_mult()`). Automation acts at ONE hook,
`Automation.after_fight()` (end of `Descent.finish()`), through `Policy` (shared
with RunBot) and `RunState.place()`. A pre-Lichdom save is neutral.

```
# Lichdom button (between fights or descents; replace the run with the result, then save)
Lichdom.preview(run) -> {open, phylacteries, best, next_wave, next_phylacteries, open_at, total, mult_now, mult_after,
                         resets: Array[String], keeps: Array[String]}   # "Lichdom now = N Phylacteries"
Lichdom.can(meta) -> bool; Lichdom.lichdom(run) -> RunState (null if not open); Lichdom.phylacteries_for(w) -> int
meta.phylacteries (in hand), meta.phylacteries_total (power), meta.lichdoms, meta.cycle_best()
# Automation shop and settings (Phylacteries; kept through Lichdom)
Automation.shop_rows(meta) -> [{id, name, desc, cost, owned, on, affordable}]   # LichdomData.AUTOMATION_ORDER
Automation.buy(meta, id) -> String ("" or reason); Automation.set_on(meta, id, bool) -> String
Automation.set_reserve(meta, bone: float); meta.auto_reserve (float)      # auto-level / auto-shop leave this Bone
Automation.set_reckon_wave(meta, wave); meta.auto_reckon_wave   # 0 = at the Soul Ash per hour peak
Automation.wants_reckon(run) -> bool   # after each fight: true -> the screen Reckons (Prestige.reckon)
Automation.save_formation(meta, run, slot) -> String; Automation.pick_formation(meta, slot) -> String (-1 = none)
meta.formations [slot] = [[kind, col, row], ...]; meta.formation_slot
Descent.finish(s, sim)["auto"] -> ["auto_level:3", "auto_shop:1", "auto_equip:1", "formation_memory:2"]   # for banners
# Masteries (class level 25 / 50 / 100 in one descent; kept through both prestiges)
Masteries.row(meta, kind) -> {level 0..3, next (class level, -1 at 3), bonus}; Masteries.of(meta, kind)
# Skip animations (Farm mode; the screen owns the time budget)
var fs := FarmSkip.of(run); each frame: fs.advance(max_ticks) -> Array (finish() results of fights done)
fs.stopped: "" | "pushed" | "reckon" (Auto-Reckon asks) | "stopped"; fs.stop() -> Array (plays the current fight out, applies it)
# Last Claim (opens after the last BUILT wave: LastClaim.last_wave() = built stages x 10: 450 with all 15 acts)
LastClaim.info(run) -> {open, last_wave, best, depth, ash_mult}; LastClaim.enter_reason(run) -> String
LastClaim.enter(run) -> String ("" = in: next fight = best + 1, two acts per wave); LastClaim.acts(seed, wave) -> [a, b]
run.claim_from (0 = not in it); meta.last_claim_best
# Oath trials (fixed seed and board; never read the meta)
Trials.rows(meta) -> [{id, name, desc, waves, reward, won}]; Trials.sim(id, i) -> BattleSim (wave i, to step / view)
Trials.play(id) -> {id, won, waves_won, waves, checksum}; Trials.claim(meta, id, result) -> String (reward text, "" = none new)
# Achievements (derived from lifetime counters, never stored)
Achievements.rows(meta) -> [{id, name, desc, value, n, earned}]; Achievements.earned(meta) -> Array
Achievements.newly(meta, before: Array) -> Array   # earned() diffed around a fight: the banners
```
Act rules for two acts: `BattleSim.new(..., act = "a+b")` -> `rules/claim_pair.gd`
(each act's own rule; every ActRule hook chained, `on_kill` included: a new hook must be forwarded there too; a kit finds its own act's rule inside a pair with `ActRule.find(sim, method)`). Autotest: `--bot --descents=N --lichdom`
(MetaBot takes a Lichdom after `LichdomData.BOT_LICH_STALL` descents without a
new cycle best, buys automation in `BOT_AUTOMATION` order, uses Auto-Reckon;
prints a `lichdom N:` line per cycle: descents, sim hours, best wave,
Phylacteries, automation bought, then achievements); `--meta-check` runs
`EndgameCheck` (scripts/meta/endgame_check.gd). A never-stepped or half-run
BattleSim must be `release()`d (or run out) or it leaks.

## Status (Acts I-XV integrated: the campaign is complete, waves 1-450, Nov 2026)

Built:
- M1: the battle sim (20 ticks/s, 45 s Dawn, targeting with preferences /
  commitment / overkill reservation, body-blocking, enemies always advance,
  one resolver, statuses as data, Rites by name), formation templates, the
  enemy growth curve, the rendered battle view (walk strips, lunges, slashes,
  projectiles, hit flashes, deaths, 1x / 2x / 4x), autotest, determinism check, CI.
- The Part I campaign (see "Part I campaign"): Acts I-V, waves 1-150 (then
  the campaign wraps), 15 stages with their floors and tables, 15 minibosses
  and 15 bosses on BossKit (telegraphs, phases, strike poses), the four act
  rules on one `ActRule` mechanism, the 12 base classes and 6 act-unlocked
  classes with their Rites, 7 kinships and 25 Bonds (Synergies; the eleven
  later-class Bonds in DECISIONS B1-B6).
- Part II (A6-A10): Acts VI-X, waves 151-300 (Act X, the Celestial Host, adds Hallowed Light, the Bound Ophan and Throne of Bones), with Berserkergang, Rebirth, Wrath of the Gods and
  Temptation (`CombatResolver.charm()`), twelve minibosses and twelve bosses,
  the Draugr Thane, Ushabti Sentinel, Myrmidon Shade, Succubus and Archfiend,
  and an evolution for every act class (Acts II-IX).
- Part III (A11-A15, integrated L10-L12): Acts XI-XV, waves 301-450 (then the
  campaign wraps; past 450 the Last Claim), with Claims, Line of Fire,
  Abduction (`CombatResolver.lift()`), Stampedes and the Turning Year (the
  Green Mother borrows six other acts' rules, also inside Last Claim pairs),
  fifteen minibosses and fifteen bosses, the Spawn of the Deep, Grave Drone,
  Iron Revenant, Ghost Saucer, Bonehorn and Ossuary Oak with their evolutions
  and sigils: 30 classes, 45 bosses.
- The run layer (DECISIONS R1-R11, I1-I4): RunState, Shop, Merge, Descent,
  Bone, class and Necromancer levels, Farm mode / push, the bot and the money
  self-check.
- The meta layer (M1-M7): saves, offline progress, Reckoning and Soul Ash, the
  Ossuary, difficulty, the Profane Oath, the multi-descent bot.
- Part I systems (S1-S14, logic): evolutions, sigils, Commanders, the Soul
  meter and ultimates, relics (see "Part I systems API").
- Prestige II and the endgame (L1-L9 logic, X1-X9 screens): Lichdom and
  Phylacteries, automation, masteries, skip-farm, the Last Claim, Oath trials,
  achievements (see "Prestige II and endgame API" and "Prestige II on screen"):
  the rail's Lichdom / Claim, the Vault, Skip, trials on the board, the
  Codex's Masteries and Feats, the boot splash.
- The main screen (U1-U12, J4) and menus and saves (V1-V11): playable; it
  shows the later acts' floors, labels, units and bosses, evolved units (gold
  ring), sigil drops and the cost-based Army Cap. The Web build exports and
  plays in Chromium (CI artifact `OssuaryTactics-web`).

- Part I on the main screen (W1-W8): the Commander box, sigils, Loadout,
  Codex, act-rule banners; checked in Chromium at 1280 x 720 and 844 x 390.

Next: owner playtests; the final balance pass (docs/BALANCE.md "The full
curve": the `--lichdom` bot first clears wave 450 in Lichdom cycle 7 after
~45-50 sim hours; late cycles take ~3 h each, faster than GDD §9.1's 2-5 days,
and after the overflow fix (DECISIONS O1) the bot runs away from cycle 9 on:
every fresh descent wins to its 800-fight cap; the first descent walls at 49-50,
below the GDD's 60-80).
