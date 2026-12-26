## Vows: the choice a top kinship tier asks for (SynergyData.KINSHIPS "vows";
## DECISIONS KV1-KV7). Static functions on a RunState: s.vows = {kinship id: vow
## id}. The first fight with a top tier on waits for its vow; after that the
## player may swap it between any two fights, free. The fight reads the choice
## through Synergies.effects() alone.
class_name Vows
extends RefCounted


## The kinships at their top tier on `s`'s fighting board, in tracker order.
static func open(s: RunState) -> Array:
	var kin: Dictionary = Synergies.evaluate(s.fielded_units())["kinships"]  # Owned units carry the entry keys it reads.
	return SynergyData.KINSHIP_ORDER.filter(func(id: String) -> bool: return Synergies.at_top(id, int(kin[id]["tier"])))


## The first open kinship with no vow yet ("" = none): Fight is refused until it has one.
static func waiting(s: RunState) -> String:
	if s.over:
		return ""
	for id: String in open(s):
		if not s.vows.has(id):
			return id
	return ""


## Keeps vow `id` for kinship `kid`, replacing the one it had. "" or the refusal reason.
static func pick(s: RunState, kid: String, id: String) -> String:
	if s.over or not open(s).has(kid) or not (SynergyData.KINSHIPS[kid]["vows"] as Dictionary).has(id):
		return "Not on offer"
	s.vows[kid] = id
	return ""


## The row of the vow `s` keeps for kinship `kid` ({} = none yet).
static func kept(s: RunState, kid: String) -> Dictionary:
	return (SynergyData.KINSHIPS[kid]["vows"] as Dictionary).get(s.vows.get(kid, ""), {})
