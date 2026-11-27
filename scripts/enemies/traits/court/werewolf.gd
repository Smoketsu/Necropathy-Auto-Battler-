## Werewolf (Necropathy WEREBEAST): a silver-crossbow hunter until its HP falls
## to beast_at, then it turns into the beast for good: its row becomes
## beast_kind's (sprite, melee attack, reach, speed, body), its damage x dmg_mult.
## trait_args: beast_at (HP share, 0..1), beast_kind (EnemyData kind), dmg_mult.
## u.vars: "beast" (true once turned).
extends EnemyTrait


func setup(_sim: BattleSim, u: BattleUnit) -> void:
	u.vars["beast"] = false


func step(sim: BattleSim, u: BattleUnit) -> void:
	if bool(u.vars["beast"]) or u.hp > u.max_hp * float(u.kit_args.get("beast_at", 0.5)):
		return
	u.vars["beast"] = true
	transform(sim, u, String(u.kit_args.get("beast_kind", "")), float(u.kit_args.get("dmg_mult", 1.0)))


## Turns `u` into kind `kind` (EnemyData row) keeping its HP: row, reach, speed,
## body, interval change; damage x `dmg_mult`. Shared with Carmilla's Waking.
static func transform(sim: BattleSim, u: BattleUnit, kind: String, dmg_mult: float) -> void:
	var row: Dictionary = EnemyData.KINDS[kind]
	u.row = row
	u.kind = kind
	u.role = String(row.get("role", u.role))
	u.reach = (float(row["range"]) - 1.0) * BoardData.TILE_PX + CombatData.MELEE_REACH_PX
	u.speed = float(row["speed"])
	u.radius = float(row["radius"])
	u.mass = float(row.get("mass", u.mass))
	u.interval = float(row["interval"])
	u.damage *= dmg_mult
	if sim.record_events:
		sim.emit({"type": "fx", "src": u.id, "id": "abyssal_burst", "pos": u.pos, "size": u.radius * 5.0})
		sim.emit({"type": "rite", "src": u.id, "rite": "transform"})
