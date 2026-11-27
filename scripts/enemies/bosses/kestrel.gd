## Kestrel, the Dead Pixel (the Scrap Wastes' boss; Necropathy BossKestrel):
##   Lock-On — she kneels (pose 1) and paints `locks` undead (the usual picks)
##             for paint_s, then a rail slug flies at each (LockOn.paint():
##             shots, so Line of Fire stops them on the first undead), x lock_mult.
##   Decoys  — from phase 2: decoy_n holograms of her step out (decoy_kind, at
##             her growth) and draw blows, flickering out after decoy_life_s.
##   Blades  — phase 3: she drops the rifle for her arm blades (court/werewolf
##             transform() into blades_kind, damage x blades_mult) and charges
##             (BossKit.charge() with the charge_* kit_args).
## kit_args: locks, paint_s, lock_mult; decoy_n, decoy_kind, decoy_life_s,
## decoy_tele_s, decoy_gap_px; blades_kind, blades_mult; BossKit.charge()'s
## charge_*; BossKit's own.
extends BossKit

## The shared Lock-On paint.
const LockOn: GDScript = preload("res://scripts/enemies/traits/empire/lock_on.gd")
## The shared change of form.
const Werewolf: GDScript = preload("res://scripts/enemies/traits/court/werewolf.gd")


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Her numbers.
	match id:
		"lock":
			var picks := KitMoves.picks(sim, u, int(a.get("locks", 3)), 40.0)  # Painted undead.
			if picks.is_empty():
				return false
			var paint := float(a.get("paint_s", 1.6))  # Aim (s).
			windup(sim, u, paint, 1)
			for t: BattleUnit in picks:
				LockOn.paint(sim, u, t, paint, u.damage * float(a.get("lock_mult", 2.5)))
			return true
		"decoys":
			var tele := float(a.get("decoy_tele_s", 0.8))  # Flicker-in (s).
			var gap := float(a.get("decoy_gap_px", 40.0))  # Spacing (px).
			var mult := u.damage / float(u.row["damage"])  # Her growth.
			pose(sim, u, 1, tele)
			for i in int(a.get("decoy_n", 3)):
				var at := u.pos + Vector2(float(u.facing) * gap, gap * float(i - 1))  # Ahead of her, across the front.
				circle(sim, u, at, 16.0, tele, func() -> void:
					sim.spawn(u.side, String(a.get("decoy_kind", "kestrel_decoy")), at, mult, float(a.get("decoy_life_s", 10.0))))
			return true
		"charge":
			return charge(sim, u, u.target)
	return false


func on_phase(sim: BattleSim, u: BattleUnit, phase: int) -> void:
	if phase == 3:
		Werewolf.transform(sim, u, String(u.kit_args.get("blades_kind", "kestrel_blades")), float(u.kit_args.get("blades_mult", 1.3)))
