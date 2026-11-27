## Seraiel, Warden of the Gate (the Silver Stair's boss; Necropathy BossSeraiel,
## Gravewatch host/seraiel):
##   Sword — the flaming white sword sweeps all round him: a circle, then damage
##           and a stun on every undead inside (KitMoves.slam; the sword raised, pose 1).
##   Gate  — the Gate closes: still shafts of light (gates [per phase]) laid along
##           the front through his target's and the deepest undead's columns
##           (HostMoves.band axis 1): damage and a weaken on everyone in them.
##   Trial — phase 2 on: the scales fill and Judges (judges [per phase]) descend
##           beside him (KitMoves.call_in).
## kit_args: sword_r_tiles, sword_tele_s, sword_mult, sword_stun_s; gates ([per
## phase]), gate_w_px, gate_tele_s, gate_mult, gate_weaken_s; judges ([per
## phase]), judge_kind, judge_tele_s, judge_gap_px; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # His numbers.
	var ph := int(u.vars["phase"])  # Phase now.
	match id:
		"sword":
			return KitMoves.slam(sim, u, float(a.get("sword_r_tiles", 2.6)), float(a.get("sword_tele_s", 0.9)),
					float(a.get("sword_mult", 1.0)), "stun", float(a.get("sword_stun_s", 0.0)), "sentinel_sweep")
		"gate":
			var counts: Array = a.get("gates", [1])
			var n := int(counts[mini(ph, counts.size()) - 1])  # Shafts this phase.
			var picks := KitMoves.picks(sim, u, n, BoardData.CELL_PX)  # Through whom.
			if picks.is_empty():
				return false
			for t: BattleUnit in picks:
				HostMoves.band(sim, u, t.pos, 1, float(a.get("gate_w_px", 44.0)), float(a.get("gate_tele_s", 1.4)),
						float(a.get("gate_mult", 1.0)), "weaken", float(a.get("gate_weaken_s", 0.0)))
			return true
		"trial":
			var counts: Array = a.get("judges", [0])
			var n := int(counts[mini(ph, counts.size()) - 1])  # Judges this phase.
			if n <= 0:
				return false
			KitMoves.call_in(sim, u, [[String(a.get("judge_kind", "host_judge")), n]], float(a.get("judge_tele_s", 1.2)),
					float(a.get("judge_gap_px", 34.0)))
			return true
	return false
