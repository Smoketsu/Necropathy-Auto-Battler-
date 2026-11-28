## MetaModifiers: the ONE path every Ossuary / difficulty / Oath effect takes
## into a descent (GDD §9.2, §9.4). A RunState carries one (`s.meta`); the
## run layer asks it, never MetaState directly:
##   Descent.sim_board()   unit_hp_mult(), unit_dmg_mult(distinct), armour_add(), rite_gain()
##   Descent.begin()       last_rites()
##   Descent.enemy_board() enemy_mult()                (difficulty x Oath, in one place)
##   Descent.finish()      bone_mult(); then on_fight() (farm ring, lifetime stats, unlocks)
##   RunState.army_cap()   army_cap_bonus()
##   RunState.new_run()    start_wave(), vanguard(), free_rolls()
##   Prestige              ash_mult()     Offline   offline_cap_s()   the view   watch_8x()
##   Descent.begin()       soul_gain() (Dark Tithe)   Sigils.pin()  reliquary()   Loadout  relic_slots()
##   Prestige II           phylactery_mult() (inside unit_hp_mult / unit_dmg_mult / bone_mult),
##                         mastery_mult(kind) (Descent.sim_board()), the Last Claim record (ash_mult());
##                         on_fight() also records masteries, the Lichdom cycle best and the Last Claim depth.
## The Commander / relic / ultimate picks have their own reader next to it,
## `loadout` (LoadoutModifiers, the Part I systems), built from the same state.
## Live: it reads its MetaState on every call, so an Ossuary purchase counts at
## once. `state` null (the default) = every factor neutral, so a run without a
## save plays exactly as before the meta layer (the baselines stay byte-identical).
class_name MetaModifiers
extends RefCounted

## The meta save it reads (null = no meta: every factor neutral).
var state: MetaState = null
## The Commander / relic / ultimate reader of the same state (neutral without one).
var loadout: LoadoutModifiers = LoadoutModifiers.new()


## A modifier set reading `m` (null = neutral).
static func of(m: MetaState) -> MetaModifiers:
	var mm := MetaModifiers.new()
	mm.state = m
	mm.loadout = LoadoutModifiers.of(m)
	return mm


## Effect of every bought row whose stat is `stat`: sum of per_level x level (0 without a save).
func _sum(stat: String) -> float:
	if state == null:
		return 0.0
	var t := 0.0  # Running total.
	for id: String in OssuaryData.ROWS:
		var row: Dictionary = OssuaryData.ROWS[id]
		if String(row["stat"]) == stat and bool(row["built"]):
			t += float(row["per_level"]) * float(state.level(id))
	return t


## Unit HP multiplier (Necrotic Marrow x Phylacteries). x1+.
func unit_hp_mult() -> float:
	return (1.0 + _sum("unit_hp")) * phylactery_mult()


## Unit damage multiplier (Sharpened Bones, Commander's Presence per distinct
## class among `distinct` board classes, Phylacteries). x1+.
func unit_dmg_mult(distinct: int) -> float:
	return (1.0 + _sum("unit_damage")) * (1.0 + _sum("presence_damage") * float(distinct)) * phylactery_mult()


## Unit HP / damage and Bone multiplier of the Phylacteries earned (x PHYLACTERY_MULT^n; 1 without). GDD §9.3.
func phylactery_mult() -> float:
	return 1.0 if state == null else pow(LichdomData.PHYLACTERY_MULT, float(state.phylacteries_total))


## HP and damage multiplier of class `kind`'s units from its mastery (Descent.sim_board()). GDD §9.4.
func mastery_mult(kind: String) -> float:
	return 1.0 if state == null else 1.0 + LichdomData.MASTERY_BONUS * float(state.masteries.get(kind, 0))


## Armour fraction added to every undead unit (Bone Mail; capped by the sim). 0+.
func armour_add() -> float:
	return _sum("armour")


## Rite charge multiplier (Quickened Rites). x1+.
func rite_gain() -> float:
	return 1.0 + _sum("rite_gain")


## True with Last Rites (the first undead to fall each wave survives at 1 HP).
func last_rites() -> bool:
	return _sum("last_rites") > 0.0


