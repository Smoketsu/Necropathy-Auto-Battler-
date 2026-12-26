## BoonData: the boons, picks of 1 from 3 that shape a run (docs/ROADMAP.md;
## DECISIONS K8). A pick comes after every EVERY-th wave, won or lost (the
## miniboss and the stage boss). Boons last for the run and never repeat.
## Data only: Boons (scripts/run/boons.gd) is the one reader.
class_name BoonData
extends RefCounted

## Waves between two picks. Range 1-50.
const EVERY: int = 5  # TUNING (not in GDD)
## Boons offered per pick. Range 2-4.
const CHOICES: int = 3  # TUNING (not in GDD)
## Picks a start past Act I arrives with (part of the start-act kit). Range 0-10.
const KIT_PICKS: int = 4  # TUNING (not in GDD)

## Boon id -> row. Keys (name, icon and desc required; one or more effects):
##   name  — shown name.
##   icon  — icon art key (assets/sprites/icons/<icon>.png).
##   desc  — one-line effect text.
##   for   — which units "stats" reach: {row key ("role", "kinship"): value}; absent = all.
##   line  — "front" (row 1 only) | "behind" (the other rows); absent = everywhere.
##   max_units — "stats" apply only while at most this many units fight (count).
##   stats — {key: value}: "hp" "damage" "rite" (+fraction), "haste" (interval
##           -fraction), "crit" "armour" (+fraction, added): LoadoutModifiers.STAT_AURAS.
##   per_class — {key: value} as "stats", times the different classes fighting.
##   ward  — barrier every matching unit starts a fight with (fraction of max HP, 0-1).
##   fight — {key: value} read inside the fight (BattleSim.boon):
##           "strong"    added to the strong-blow multiplier of the undead (0-1).
##           "leap_stun" seconds a leaper stuns foes round its landing (s, halved on bosses).
##           "burst"     damage a fallen undead deals round it (fraction of its max HP, 0-1).
##           "last_hour" 1 = the Last Hour strengthens only the undead.
##   run   — {key: value} read by the run: "bone" (+Bone a round), "interest" (+most
##           interest a round), "cap" (+Army Cap), "lives" (+lives), "rerolls"
##           (+free rerolls every round).
##   now   — {key: value} paid once at the pick: "bone" (Bone), "sigils" (random sigils),
##           "recruit" (1 = a 2-star of a random open tier-3 class).
const BOONS: Dictionary = {
	"iron_ribs": {"name": "Iron Ribs", "icon": "bone_plating", "desc": "Frontline units have +30% HP",
		"for": {"role": "frontline"}, "stats": {"hp": 0.3}},  # TUNING (not in GDD)
	"wolf_hunger": {"name": "Wolf Hunger", "icon": "blood_scent", "desc": "Skirmishers deal +25% damage",
		"for": {"role": "skirmisher"}, "stats": {"damage": 0.25}},  # TUNING (not in GDD)
	"steady_hands": {"name": "Steady Hands", "icon": "unholy_precision", "desc": "Ranged units attack 18% faster and crit +10%",
		"for": {"role": "ranged"}, "stats": {"haste": 0.18, "crit": 0.1}},  # TUNING (not in GDD)
	"deep_chant": {"name": "Deep Chant", "icon": "forbidden_knowledge", "desc": "Casters deal +15% damage, Rites fill 30% faster",
		"for": {"role": "caster"}, "stats": {"damage": 0.15, "rite": 0.3}},  # TUNING (not in GDD)
	"grave_vigil": {"name": "Grave Vigil", "icon": "dark_benediction", "desc": "Support units have +25% HP, Rites fill 40% faster",
		"for": {"role": "support"}, "stats": {"hp": 0.25, "rite": 0.4}},  # TUNING (not in GDD)
	"heavy_stones": {"name": "Heavy Stones", "icon": "siegecraft", "desc": "Siege units deal +35% damage",
		"for": {"role": "siege"}, "stats": {"damage": 0.35}},  # TUNING (not in GDD)
	"held_line": {"name": "Held Line", "icon": "syn_shieldwall", "desc": "Your front row starts each fight with a barrier of 25% HP",
		"line": "front", "ward": 0.25},  # TUNING (not in GDD)
	"back_ranks": {"name": "Back Ranks", "icon": "relic_war_drum", "desc": "Units behind the front row deal +12% damage",
		"line": "behind", "stats": {"damage": 0.12}},  # TUNING (not in GDD)
	"chosen_few": {"name": "Chosen Few", "icon": "crown_of_horns", "desc": "With 6 units or fewer: +35% HP and damage",
		"max_units": 6, "stats": {"hp": 0.35, "damage": 0.35}},  # TUNING (not in GDD)
	"motley_host": {"name": "Motley Host", "icon": "syn_unholy_host", "desc": "+2% damage for each different class fighting",
		"per_class": {"damage": 0.02}},  # TUNING (not in GDD)
	"cruel_edge": {"name": "Cruel Edge", "icon": "syn_broken_guard", "desc": "Your strong blows deal +25% more",
		"fight": {"strong": 0.25}},  # TUNING (not in GDD)
	"meteoric_dead": {"name": "Meteoric Dead", "icon": "syn_death_from_above", "desc": "Your leapers stun foes round their landing for 1.2 s",
		"fight": {"leap_stun": 1.2}},  # TUNING (not in GDD)
	"volatile_bones": {"name": "Volatile Bones", "icon": "slow_match", "desc": "Your fallen burst for 40% of their max HP",
		"fight": {"burst": 0.4}},  # TUNING (not in GDD)
	"dawn_denied": {"name": "Dawn Denied", "icon": "eclipse", "desc": "The Last Hour strengthens only your dead",
		"fight": {"last_hour": 1.0}},  # TUNING (not in GDD)
	"grave_dividend": {"name": "Grave Dividend", "icon": "bone_reserve", "desc": "+2 Bone every round",
		"run": {"bone": 2}},  # TUNING (not in GDD)
	"usury": {"name": "Usury", "icon": "relic_bone_abacus", "desc": "Interest can pay 3 more Bone a round, +10 Bone now",
		"run": {"interest": 3}, "now": {"bone": 10}},  # TUNING (not in GDD)
	"restless_graves": {"name": "Restless Graves", "icon": "soul_recycling", "desc": "A free reroll every round",
		"run": {"rerolls": 1}},  # TUNING (not in GDD)
	"open_grave": {"name": "Open Grave", "icon": "grave_dominion", "desc": "+1 Army Cap",
		"run": {"cap": 1}},  # TUNING (not in GDD)
	"spare_skull": {"name": "Spare Skull", "icon": "relic_lichs_phylactery", "desc": "+1 life",
		"run": {"lives": 1}},  # TUNING (not in GDD)
	"windfall": {"name": "Windfall", "icon": "trophy_rack", "desc": "+25 Bone now",
		"now": {"bone": 25}},  # TUNING (not in GDD)
	"sigil_cache": {"name": "Sigil Cache", "icon": "relic_slot", "desc": "2 random sigils now",
		"now": {"sigils": 2}},  # TUNING (not in GDD)
	"old_soldier": {"name": "Old Soldier", "icon": "death_knight", "desc": "A 2-star unit of a random tier-3 class now",
		"now": {"recruit": 1}},  # TUNING (not in GDD)
}
