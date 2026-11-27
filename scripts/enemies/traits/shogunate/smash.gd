## Smash (the Shogunate's oni; Necropathy OniKit "every third blow smashes the
## post and stuns its bodies"): every `every`-th basic blow it raises the
## kanabō over the body it struck: a circle of r_tiles there is telegraphed
## tele_s (the oni stands in its wind-up), then every undead inside takes mult
## x its damage and a stun_s stun. trait_args: every (blows, >= 1), r_tiles
## (tiles), tele_s (s), mult, stun_s (s). u.vars: "blows" (blows struck so far).
extends EnemyTrait


func setup(_sim: BattleSim, u: BattleUnit) -> void:
	u.vars["blows"] = 0


func on_attack(sim: BattleSim, u: BattleUnit, t: BattleUnit) -> void:
	u.vars["blows"] = int(u.vars["blows"]) + 1
	if int(u.vars["blows"]) % maxi(1, int(u.kit_args.get("every", 3))) != 0:
		return
	var a := u.kit_args  # Its numbers.
	var picks: Array[BattleUnit] = [t]
	KitMoves.barrage(sim, u, picks, float(a.get("r_tiles", 1.4)), float(a.get("tele_s", 0.6)), float(a.get("mult", 1.0)),
			"stun", float(a.get("stun_s", 0.0)), "golem_slam", "")
