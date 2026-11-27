## Admiral Isabeau Marrec, the Sea Wolf (the Treasure Galleon's boss;
## Necropathy BossMarrec):
##   Lunge        — a sabre lunge through her target's line (BossKit.charge()).
##   The Fleet    — her flagship's broadside: fleet_count circles on the undead
##                  (densest, target, deepest), then the shells land.
##   Gold Fever   — (phase 3) she scatters cursed coins around her; for gold_s
##                  she takes gold_taken of every hit.
## Entering phase 2: the Boarding, her marines land on the undead flank
## (Boarding's landing, scripts/combat/act_rules/corsair.gd land()).
## kit_args: the charge_* keys; fleet_count, fleet_r_tiles, fleet_tele_s,
## fleet_mult; gold_s, gold_taken (0..1), gold_coins, gold_spread_px; marines
## ([[kind, count], ...]), marine_tele_s; BossKit's own.
## u.vars: "gold_until" (tick Gold Fever ends).
extends BossKit

## Boarding's landing helper.
const Boarding: GDScript = preload("res://scripts/combat/act_rules/corsair.gd")
## The crew-list helper (the Ghost Bosun's).
const Bosun: GDScript = preload("res://scripts/enemies/bosses/ghost_bosun.gd")


func setup(sim: BattleSim, u: BattleUnit) -> void:
	super.setup(sim, u)
	u.vars["gold_until"] = 0


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"lunge":
			return charge(sim, u, u.target)
		"fleet":
			var r := float(a.get("fleet_r_tiles", 1.5)) * BoardData.TILE_PX  # Shell radius (px).
			return BossStrikes.circles(sim, u, BossStrikes.picks(sim, u, int(a.get("fleet_count", 2)), "spread", r), r,
					float(a.get("fleet_tele_s", 1.5)), u.damage * float(a.get("fleet_mult", 1.0)), "", 0.0, "corpse_explosion")
		"gold_fever":
			var s := float(a.get("gold_s", 5.0))  # Seconds.
			u.vars["gold_until"] = sim.tick + ticks(s)
			pose(sim, u, 1, 0.6)
			if sim.record_events:
				var n := int(a.get("gold_coins", 4))  # Coins thrown (look only).
				var spread := float(a.get("gold_spread_px", 40.0))  # px.
				for i in n:
					var to := u.pos + Vector2.from_angle(TAU * float(i) / float(n)) * spread
					sim.emit({"type": "lob", "src": u.id, "from": u.pos, "to": to, "ticks": ticks(0.5), "sprite": "corsair/cursed_coin"})
			return true
	return false


## Gold Fever: one damage factor while it lasts.
func incoming(sim: BattleSim, u: BattleUnit, _src: BattleUnit, amount: float) -> float:
	return amount * float(u.kit_args.get("gold_taken", 0.5)) if sim.tick < int(u.vars["gold_until"]) else amount


## Phase 2: the Boarding.
func on_phase(sim: BattleSim, u: BattleUnit, phase: int) -> void:
	if phase != 2:
		return
	Boarding.land(sim, Bosun.crew_of(u, u.kit_args.get("marines", [])), float(u.kit_args.get("marine_tele_s", 1.2)), u.id)
	pose(sim, u, 1, 0.6)
	var casts: Dictionary = u.vars["casts"]
	casts["boarding"] = int(casts.get("boarding", 0)) + 1
