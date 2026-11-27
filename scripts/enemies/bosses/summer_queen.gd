## The Summer Queen (the Fae Court's boss; Necropathy BossSummerQueen,
## Gravewatch wild/summer_queen; the Bargain is left out, as in Gravewatch):
##   Petals     — petals fall on the usual picks (petals [per phase] circles,
##                KitMoves.barrage): damage and "weaken" for petal_weaken_s.
##   The Revel  — her summer: every enemy within revel_r_tiles of her is hasted
##                (status "rally") for revel_s (BossStrikes.rally).
##   The Masque — phase 2 on: she hides behind her mask (pose 1) and calls
##                masks [per phase] courtiers wearing her face (KitMoves.call_in);
##                for masque_s she takes x masque_mult damage (incoming()).
## kit_args: petals ([per phase]), petal_r_tiles, petal_tele_s, petal_mult,
## petal_weaken_s; revel_r_tiles, revel_s; masks ([per phase]), mask_tele_s,
## mask_gap_px, masque_s, masque_mult (0..1); BossKit's own.
## u.vars: "masque_until" (tick the Masque ends).
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Her numbers.
	var ph := int(u.vars["phase"])  # Phase now.
	match id:
		"petals":
			var counts: Array = a.get("petals", [2])
			var r := float(a.get("petal_r_tiles", 1.5))  # Radius (tiles).
			return KitMoves.barrage(sim, u, KitMoves.picks(sim, u, int(counts[mini(ph, counts.size()) - 1]), r * BoardData.TILE_PX), r,
					float(a.get("petal_tele_s", 1.1)), float(a.get("petal_mult", 1.0)), "weaken", float(a.get("petal_weaken_s", 0.0)), "holy_impact", "")
		"revel":
			BossStrikes.rally(sim, u, float(a.get("revel_r_tiles", 5.0)) * BoardData.TILE_PX, "rally", float(a.get("revel_s", 4.0)))
			pose(sim, u, 1, 0.6)
			return true
		"masque":
			var counts: Array = a.get("masks", [0])
			var n := int(counts[mini(ph, counts.size()) - 1])  # Courtiers this phase.
			if n <= 0:
				return false
			var s := float(a.get("masque_s", 6.0))  # Hidden (s).
			KitMoves.call_in(sim, u, [["wild_masked_courtier", n]], float(a.get("mask_tele_s", 1.0)), float(a.get("mask_gap_px", 30.0)))
			u.vars["masque_until"] = sim.tick + ticks(s)
			pose(sim, u, 1, s)
			return true
	return false


func incoming(sim: BattleSim, u: BattleUnit, _src: BattleUnit, amount: float) -> float:
	if sim.tick < int(u.vars.get("masque_until", 0)):
		return amount * float(u.kit_args.get("masque_mult", 1.0))
	return amount
