## OssuaryData: the Ossuary's Soul Ash upgrades (GDD §9.2) as data rows,
## Necropathy's trees repurposed for the auto battler. Logic lives in
## scripts/meta/ossuary.gd (buying, refunds) and MetaModifiers (the one path
## every effect takes into a run); this file holds data only.
class_name OssuaryData
extends RefCounted

## Tree ids in screen order.
const TREES: Array[String] = ["necromancy", "shadowcraft", "survival", "fortune", "dominion", "oath"]  # GDD §9.2
## Shown name of each tree.
const TREE_NAMES: Dictionary = {
	"necromancy": "Necromancy", "shadowcraft": "Shadowcraft", "survival": "Survival",
	"fortune": "Fortune", "dominion": "Dominion", "oath": "Oath",
}  # GDD §9.2

## Upgrade rows (id -> row), listed in screen order inside each tree. Keys:
##   tree        — TREES id.
##   name        — shown name.
##   desc        — one-line effect text ("%s" = per_level x level, formatted by the UI).
##   stat        — MetaModifiers key it feeds (one reader each).
##   per_level   — effect per level (units in the stat's comment in MetaModifiers).
##   max_level   — highest level (>= 1).
##   cost        — Soul Ash price of level 1. Range 1-10000.
##   cost_growth — price of level L+1 = cost x cost_growth^L, rounded up. Range 1-5.
##   built       — false = needs a system not built yet: listed in data, never offered or bought.
const ROWS: Dictionary = {
	# Necromancy
	"necrotic_marrow": {"tree": "necromancy", "name": "Necrotic Marrow", "desc": "+%d%% unit HP",
		"stat": "unit_hp", "per_level": 0.2, "max_level": 20, "cost": 2, "cost_growth": 1.3, "built": true},  # TUNING (not in GDD)
	"sharpened_bones": {"tree": "necromancy", "name": "Sharpened Bones", "desc": "+%d%% unit damage",
		"stat": "unit_damage", "per_level": 0.2, "max_level": 20, "cost": 2, "cost_growth": 1.3, "built": true},  # TUNING (not in GDD)
	"legion_of_bone": {"tree": "necromancy", "name": "Legion of Bone", "desc": "+%d Army Cap",
		"stat": "army_cap", "per_level": 1.0, "max_level": 2, "cost": 25, "cost_growth": 3.0, "built": true},  # TUNING (not in GDD)
	"commanders_presence": {"tree": "necromancy", "name": "Commander's Presence", "desc": "+%d%% damage per distinct class on the board",
		"stat": "presence_damage", "per_level": 0.01, "max_level": 3, "cost": 10, "cost_growth": 2.0, "built": true},  # TUNING (not in GDD) Necropathy's 1% per class per level
	# Shadowcraft
	"quickened_rites": {"tree": "shadowcraft", "name": "Quickened Rites", "desc": "+%d%% Rite charge",
		"stat": "rite_gain", "per_level": 0.08, "max_level": 5, "cost": 8, "cost_growth": 1.6, "built": true},  # TUNING (not in GDD)
	"dark_tithe": {"tree": "shadowcraft", "name": "Dark Tithe", "desc": "+%d%% Soul meter",
		"stat": "soul_meter", "per_level": 0.1, "max_level": 3, "cost": 10, "cost_growth": 2.0, "built": true},  # GDD §9.2; cost TUNING; read by MetaModifiers.soul_gain()
	"grim_haste": {"tree": "shadowcraft", "name": "Grim Haste", "desc": "8x watch speed",
		"stat": "watch_8x", "per_level": 1.0, "max_level": 1, "cost": 15, "cost_growth": 1.0, "built": true},  # GDD §5.4 "8x after a Soul Ash upgrade"; cost TUNING
	# Survival
	"bone_mail": {"tree": "survival", "name": "Bone Mail", "desc": "+%d%% unit armour",
		"stat": "armour", "per_level": 0.03, "max_level": 5, "cost": 6, "cost_growth": 1.6, "built": true},  # TUNING (not in GDD) armour fraction added
	"last_rites": {"tree": "survival", "name": "Last Rites", "desc": "The first unit to fall each wave survives at 1 HP",
		"stat": "last_rites", "per_level": 1.0, "max_level": 1, "cost": 30, "cost_growth": 1.0, "built": true},  # GDD §9.2; cost TUNING
	# Fortune
	"ash_harvest": {"tree": "fortune", "name": "Ash Harvest", "desc": "+%d%% Soul Ash",
		"stat": "ash_gain", "per_level": 0.1, "max_level": 10, "cost": 8, "cost_growth": 1.45, "built": true},  # TUNING (not in GDD)
	"grave_tithe": {"tree": "fortune", "name": "Grave Tithe", "desc": "+%d%% Bone",
		"stat": "bone_gain", "per_level": 0.1, "max_level": 20, "cost": 3, "cost_growth": 1.3, "built": true},  # TUNING (not in GDD)
	"fates_thread": {"tree": "fortune", "name": "Fate's Thread", "desc": "+%d free rerolls at the start of each descent",
		"stat": "free_rolls", "per_level": 1.0, "max_level": 3, "cost": 6, "cost_growth": 2.0, "built": true},  # TUNING (not in GDD) DECISIONS M6
	"long_vigil": {"tree": "fortune", "name": "Long Vigil", "desc": "+%d h offline cap",
		"stat": "offline_cap_s", "per_level": 7200.0, "max_level": 6, "cost": 6, "cost_growth": 1.5, "built": true},  # GDD §5.4 / §9.2 "+2 h per level"; cost TUNING
	# Dominion
	"head_start": {"tree": "dominion", "name": "Head Start", "desc": "Start each descent at wave 10 / 25 / 50",
		"stat": "head_start", "per_level": 1.0, "max_level": 3, "cost": 15, "cost_growth": 3.0, "built": true},  # GDD §9.2; cost TUNING; waves in MetaData.HEAD_START_WAVES
	"chosen_vanguard": {"tree": "dominion", "name": "Chosen Vanguard", "desc": "Start with a 2-star tier-1 unit",
		"stat": "vanguard", "per_level": 1.0, "max_level": 1, "cost": 10, "cost_growth": 1.0, "built": true},  # GDD §9.2; cost TUNING
	"reliquary": {"tree": "dominion", "name": "Reliquary", "desc": "Pin 1 sigil through Reckoning",
		"stat": "reliquary", "per_level": 1.0, "max_level": 1, "cost": 40, "cost_growth": 1.0, "built": true},  # GDD §9.2; cost TUNING; MetaState.pinned_sigil (Sigils.pin())
	"relic_altar": {"tree": "dominion", "name": "Relic Altar", "desc": "+%d relic slots",
		"stat": "relic_slots", "per_level": 1.0, "max_level": 2, "cost": 40, "cost_growth": 2.5, "built": true},  # GDD §8.3 "1 slot, up to 3 with upgrades"; cost TUNING
	# Oath
	"profane_oath": {"tree": "oath", "name": "Profane Oath", "desc": "Opens Oath tier %d: tougher waves, more Soul Ash",
		"stat": "oath_max", "per_level": 1.0, "max_level": 5, "cost": 10, "cost_growth": 1.5, "built": true},  # GDD §9.2; cost TUNING; tier effects in MetaData.OATH_*
}
