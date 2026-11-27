## Vargr, the Moon-Eater (Ravensmoor's boss; Necropathy / Gravewatch court/vargr):
##   The Hunt       — a line through his target, then a bounding lunge along it
##                    (BossKit.charge()); Bloodfeast heals him on every bite.
##   The Turning    — (phase 2+) he howls and his pack answers: werewolves step
##                    out beside him.
##   The Moon-Eater — (phase 3) a circle around him, then he tears through
##                    everything in it: damage and a bleed.
## kit_args: the charge_* keys; pack ([[kind, count], ...]), pack_s; moon_r_tiles,
## moon_tele_s, moon_mult, moon_bleed_mult (bleed dps = damage x this),
## moon_bleed_s; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"lunge":
			return charge(sim, u, u.target)
		"howl":
			BossStrikes.call_squad(sim, u, a.get("pack", []), float(a.get("pack_s", 1.0)), 30.0)
			windup(sim, u, float(a.get("pack_s", 1.0)), 1)
			return true
		"moon_eater":
			var r := float(a.get("moon_r_tiles", 2.5)) * BoardData.TILE_PX  # px.
			if in_circle(sim, u, u.pos, r).is_empty():
				return false
			var tele := float(a.get("moon_tele_s", 1.3))  # Wind-up (s).
			windup(sim, u, tele, 1)
			circle(sim, u, u.pos, r, tele, func() -> void:
				pose(sim, u, 3, 0.5)
				if sim.record_events:
					sim.emit({"type": "fx", "src": u.id, "id": "vael_cleave", "pos": u.pos, "size": r * 2.0})
					sim.emit({"type": "impact", "src": u.id, "pos": u.pos, "splash": r, "rite": true})
				for e: BattleUnit in in_circle(sim, u, u.pos, r):
					CombatResolver.damage(sim, u, e, u.damage * float(a.get("moon_mult", 1.0)), true)
					CombatResolver.bleed(sim, u, e, u.damage * float(a.get("moon_bleed_mult", 0.3)), float(a.get("moon_bleed_s", 4.0))))
			return true
	return false
