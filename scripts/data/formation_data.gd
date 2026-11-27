## FormationData: the hand-authored enemy formation templates and how many
## enemies each wave of a stage fields (GDD §7.1). A template names ROLES, not
## kinds, so one template works for all 15 factions: FormationBuilder fills
## each slot with a kind of that role from the act's table (EnemyData.ACTS).
## Data only, no logic.
class_name FormationData
extends RefCounted

## Template id -> Array of slots in fill order (the builder fills the first N
## slots, N = the wave's enemy count). A slot is [col 0..6, row 0..3 (0 = the
## enemy front, nearest the undead), role]. Role is a GDD §3.2 role or "any"
## (any role in the act's table). Every template has at least COUNT_MAX slots
## and no repeated cell.
const TEMPLATES: Dictionary = {
	# A frontline wall, skirmishers behind it, a ranged / support back line.
	"vanguard": [
		[3, 0, "frontline"], [2, 0, "frontline"], [4, 0, "frontline"], [3, 2, "ranged"],
		[3, 1, "skirmisher"], [1, 0, "frontline"], [5, 0, "frontline"], [2, 3, "support"],
		[2, 1, "skirmisher"], [4, 1, "skirmisher"], [4, 3, "ranged"], [1, 2, "ranged"],
		[5, 2, "ranged"], [3, 3, "support"],
	],  # TUNING (not in GDD)
	# Two ranks of frontline shoulder to shoulder, archers behind.
	"phalanx": [
		[3, 0, "frontline"], [2, 0, "frontline"], [4, 0, "frontline"], [3, 1, "frontline"],
		[3, 3, "ranged"], [2, 1, "frontline"], [4, 1, "frontline"], [1, 0, "frontline"],
		[5, 0, "frontline"], [2, 3, "ranged"], [4, 3, "ranged"], [3, 2, "support"],
		[1, 1, "frontline"], [5, 1, "frontline"],
	],  # TUNING (not in GDD)
	# A small centre, fast flankers on both wings.
	"pincer": [
		[3, 0, "frontline"], [0, 0, "skirmisher"], [6, 0, "skirmisher"], [3, 2, "ranged"],
		[1, 0, "skirmisher"], [5, 0, "skirmisher"], [3, 1, "frontline"], [0, 1, "skirmisher"],
		[6, 1, "skirmisher"], [3, 3, "support"], [2, 2, "ranged"], [4, 2, "ranged"],
		[1, 1, "skirmisher"], [5, 1, "skirmisher"],
	],  # TUNING (not in GDD)
	# A thin screen in front of a deep firing line.
	"artillery": [
		[3, 0, "frontline"], [2, 2, "ranged"], [4, 2, "ranged"], [3, 3, "support"],
		[2, 0, "frontline"], [4, 0, "frontline"], [1, 2, "ranged"], [5, 2, "ranged"],
		[3, 2, "ranged"], [2, 3, "support"], [4, 3, "support"], [1, 3, "ranged"],
		[5, 3, "ranged"], [3, 1, "skirmisher"],
	],  # TUNING (not in GDD)
	# Everything that runs, everywhere.
	"swarm": [
		[3, 0, "skirmisher"], [2, 0, "skirmisher"], [4, 0, "skirmisher"], [1, 0, "skirmisher"],
		[5, 0, "skirmisher"], [3, 1, "skirmisher"], [0, 0, "skirmisher"], [6, 0, "skirmisher"],
		[2, 1, "skirmisher"], [4, 1, "skirmisher"], [3, 2, "any"], [1, 1, "skirmisher"],
		[5, 1, "skirmisher"], [3, 3, "any"],
	],  # TUNING (not in GDD)
}

## Template ids in a fixed order (the builder picks among them with the sim seed's RNG).
const ORDER: Array[String] = ["vanguard", "phalanx", "pincer", "artillery", "swarm"]

## Enemy count range per wave of a stage: wave-in-stage (1..10) -> [min, max].
## Waves 5 and 10 hold the miniboss / boss in the full game (M2); until then
## they field the larger count of their neighbours.
const COUNTS: Dictionary = {
	1: [4, 5], 2: [4, 6], 3: [5, 7], 4: [6, 9],  # GDD §7.1 "Regular formations ... 4–9 units"
	5: [7, 9],  # GDD §7.1 "Miniboss plus escorts" (M1: no miniboss yet)
	6: [7, 9], 7: [8, 11], 8: [9, 12], 9: [10, 14],  # GDD §7.1 "Larger formations, 7–14 units"
	10: [10, 14],  # GDD §7.1 "Stage boss plus an honour guard" (M1: no boss yet)
}
## Largest count any wave asks for (every template must have this many slots).
const COUNT_MAX: int = 14  # GDD §7.1

## Role -> roles tried next when the act's table has no eligible kind for it, in order.
const ROLE_FALLBACK: Dictionary = {
	"frontline": ["skirmisher", "siege"],  # TUNING (not in GDD)
	"skirmisher": ["frontline"],  # TUNING (not in GDD)
	"ranged": ["caster", "siege", "skirmisher"],  # TUNING (not in GDD)
	"caster": ["ranged", "support", "skirmisher"],  # TUNING (not in GDD)
	"support": ["caster", "ranged", "frontline"],  # TUNING (not in GDD)
	"siege": ["ranged", "caster", "frontline"],  # TUNING (not in GDD)
}
## Waves per stage (wave-in-stage = (wave - 1) % WAVES_PER_STAGE + 1).
const WAVES_PER_STAGE: int = 10  # GDD §2.2 "stages of 10 waves"
