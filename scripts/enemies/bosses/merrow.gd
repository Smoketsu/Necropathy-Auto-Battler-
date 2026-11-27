## Abbot Merrow, Voice of the Deep (Gullhaven Harbour's boss; Necropathy BossMerrow):
##   Brine Wave — the sea answers his sermon: wave_n circles on the usual picks,
##                x wave_mult and a stun (KitMoves.barrage()).
##   Limb Lash  — (his limbs uncoil) lines at lash_n of the undead (the deepest,
##                then the usual picks), x lash_mult (Harbourmaster.throw_line()).
##   Whirl      — from phase 2: he spins, every limb out (KitMoves.slam()), a stun.
##   The Change — phase 3: the priest is gone; he becomes the thing of the deep
##                (court/werewolf transform() into change_kind), damage x change_mult.
## kit_args: wave_n, wave_r_tiles, wave_tele_s, wave_mult, wave_stun_s; lash_n,
## lash_len_tiles, lash_w_px, lash_tele_s, lash_mult; whirl_r_tiles,
## whirl_tele_s, whirl_mult, whirl_stun_s; change_kind, change_mult; BossKit's own.
extends BossKit

## The shared telegraphed line (Harbourmaster.throw_line()).
const Harbourmaster: GDScript = preload("res://scripts/enemies/bosses/harbourmaster.gd")
## The shared change of form.
const Werewolf: GDScript = preload("res://scripts/enemies/traits/court/werewolf.gd")


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # His numbers.
	match id:
		"brine_wave":
			var r := float(a.get("wave_r_tiles", 1.6))  # Radius (tiles).
			return KitMoves.barrage(sim, u, KitMoves.picks(sim, u, int(a.get("wave_n", 2)), r * BoardData.TILE_PX), r,
					float(a.get("wave_tele_s", 1.2)), float(a.get("wave_mult", 1.4)), "stun", float(a.get("wave_stun_s", 1.0)), "tide_splash", "")
		"lash":
			var targets: Array[BattleUnit] = [deepest(sim, u)]  # The deepest first.
			for t: BattleUnit in KitMoves.picks(sim, u, int(a.get("lash_n", 2)), 40.0):
				if not targets.has(t) and targets.size() < int(a.get("lash_n", 2)):
					targets.append(t)
			var any := false  # At least one lash thrown.
			for t: BattleUnit in targets:
				any = Harbourmaster.throw_line(sim, u, t, float(a.get("lash_len_tiles", 7.0)), float(a.get("lash_w_px", 18.0)),
						float(a.get("lash_tele_s", 0.7)), float(a.get("lash_mult", 1.8)), "stun", 0.0, "drowned_tendrils") or any
			return any
		"whirl":
			return KitMoves.slam(sim, u, float(a.get("whirl_r_tiles", 3.0)), float(a.get("whirl_tele_s", 1.0)),
					float(a.get("whirl_mult", 1.6)), "stun", float(a.get("whirl_stun_s", 0.8)), "tide_splash")
	return false


func on_phase(sim: BattleSim, u: BattleUnit, phase: int) -> void:
	if phase == 3:
		Werewolf.transform(sim, u, String(u.kit_args.get("change_kind", "merrow_changed")), float(u.kit_args.get("change_mult", 1.3)))
