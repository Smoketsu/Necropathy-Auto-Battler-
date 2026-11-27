## Rebirth (Act VII, the Necropolis Dynasty; GDD §5.2 "fallen enemies return
## once unless killed by area damage"; Necropathy's Rebirth and the Names): an
## enemy whose row carries "rebirth" (in waves 6-9, with all_full, every fodder
## and elite) that falls to a blow that is NOT area damage leaves its gold Name
## on the body (a telegraph circle at its real size for rise_s); then it rises
## where it fell at rise_hp of its max HP, through CombatResolver.revive() (the
## one revive path, "reassemble" event). It returns once (u.vars "reborn"); an
## area blow (a blast, a slam, a Rite's circle) burns the Name and it stays down.
## While Names lie on the field the fight is not won (sim.pending).
## rule_args: rise_s (s), rise_hp (0..1), all_full (bool).
## Counters: "reborn" (enemies that rose), "names_burned" (kept down by area damage).
extends ActRule

## The rule's banner was shown this fight.
var told: bool = false


func on_kill(sim: BattleSim, _src: BattleUnit, dst: BattleUnit, area: bool) -> void:
	if dst.side != BattleUnit.ENEMY or bool(dst.vars.get("reborn", false)) or dst.expires > 0:
		return
	var rank := String(dst.row.get("rank", "fodder"))  # Bosses and minibosses never return.
	if rank == "boss" or rank == "miniboss" or float(dst.row.get("speed", 1.0)) <= 0.0:
		return
	if not bool(dst.row.get("rebirth", false)) and not (full_strength() and bool(args.get("all_full", false))):
		return
	dst.vars["reborn"] = true
	if area:
		count("names_burned", 1.0)
		if sim.record_events:
			sim.emit({"type": "fx", "src": -1, "id": "holy_impact", "pos": dst.pos, "size": dst.radius * 3.0})
		return
	var wait := float(args.get("rise_s", 2.5))  # The Name lies this long (s).
	sim.pending += 1
	if sim.record_events:
		sim.emit({"type": "telegraph", "src": dst.id, "shape": "circle", "pos": dst.pos, "r": dst.radius + 6.0, "ticks": BossKit.ticks(wait)})
		if not told:
			told = true
			sim.emit({"type": "rule", "src": dst.id, "text": "Rebirth: the Names rise again"})
	sim.later(wait, func() -> void:
		sim.pending -= 1
		if sim.done or bool(dst.vars.get("eaten", false)):  # Its body was devoured meanwhile (the Devourer's Whelp).
			return
		CombatResolver.revive(sim, dst, float(args.get("rise_hp", 0.5)))
		if dst.alive:
			count("reborn", 1.0))
