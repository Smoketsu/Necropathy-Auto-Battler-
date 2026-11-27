## The Draw (Act V, the Shogunate; GDD §5.2 "the first enemy hit each wave is a
## heavy iai cut"; Necropathy's DrawCuts): the first `draws` hits an enemy lands
## in a fight (`draws_full` in waves 6-9, the rule at full strength) are iai cuts
## dealing x draw_mult. Any enemy hit counts (a blow, a shot, a boss special),
## not DoTs. Emits "draw" {src, from, to} for the view's white cut line.
## rule_args: draw_mult (x damage), draws (cuts in waves 1-5 and 10), draws_full
## (cuts in waves 6-9).
extends ActRule

## Iai cuts left this fight.
var left: int = 0
## Iai cuts dealt this fight (the autotest's line).
var cuts: int = 0


func setup(_sim: BattleSim) -> void:
	left = int(args.get("draws_full", 1)) if full_strength() else int(args.get("draws", 1))


func hit(sim: BattleSim, src: BattleUnit, dst: BattleUnit, amount: float) -> float:
	if left <= 0 or src.side != BattleUnit.ENEMY:
		return amount
	left -= 1
	cuts += 1
	if sim.record_events:
		sim.emit({"type": "draw", "src": src.id, "from": src.pos, "to": dst.pos})
	return amount * float(args.get("draw_mult", 1.0))


func report() -> Dictionary:
	return {"draw_cuts": cuts}
