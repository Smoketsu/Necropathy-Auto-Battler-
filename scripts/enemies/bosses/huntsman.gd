## The Huntsman of the Wild Hunt (the Greenwood's miniboss; Necropathy
## HuntsmanKit, Gravewatch wild/call with a stun ring):
##   Horn — he sounds his horn: a circle of horn_r_tiles around him, then damage
##          and a stun on every undead inside (KitMoves.slam).
##   Pack — the horn calls the pack: `pack` beside him (KitMoves.call_in).
## No phases. kit_args: horn_r_tiles, horn_tele_s, horn_mult, horn_stun_s;
## pack ([[kind, count], ...]), pack_tele_s, pack_gap_px; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # His numbers.
	match id:
		"horn":
			return KitMoves.slam(sim, u, float(a.get("horn_r_tiles", 2.6)), float(a.get("horn_tele_s", 1.0)),
					float(a.get("horn_mult", 1.0)), "stun", float(a.get("horn_stun_s", 0.0)), "sentinel_sweep")
		"pack":
			KitMoves.call_in(sim, u, a.get("pack", []), float(a.get("pack_tele_s", 0.9)), float(a.get("pack_gap_px", 22.0)))
			return true
	return false
