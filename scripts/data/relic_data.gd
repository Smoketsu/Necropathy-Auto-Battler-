## RelicData: the relics (GDD §8.3), permanent Soul Ash-bought pre-run picks
## with a trade-off each, from Necropathy's relic_data.gd. Owned relics live
## in MetaState.owned, the equipped ones in MetaState.relics (1 slot, +1 per
## level of the Ossuary's Relic Altar, up to MAX_SLOTS); chosen between
## descents. Every effect key has one reader (LoadoutModifiers, Auras, Sigils).
## Data only, no logic.
class_name RelicData
extends RefCounted

## Relic id -> row. Keys:
##   name    — shown name.
##   icon    — icon art key (assets/sprites/icons/<icon>.png).
##   desc    — one-line effect text (boon, then cost).
##   cost    — Soul Ash price (bought once, kept forever). Range 1-1000.
##   effects — {key: value}, summed over equipped relics:
##             "hp"            +fraction of unit HP (negative = the cost, -1..0)  -> LoadoutModifiers.hp_mult()
##             "damage"        +fraction of unit damage (0-1)                    -> LoadoutModifiers.dmg_mult()
##             "rite"          +fraction of Rite charge (0-1)                    -> LoadoutModifiers.rite_gain()
##             "cap"           +Army Cap (0-2)                                   -> LoadoutModifiers.army_cap_bonus()
##             "ult_power"     +fraction of ultimate power (negative = the cost) -> LoadoutModifiers.ult_power()
##             "reroll_every"  a free reroll on each pushed win of a wave divisible by this (waves) -> Descent.finish()
##             "tier1_start"   1 = a new descent starts with a 1-star of every open tier-1 class -> RunState.new_run()
##             "boss_sigils"   extra sigils per boss first clear (0-2)           -> Sigils.after_win()
##             "shop_sigil_every" the shop's sigil offer comes only every N-th roll (1 = every roll) -> Sigils.roll_offer()
##             "revive_first"  once per wave the first undead to fall revives at this HP fraction (0-1) -> Auras.spare()
##             "soul_start"    Soul meter starts each wave this full (fraction 0-1) -> Descent.begin()
const RELICS: Dictionary = {
	"bone_abacus": {"name": "Bone Abacus", "icon": "relic_bone_abacus", "cost": 30,
		"desc": "A free reroll every 5 waves", "effects": {"reroll_every": 5}},  # GDD §8.3; cost TUNING
	"hollow_crown": {"name": "Hollow Crown", "icon": "relic_hollow_crown", "cost": 60,
		"desc": "+1 Army Cap, -10% unit HP", "effects": {"cap": 1, "hp": -0.1}},  # GDD §8.3; cost TUNING
	"war_drum": {"name": "War Drum", "icon": "relic_war_drum", "cost": 40,
		"desc": "+12% unit damage, -10% ultimate power", "effects": {"damage": 0.12, "ult_power": -0.1}},  # GDD §8.3; cost TUNING
	"bone_flute": {"name": "Bone Flute", "icon": "relic_bone_flute", "cost": 35,
		"desc": "Rite meters fill 15% faster, -10% unit HP", "effects": {"rite": 0.15, "hp": -0.1}},  # GDD §8.3; cost TUNING
	"deathlords_seal": {"name": "Deathlord's Seal", "icon": "relic_deathlords_seal", "cost": 50,
		"desc": "Start with a free 1-star of every tier-1 unit, -15% unit HP", "effects": {"tier1_start": 1, "hp": -0.15}},  # GDD §8.3; cost TUNING
	"grave_lantern": {"name": "Grave Lantern", "icon": "relic_grave_lantern", "cost": 45,
		"desc": "Boss first clears drop 1 extra sigil, fewer shop sigil offers", "effects": {"boss_sigils": 1, "shop_sigil_every": 2}},  # GDD §8.3; cost TUNING
	"lichs_phylactery": {"name": "Lich's Phylactery", "icon": "relic_lichs_phylactery", "cost": 70,
		"desc": "Once per wave your first unit to fall revives at 40%, -20% unit HP", "effects": {"revive_first": 0.4, "hp": -0.2}},  # GDD §8.3; cost TUNING
	"black_banner": {"name": "Black Banner", "icon": "relic_black_banner", "cost": 40,
		"desc": "The Soul meter starts each wave half full", "effects": {"soul_start": 0.5}},  # GDD §8.3; cost TUNING
}

## Relic ids in shop order.
const ORDER: Array[String] = ["bone_abacus", "hollow_crown", "war_drum", "bone_flute", "deathlords_seal", "grave_lantern",
	"lichs_phylactery", "black_banner"]  # GDD §8.3

## Relic slots without the Ossuary (GDD §8.3 "1 slot").
const BASE_SLOTS: int = 1  # GDD §8.3
## Most relic slots with every Relic Altar level (GDD §8.3 "up to 3 with upgrades").
const MAX_SLOTS: int = 3  # GDD §8.3
