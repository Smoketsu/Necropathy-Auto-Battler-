## Atlas (Liberty Heights' miniboss; Necropathy atlas, the strongman Super):
##   Throw — he hurls a car at the undead deepest in their lines: the car flies
##           its arc while the landing circle fills, then damage and a stun.
##   Quake — he stamps: a circle around him, then damage and a stagger.
## No phases. kit_args: throw_r_tiles, throw_tele_s, throw_mult, throw_stun_s,
## throw_sprite (lobbed sprite key); quake_r_tiles, quake_tele_s, quake_mult,
## quake_stagger_s; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"throw":
			var t := deepest(sim, u)  # The back line.
			if t == null:
				return false
			var picks: Array[BattleUnit] = [t]
			return KitMoves.barrage(sim, u, picks, float(a.get("throw_r_tiles", 1.5)), float(a.get("throw_tele_s", 1.4)),
					float(a.get("throw_mult", 1.0)), "stun", float(a.get("throw_stun_s", 0.0)), "empire_blast", String(a.get("throw_sprite", "")))
		"quake":
			return KitMoves.slam(sim, u, float(a.get("quake_r_tiles", 2.2)), float(a.get("quake_tele_s", 1.0)),
					float(a.get("quake_mult", 1.0)), "stagger", float(a.get("quake_stagger_s", 0.0)), "golem_slam")
	return false
