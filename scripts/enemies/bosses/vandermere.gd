## Captain Cornelius Vandermere (the Maelstrom's boss; Necropathy BossVandermere):
##   Dead Men's Oath — in phase 1 he takes oath_taken of every hit; phase 2
##                     breaks the Oath (a burst of spectral light).
##   Lantern Volley  — ghost-lights fall on the weakest undead: lantern_count
##                     circles (3 / 4 / 5 by phase), then they burst.
##   The Crew        — a drowned crew boards on the undead flank (Boarding's landing).
##   The Maelstrom   — (phase 3) a whirlpool on the densest knot: the circle
##                     shows, then it drags everyone inside maelstrom_pull_px
##                     toward its eye and crushes them.
## kit_args: oath_taken (0..1); lantern_count ([per phase]), lantern_r_tiles,
## lantern_tele_s, lantern_mult; crew_s, crew ([[kind, count], ...]);
## maelstrom_r_tiles, maelstrom_tele_s, maelstrom_mult, maelstrom_pull_px; BossKit's own.
extends BossKit

## Boarding's landing helper.
const Boarding: GDScript = preload("res://scripts/combat/act_rules/corsair.gd")
## The crew-list helper (the Ghost Bosun's).
const Bosun: GDScript = preload("res://scripts/enemies/bosses/ghost_bosun.gd")


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"lantern":
			var counts: Array = a.get("lantern_count", [3])  # Lights per phase.
			var n := int(counts[mini(int(u.vars["phase"]), counts.size()) - 1])  # Lights now.
			var r := float(a.get("lantern_r_tiles", 1.2)) * BoardData.TILE_PX  # px.
			return BossStrikes.circles(sim, u, BossStrikes.picks(sim, u, n, "weakest", r), r,
					float(a.get("lantern_tele_s", 1.4)), u.damage * float(a.get("lantern_mult", 1.0)), "", 0.0, "abyssal_burst")
		"crew":
			var tele := float(a.get("crew_s", 1.0))  # s.
			windup(sim, u, tele, 1)
			Boarding.land(sim, Bosun.crew_of(u, a.get("crew", [])), tele, u.id)
			return true
		"maelstrom":
			var r := float(a.get("maelstrom_r_tiles", 3.0)) * BoardData.TILE_PX  # Whirlpool radius (px).
			var t := densest(sim, u, r)  # Its eye.
			if t == null:
				return false
			var at := t.pos  # Fixed point.
			var tele := float(a.get("maelstrom_tele_s", 1.6))  # Wind-up (s).
			windup(sim, u, tele, 1)
			circle(sim, u, at, r, tele, func() -> void:
				pose(sim, u, 3, 0.5)
				if sim.record_events:
					sim.emit({"type": "fx", "src": u.id, "id": "tide_splash", "pos": at, "size": r * 2.0})
					sim.emit({"type": "impact", "src": u.id, "pos": at, "splash": r, "rite": true})
				for e: BattleUnit in in_circle(sim, u, at, r):
					var d := at - e.pos  # Toward the eye.
					e.pos += d.limit_length(float(a.get("maelstrom_pull_px", 40.0)))
					CombatResolver.damage(sim, u, e, u.damage * float(a.get("maelstrom_mult", 1.0)), true))
			return true
	return false


## Dead Men's Oath: one damage factor while phase 1 lasts.
func incoming(_sim: BattleSim, u: BattleUnit, _src: BattleUnit, amount: float) -> float:
	return amount * float(u.kit_args.get("oath_taken", 1.0)) if int(u.vars.get("phase", 1)) == 1 else amount


## Phase 2: the Oath breaks.
func on_phase(sim: BattleSim, u: BattleUnit, phase: int) -> void:
	if phase != 2:
		return
	pose(sim, u, 1, 0.6)
	if sim.record_events:
		sim.emit({"type": "fx", "src": u.id, "id": "abyssal_burst", "pos": u.pos, "size": u.radius * 6.0})
	var casts: Dictionary = u.vars["casts"]
	casts["oath_broken"] = int(casts.get("oath_broken", 0)) + 1
