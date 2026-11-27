## The Hive Mother (the Crash Site's boss; Necropathy BossHiveMother /
## Gravewatch concord/hive_mother):
##   Egg Wave  — she lays a wave of eggs: `eggs` x egg_kind hatch beside her
##               (KitMoves.call_in), never more than egg_max standing.
##   Acid      — acid lobbed on acid_n undead (KitMoves.picks): circles of
##               acid_r_tiles, x acid_mult and weakened for acid_weaken_s.
##   Burrow    — (from phase 2) she dives under the field and bursts up under the
##               undead deepest in their lines: a circle of erupt_r_tiles shows
##               for dive_tele_s, then she is there: x erupt_mult and a stun.
##   Flight    — phase 3: she takes wing (form_kind's look), damage x form_mult.
## kit_args: eggs, egg_kind, egg_max, egg_tele_s, egg_gap_px; acid_n,
## acid_r_tiles, acid_tele_s, acid_mult, acid_weaken_s; erupt_r_tiles,
## dive_tele_s, erupt_mult, erupt_stun_s; form_kind, form_mult; BossKit's own.
extends BossKit

## The shared row swap (a unit changes row mid-fight; the view follows its sprite).
const Werewolf: GDScript = preload("res://scripts/enemies/traits/court/werewolf.gd")


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Her numbers.
	match id:
		"eggs":
			var kind := String(a.get("egg_kind", "concord_broodling"))  # What hatches.
			var n := 0  # Standing now.
			for o: BattleUnit in sim.units:
				if o.alive and o.side == u.side and o.kind == kind:
					n += 1
			var want := mini(int(a.get("eggs", 4)), int(a.get("egg_max", 8)) - n)  # To lay now.
			if want <= 0:
				return false
			return KitMoves.call_in(sim, u, [[kind, want]], float(a.get("egg_tele_s", 1.0)), float(a.get("egg_gap_px", 24.0))) > 0
		"acid":
			var r := float(a.get("acid_r_tiles", 1.3))  # Radius (tiles).
			return KitMoves.barrage(sim, u, KitMoves.picks(sim, u, int(a.get("acid_n", 2)), r * BoardData.TILE_PX), r,
					float(a.get("acid_tele_s", 1.3)), float(a.get("acid_mult", 1.4)), "weaken", float(a.get("acid_weaken_s", 2.5)),
					"spore_cloud", "projectiles/radiant_bolt")
		"burrow":
			var t := deepest(sim, u)  # Where she bursts up.
			if t == null:
				return false
			var at := t.pos  # Fixed point.
			var r := float(a.get("erupt_r_tiles", 1.6)) * BoardData.TILE_PX  # Radius (px).
			var tele := float(a.get("dive_tele_s", 1.5))  # Under the ground (s).
			windup(sim, u, tele, 1)
			circle(sim, u, at, r, tele, func() -> void:
				u.pos = at
				u.prev_pos = at
				pose(sim, u, 3, 0.6)
				if sim.record_events:
					sim.emit({"type": "fx", "src": u.id, "id": "golem_slam", "pos": at, "size": r * 2.2})
					sim.emit({"type": "impact", "src": u.id, "pos": at, "splash": r, "rite": true})
				for e: BattleUnit in in_circle(sim, u, at, r):
					CombatResolver.damage(sim, u, e, u.damage * float(a.get("erupt_mult", 2.0)), true)
					CombatResolver.apply_status(sim, u, e, "stun", float(a.get("erupt_stun_s", 0.8))))
			return true
	return false


func on_phase(sim: BattleSim, u: BattleUnit, phase: int) -> void:
	if phase == 3:
		Werewolf.transform(sim, u, String(u.kit_args.get("form_kind", "hive_mother_flight")), float(u.kit_args.get("form_mult", 1.3)))
