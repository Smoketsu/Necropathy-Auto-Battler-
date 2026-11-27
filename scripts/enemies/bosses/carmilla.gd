## Queen Carmilla (Castle Sanguis' boss; Necropathy / Gravewatch court/carmilla):
##   The Mist Dance — she turns to mist and reforms on the undead deepest in
##                    their lines: a circle marks it, then her blades strike there.
##   The Court      — (phase 2+) Vampire Nobles step out beside her.
##   Wing Buffet    — (phase 3, as the Elder) a circle around him, then his
##                    wings batter everything in it: damage and a stun.
## Entering phase 3: the Waking, the Elder rises in her place (row
## elder_kind: the bat-winged horror's art and body; damage x elder_dmg_mult,
## elder_heal of max HP healed).
## kit_args: mist_r_tiles, mist_tele_s, mist_mult; nobles, noble_kind,
## noble_gap_px; elder_kind, elder_dmg_mult, elder_heal (0..1); buffet_r_tiles,
## buffet_tele_s, buffet_mult, buffet_stun_s; cast_pose_s; BossKit's own.
## u.vars: "dmg_buff" (the Elder's damage factor, so called squads keep the wave's growth).
extends BossKit

## The werewolf's form change (shared).
const Werewolf: GDScript = preload("res://scripts/enemies/traits/court/werewolf.gd")


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"mist":
			var t := deepest(sim, u)  # She reforms on it.
			if t == null:
				return false
			var r := float(a.get("mist_r_tiles", 1.6)) * BoardData.TILE_PX  # px.
			var at := t.pos  # Fixed point.
			var tele := float(a.get("mist_tele_s", 0.9))  # s in mist.
			windup(sim, u, tele + CombatData.DT, 1)
			if sim.record_events:
				sim.emit({"type": "fx", "src": u.id, "id": "volley_flash", "pos": u.pos, "size": 60.0})
			circle(sim, u, at, r, tele, func() -> void:
				if sim.record_events:
					sim.emit({"type": "dash", "src": u.id, "from": u.pos, "to": at})
					sim.emit({"type": "fx", "src": u.id, "id": "vael_cleave", "pos": at, "size": r * 2.0})
					sim.emit({"type": "impact", "src": u.id, "pos": at, "splash": r, "rite": true})
				u.pos = at
				pose(sim, u, 3, 0.5)
				for e: BattleUnit in in_circle(sim, u, at, r):
					CombatResolver.damage(sim, u, e, u.damage * float(a.get("mist_mult", 1.0)), true))
			return true
		"nobles":
			BossStrikes.call_squad(sim, u, [[String(a.get("noble_kind", "vampire_noble")), int(a.get("nobles", 2))]], 0.8, float(a.get("noble_gap_px", 34.0)))
			return true
		"buffet":
			var r := float(a.get("buffet_r_tiles", 2.4)) * BoardData.TILE_PX  # px.
			if in_circle(sim, u, u.pos, r).is_empty():
				return false
			var tele := float(a.get("buffet_tele_s", 1.1))  # Wind-up (s).
			windup(sim, u, tele, 1)
			circle(sim, u, u.pos, r, tele, func() -> void:
				if sim.record_events:
					sim.emit({"type": "fx", "src": u.id, "id": "sentinel_sweep", "pos": u.pos, "size": r * 2.0})
					sim.emit({"type": "impact", "src": u.id, "pos": u.pos, "splash": r, "rite": true})
				for e: BattleUnit in in_circle(sim, u, u.pos, r):
					CombatResolver.damage(sim, u, e, u.damage * float(a.get("buffet_mult", 1.0)), true)
					CombatResolver.apply_status(sim, u, e, "stun", float(a.get("buffet_stun_s", 0.0))))
			return true
	return false


## Phase 3: the Waking.
func on_phase(sim: BattleSim, u: BattleUnit, phase: int) -> void:
	if phase != 3:
		return
	var a := u.kit_args  # Its numbers.
	var m := float(a.get("elder_dmg_mult", 1.0))  # Damage factor.
	u.vars["dmg_buff"] = m
	Werewolf.transform(sim, u, String(a.get("elder_kind", "carmilla_elder")), m)
	CombatResolver.heal(sim, u, u, u.max_hp * float(a.get("elder_heal", 0.0)))
	pose(sim, u, 1, float(a.get("cast_pose_s", 0.6)))
	var casts: Dictionary = u.vars["casts"]
	casts["elder"] = int(casts.get("elder", 0)) + 1
