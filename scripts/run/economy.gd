## Economy: the growth curves of GDD §6.1 as functions of the wave (numbers in
## EconomyData). M1 needs only the enemy curve; the shop / Bone agents add
## bone_for_win() and level costs here, next to it.
class_name Economy
extends RefCounted


## E(w) / E_0: the HP and damage multiplier of wave `wave`'s enemies (wave >= 1).
static func enemy_scale(wave: int) -> float:
	return pow(EconomyData.ENEMY_GROWTH, float(maxi(wave, 1) - 1))
