## Drain (the Vampire Noble's blood-drain beam; Necropathy: 1.4 s, a hit every
## 0.25 s): every every_s (the first after first_s), when its target is in
## reach, it drains it for `pulses` pulses pulse_s apart: each deals mult x its
## damage and heals the Noble by what landed (a blood thread shows each pulse).
## trait_args: first_s, every_s, pulse_s (s); pulses (1..20); mult.
## u.vars: "drain_next" (tick of the next drain).
extends EnemyTrait


func setup(sim: BattleSim, u: BattleUnit) -> void:
	u.vars["drain_next"] = sim.tick + BossKit.ticks(float(u.kit_args.get("first_s", 3.0)))


func step(sim: BattleSim, u: BattleUnit) -> void:
	var t := u.target  # Its victim.
	if sim.tick < int(u.vars["drain_next"]) or t == null or not t.alive or not UnitAI.in_reach(u, t) or CombatResolver.stopped(sim, u):
		return
	var a := u.kit_args  # Its numbers.
	u.vars["drain_next"] = sim.tick + BossKit.ticks(float(a.get("every_s", 7.0)))
	var dmg := u.damage * float(a.get("mult", 0.5))  # Per pulse.
	for i in int(a.get("pulses", 5)):
		sim.later(float(i + 1) * float(a.get("pulse_s", 0.25)), func() -> void:
			if not u.alive or not t.alive:
				return
			if sim.record_events:
				sim.emit({"type": "heal", "src": t.id, "dst": u.id, "amount": 0.0})  # The blood thread (look only).
			CombatResolver.heal(sim, u, u, CombatResolver.damage(sim, u, t, dmg, true)))
