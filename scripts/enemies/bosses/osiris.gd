## Osiris and Ammit (the Hall of Two Truths' boss; Necropathy / Gravewatch
## dynasty/osiris: the Judge, the Weighing, the Devourer; one body, one bar):
##   Judge    — gold glyphs of judgment on `glyphs` undead (the densest knot, his
##              target, the deepest): circles, then the verdict: damage and a weaken.
##   Court    — his court (`court`) comes to his throne.
##   Weighing — phase 2 begins: the hearts are weighed and his fallen rise: up to
##              weigh_n fallen allies within weigh_r_tiles at weigh_hp (Anubis's
##              raise_fallen(), the one raising helper).
##   Devourer — phase 3 begins: Ammit takes the throne's place (the row becomes
##              ammit_kind through the werewolf's transform(): sprite, speed,
##              reach, body; damage x ammit_dmg; HP kept). As Ammit he no longer
##              judges or calls his court; "devour" = a lane through his target
##              fills, then the charge (BossKit.charge with the charge_* keys),
##              and he heals eat_heal of his max HP for each undead it slays.
## kit_args: glyphs, glyph_r_tiles, glyph_tele_s, glyph_mult, glyph_weaken_s;
## court ([[kind, count], ...]), court_tele_s, court_gap_px; weigh_n, weigh_r_tiles,
## weigh_tele_s, weigh_hp; ammit_kind, ammit_dmg; charge_*; eat_heal; BossKit's own.
## u.vars: "ammit" (bool: the Devourer has come).
extends BossKit

## Anubis's kit script (its static raise_fallen()).
const ANUBIS: GDScript = preload("res://scripts/enemies/bosses/anubis.gd")
## The werewolf trait script (its static transform()).
const WEREWOLF: GDScript = preload("res://scripts/enemies/traits/court/werewolf.gd")


func setup(sim: BattleSim, u: BattleUnit) -> void:
	super(sim, u)
	u.vars["ammit"] = false


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # His numbers.
	var ammit := bool(u.vars["ammit"])  # The Devourer has come.
	match id:
		"judge":
			if ammit:
				return false
			var r := float(a.get("glyph_r_tiles", 1.4)) * BoardData.TILE_PX  # Radius (px).
			return KitMoves.barrage(sim, u, KitMoves.picks(sim, u, int(a.get("glyphs", 3)), r), float(a.get("glyph_r_tiles", 1.4)),
					float(a.get("glyph_tele_s", 1.3)), float(a.get("glyph_mult", 1.0)), "weaken", float(a.get("glyph_weaken_s", 0.0)), "holy_impact", "")
		"court":
			if ammit:
				return false
			KitMoves.call_in(sim, u, a.get("court", []), float(a.get("court_tele_s", 1.0)), float(a.get("court_gap_px", 28.0)))
			return true
		"devour":
			if not ammit or u.target == null:
				return false
			var before := _kills(sim, u)  # Undead it had slain before the charge.
			if not charge(sim, u, u.target):
				return false
			sim.later(float(a.get("charge_tele_s", 0.7)) + float(a.get("charge_s", 0.5)) + CombatData.DT, func() -> void:
				if u.alive:
					var eaten := _kills(sim, u) - before  # Slain by the charge.
					if eaten > 0:
						CombatResolver.heal(sim, u, u, u.max_hp * float(a.get("eat_heal", 0.0)) * float(eaten)))
			return true
	return false


## Phase 2: the Weighing; phase 3: the Devourer.
func on_phase(sim: BattleSim, u: BattleUnit, phase: int) -> void:
	var a := u.kit_args  # His numbers.
	if phase == 2:
		if sim.record_events:
			sim.emit({"type": "rule", "src": u.id, "text": "The Weighing of the Heart"})
		ANUBIS.raise_fallen(sim, u, int(a.get("weigh_n", 4)), float(a.get("weigh_r_tiles", 10.0)) * BoardData.TILE_PX,
				float(a.get("weigh_tele_s", 1.5)), float(a.get("weigh_hp", 0.6)))
	elif phase == 3 and not bool(u.vars["ammit"]):
		u.vars["ammit"] = true
		WEREWOLF.transform(sim, u, String(a.get("ammit_kind", "ammit")), float(a.get("ammit_dmg", 1.0)))
		if sim.record_events:
			sim.emit({"type": "rule", "src": u.id, "text": "Ammit the Devourer"})


## Undead slain by `u` so far (its kill count).
func _kills(_sim: BattleSim, u: BattleUnit) -> int:
	return u.kills
