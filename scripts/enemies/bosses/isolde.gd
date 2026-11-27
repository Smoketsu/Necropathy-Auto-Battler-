## Isolde Vane, the Witch of the Red Moon (the Witchwood's boss; Necropathy /
## Gravewatch court/isolde), a caster who fights from range:
##   Hex Circles    — hex_count circles on the undead (densest, target, deepest):
##                    a little damage and a long weaken. 2 / 2 / 3 by phase.
##   Cauldron Bombs — bomb_count circles on the weakest undead, then the bombs
##                    burst. 2 / 3 / 3 by phase.
## Entering phase 2: the Three Sisters step out of the fen beside her. Phase 3
## (the Red Moon) speeds both up (phase_cooldown).
## kit_args: hex_count / bomb_count ([per phase]), hex_r_tiles, hex_tele_s,
## hex_mult, hex_weaken_s; bomb_r_tiles, bomb_tele_s, bomb_mult; sisters,
## sister_kind, sister_gap_px, cast_pose_s; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	var ph := int(u.vars["phase"])  # Phase now.
	match id:
		"hex":
			var c: Array = a.get("hex_count", [2])  # Circles per phase.
			var r := float(a.get("hex_r_tiles", 1.8)) * BoardData.TILE_PX  # px.
			return BossStrikes.circles(sim, u, BossStrikes.picks(sim, u, int(c[mini(ph, c.size()) - 1]), "spread", r), r,
					float(a.get("hex_tele_s", 1.2)), u.damage * float(a.get("hex_mult", 1.0)), "weaken", float(a.get("hex_weaken_s", 4.0)), "abyssal_burst")
		"bombs":
			var c: Array = a.get("bomb_count", [2])  # Bombs per phase.
			var r := float(a.get("bomb_r_tiles", 1.5)) * BoardData.TILE_PX  # px.
			return BossStrikes.circles(sim, u, BossStrikes.picks(sim, u, int(c[mini(ph, c.size()) - 1]), "weakest", r), r,
					float(a.get("bomb_tele_s", 1.2)), u.damage * float(a.get("bomb_mult", 1.0)), "", 0.0, "corpse_explosion")
	return false


## Phase 2: the Three Sisters.
func on_phase(sim: BattleSim, u: BattleUnit, phase: int) -> void:
	if phase != 2:
		return
	var a := u.kit_args  # Its numbers.
	BossStrikes.call_squad(sim, u, [[String(a.get("sister_kind", "isolde_sister")), int(a.get("sisters", 3))]], 0.8, float(a.get("sister_gap_px", 40.0)))
	pose(sim, u, 1, float(a.get("cast_pose_s", 0.6)))
	var casts: Dictionary = u.vars["casts"]
	casts["sisters"] = int(casts.get("sisters", 0)) + 1
