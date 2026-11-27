## Deus Ex Machina, Varn wired into its core (the Iron Citadel's boss, the
## Empire's finale; Necropathy BossDeusExMachina):
##   Chaingun   — the Walker spins up (pose 1) and fires chain_n rounds at the
##                usual picks (BetaBuild.burst(): shots, Line of Fire applies).
##   Salvo      — salvo_n missiles lobbed onto the usual picks, x salvo_mult.
##   Siege Core — phase 2: it kneels and plants (court/werewolf transform() into
##   / Drones     siege_kind, speed 0); the Drones special raises `drones` shield
##                drones round it; while one flies it takes x shield_mult.
##   Lance      — from phase 2: a long beam down the line through the deepest
##                undead, x lance_mult (Harbourmaster.throw_line()).
##   The Founder — phase 3: the core cracks open, Varn's face in the light
##                (transform into founder_kind, damage x founder_mult); Pulse,
##                a ring blast round it (KitMoves.slam()), a stun.
## kit_args: chain_n, chain_tele_s, chain_mult; salvo_n, salvo_r_tiles,
## salvo_tele_s, salvo_mult; drones, drone_kind, drone_gap_px, drone_tele_s,
## shield_mult, siege_kind; lance_len_tiles, lance_w_px, lance_tele_s,
## lance_mult; founder_kind, founder_mult; pulse_r_tiles, pulse_tele_s,
## pulse_mult, pulse_stun_s; BossKit's own.
extends BossKit

## The shared shot burst.
const BetaBuild: GDScript = preload("res://scripts/enemies/bosses/beta_build.gd")
## The shared telegraphed line.
const Harbourmaster: GDScript = preload("res://scripts/enemies/bosses/harbourmaster.gd")
## The shared change of form.
const Werewolf: GDScript = preload("res://scripts/enemies/traits/court/werewolf.gd")


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"chaingun":
			return BetaBuild.burst(sim, u, int(a.get("chain_n", 6)), float(a.get("chain_tele_s", 0.6)), u.damage * float(a.get("chain_mult", 0.8)))
		"salvo":
			var r := float(a.get("salvo_r_tiles", 1.2))  # Radius (tiles).
			return KitMoves.barrage(sim, u, KitMoves.picks(sim, u, int(a.get("salvo_n", 4)), r * BoardData.TILE_PX), r,
					float(a.get("salvo_tele_s", 1.3)), float(a.get("salvo_mult", 1.5)), "stun", 0.0, "empire_blast", "projectiles/empire_missile")
		"drones":
			if _drones(sim, u) > 0:
				return false
			var tele := float(a.get("drone_tele_s", 1.0))  # Lift-off (s).
			var gap := float(a.get("drone_gap_px", 50.0))  # Ring radius (px).
			var n := int(a.get("drones", 3))  # Drones.
			var mult := u.damage / float(u.row["damage"])  # Its growth.
			pose(sim, u, 1, tele)
			for i in n:
				var at := u.pos + Vector2.from_angle(TAU * float(i) / float(n) + PI * 0.5) * gap  # Round the core.
				circle(sim, u, at, 12.0, tele, func() -> void:
					sim.spawn(u.side, String(a.get("drone_kind", "deus_shield_drone")), at, mult))
			return true
		"lance":
			return Harbourmaster.throw_line(sim, u, deepest(sim, u), float(a.get("lance_len_tiles", 11.0)), float(a.get("lance_w_px", 26.0)),
					float(a.get("lance_tele_s", 1.4)), float(a.get("lance_mult", 2.6)), "stun", 0.0, "beam_hit")
		"pulse":
			return KitMoves.slam(sim, u, float(a.get("pulse_r_tiles", 3.6)), float(a.get("pulse_tele_s", 1.1)),
					float(a.get("pulse_mult", 1.6)), "stun", float(a.get("pulse_stun_s", 0.8)), "empire_blast")
	return false


func on_phase(sim: BattleSim, u: BattleUnit, phase: int) -> void:
	if phase == 2:
		Werewolf.transform(sim, u, String(u.kit_args.get("siege_kind", "deus_siege")), 1.0)
	elif phase == 3:
		Werewolf.transform(sim, u, String(u.kit_args.get("founder_kind", "deus_founder")), float(u.kit_args.get("founder_mult", 1.3)))


## The Siege Core's shield: x shield_mult while a shield drone flies.
func incoming(sim: BattleSim, u: BattleUnit, _src: BattleUnit, amount: float) -> float:
	return amount * float(u.kit_args.get("shield_mult", 0.4)) if _drones(sim, u) > 0 else amount


## Its living shield drones.
static func _drones(sim: BattleSim, u: BattleUnit) -> int:
	var n := 0
	var kind := String(u.kit_args.get("drone_kind", "deus_shield_drone"))
	for o: BattleUnit in sim.units:
		if o.alive and o.side == u.side and o.kind == kind:
			n += 1
	return n