## Extra Army Cap (Legion of Bone). 0+.
func army_cap_bonus() -> int:
	return roundi(_sum("army_cap"))


## Bone multiplier M_bone of every win (Grave Tithe). x1+.
func bone_mult() -> float:
	return (1.0 + _sum("bone_gain")) * phylactery_mult()


## Enemy HP and damage multiplier: difficulty x (1 + Oath tier x OATH_ENEMY_PER_TIER).
func enemy_mult() -> float:
	if state == null:
		return 1.0
	return float(MetaData.DIFFICULTIES[state.difficulty]["enemy_mult"]) * (1.0 + float(oath_tier()) * MetaData.OATH_ENEMY_PER_TIER)


## Profane Oath tier in force (the chosen tier, never above the level bought).
func oath_tier() -> int:
	return 0 if state == null else clampi(state.oath, 0, roundi(_sum("oath_max")))


## Soul Ash multiplier M of a Reckoning: difficulty x Oath x Ash Harvest x the Last Claim record (GDD §7.4).
func ash_mult() -> float:
	if state == null:
		return 1.0
	return float(MetaData.DIFFICULTIES[state.difficulty]["ash_mult"]) * (1.0 + float(oath_tier()) * MetaData.OATH_ASH_PER_TIER) * (1.0 + _sum("ash_gain")) * (1.0 + LichdomData.CLAIM_ASH_PER_WAVE * float(state.last_claim_best))


## Offline cap in seconds (12 h + Long Vigil).
func offline_cap_s() -> int:
	return MetaData.OFFLINE_CAP_S + roundi(_sum("offline_cap_s"))


## Wave a new descent starts at (Head Start; 1 without it).
func start_wave() -> int:
	return MetaData.HEAD_START_WAVES[clampi(roundi(_sum("head_start")), 0, MetaData.HEAD_START_WAVES.size() - 1)]


## True with Chosen Vanguard (a new descent starts with a 2-star MetaData.VANGUARD_KIND).
func vanguard() -> bool:
	return _sum("vanguard") > 0.0


## Free rerolls a new descent starts with (Fate's Thread).
func free_rolls() -> int:
	return roundi(_sum("free_rolls"))


## Soul meter gain multiplier (Dark Tithe). x1+.
func soul_gain() -> float:
	return 1.0 + _sum("soul_meter")


## True with the Reliquary (one sigil may be pinned through a Reckoning).
func reliquary() -> bool:
	return _sum("reliquary") > 0.0


## Relic slots (1 + Relic Altar levels, at most RelicData.MAX_SLOTS).
func relic_slots() -> int:
	return mini(RelicData.BASE_SLOTS + roundi(_sum("relic_slots")), RelicData.MAX_SLOTS)


## True when the view may offer 8x watch speed (Grim Haste).
func watch_8x() -> bool:
	return _sum("watch_8x") > 0.0


## Meta bookkeeping after a fight of `s` (called by Descent.finish(), the one
## place): the best wave ever, boss first clears (permanent {"boss": id}
## unlocks), lifetime kills per class, and a farm fight into the offline ring.
## `res` = finish()'s result, `ticks` = the fight's sim ticks, `farmed` = it was a farm fight.
func on_fight(s: RunState, sim: BattleSim, res: Dictionary, farmed: bool) -> void:
	if state == null:
		return
	state.best_wave_ever = maxi(state.best_wave_ever, s.best_wave)
	if bool(res["won"]) and Economy.is_boss_wave(int(res["wave"])):
		var boss := String(Campaign.stage(int(res["wave"])).get("boss", ""))  # Its EnemyData kind.
		if boss != "" and not state.bosses_cleared.has(boss):
			state.bosses_cleared.append(boss)
	for u: BattleUnit in sim.units:
		if u.side == BattleUnit.UNDEAD and u.kills > 0:
			state.kills[u.kind] = int(state.kills.get(u.kind, 0)) + u.kills
	if farmed:
		Offline.record(state, sim.tick, float(res["bone"]), bool(res["won"]))
	if state.lichdoms > 0:
		state.cycle_best_wave = maxi(state.cycle_best_wave, s.best_wave)
	Masteries.record(state, s)
	LastClaim.record(state, s)
