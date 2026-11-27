# Design decisions not covered by the GDD

Every decision made while building that `docs/GDD.md` does not settle. The
§13.3 defaults confirmed with the foundation brief come first. **Append a row
when you make a decision the GDD does not cover**, and mark the GDD open
question it answers.

| # | Area | Decision |
|---|---|---|
| D1 | Grid (GDD §13.3) | The grid is 7 x 4 (TFT-like), not 5 x 3. `BoardData.COLS` / `ROWS`. |
| D2 | Movement (GDD §13.3) | The grid is placement-only: units start on cell centres, then fight in continuous space (steering, body-blocking). No snapping to cells. |
| D3 | Offline (GDD §13.3) | The base offline cap stays 12 h (`EconomyData.OFFLINE_CAP_S`), not 8 h. |
| D4 | Saves (GDD §13.3) | No link to the Necropathy save: nothing is read from it. The project name gives Ossuary Tactics its own `user://`. |
| D5 | Synergies (GDD §13.3) | Kinships only for the act-unlocked units: no 15 new Bonds. |
| D6 | Name (GDD §13.3) | The name stays "Necropathy: Ossuary Tactics". |
| D7 | Reach | A unit's reach is edge to edge: `(range - 1) * TILE_PX + MELEE_REACH_PX` (range 1 = 8 px, 3 = 72 px, 4 = 104 px). Melee walks until the gap is 50% of its reach, ranged 90%, then attacks while within the full reach (no jitter at the boundary). |
| D8 | Rites (M1) | Necropathy's base five classes have no summon ability, so each gets a small Rite: Warrior Shield Bash (x2 damage + 1 s stun), Archer Volley (3 arrows at the best targets in reach), Mage Soul Nova (x1.5 damage, 2.5-tile radius on its target), Mender Mass Mend (12 HP to every wounded ally in 4 tiles), Warder Bulwark (18 HP barrier on allies in 3 tiles). A Rite that finds nothing to do keeps the meter full and retries next tick. Enemies have no Rites yet. |
| D9 | Warder | GDD §3.4 has no Warder column: HP 45, damage 2 (priest bolt), ward 14 barrier HP per action, 2.5 s, range 3. Its basic action wards the most threatened ally in reach (hit in the last 3 s, or a frontline unit in melee) whose barrier is under half a ward; the stronger barrier wins, no stacking (Necropathy's rule). |
| D10 | Healers | A healer (row `heal`) heals the ally in reach missing the largest HP fraction (at least half a heal missing), otherwise it attacks with its `damage` (the Mender's "3 (heals 8)"). The Chaplain uses the same rule (GDD §5.2 "Chaplains heal"). |
| D11 | Enemy stats | Covenant E_0 stats are Necropathy's roughly x1.7 HP and damage for grid fights; the Purifier keeps Necropathy's x1.5 vs undead (`undead_mult`). The Templar's charge is not in M1 (later, with the boss kits). Armour is a fraction (Necropathy's enemy `armor`), capped at 0.9, not Gravewatch's flat armour. |
| D12 | Crits | Every damaging hit may crit: 5% base (`CombatData.BASE_CRIT`) + row `crit`, x1.5, rolled on the sim RNG. |
| D13 | Statuses | Statuses are data rows (`CombatData.STATUSES`: stops / move / attack / dmg_out / dmg_in / boss_half) applied with a power 0..1 (the multiplier is `lerp(1, value, power)`); reapplying keeps the longer time and the stronger power, no stacking. |
| D14 | Layout | Landscape: the undead grid on the left facing right, the enemy grid mirrored on the right, 160 px of no-man's land, 48 px cells; the battle view draws the arena at x1.5 (`BattleVfxData.WORLD_ZOOM`). Columns run top to bottom, row 0 is the front. |
| D15 | Formations | Formations use their own RNG seeded from `[run_seed, wave, "formation"].hash()`, so the battle RNG stream (`run_seed ^ wave`) is untouched. Waves 5 and 10 field the larger counts (7-9, 10-14) until minibosses and bosses exist (M2). |
| D16 | Prototype flow | In the M1 battle view a loss drops back one wave and March On continues (GDD §2.2 Farm mode comes in M3). The autotest plays every wave 1..N on its own, whatever the previous result. |
| D17 | Audio | M1 plays Necropathy's sampled sound effects only (a lean `Sfx`, no synthesizer, no music yet). |
| D18 | Sim events | The sim emits view events (`BattleSim.events`) only when `record_events` is on (the view); headless runs skip building them. |
