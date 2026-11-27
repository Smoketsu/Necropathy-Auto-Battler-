## UnitData: the undead unit classes (GDD §3). One row per class; the battle
## sim builds a BattleUnit from a row (EnemyData rows use the SAME keys, so
## both armies are one unit type with a `side`). Adding a class is a row here
## plus, if it has a new Rite, one file in scripts/combat/rites/ (see
## CLAUDE.md "Extension points"). Data only, no logic.
##
## Row keys (shared with EnemyData.KINDS; every key documented here):
##   name     — display name (String).
##   sprite   — SpriteData key of the still (its "_walk" strip is found by SpriteBank).
##   role     — "frontline" | "skirmisher" | "ranged" | "caster" | "support" | "siege"
##              (GDD §3.2); read by class preferences ("prefers") and formations.
##   kinship  — GDD §4.1 kinship id (SynergyData.KINSHIPS key: "bone", "spirit", "clergy", ...).
##   tier     — shop tier 1..5 (GDD §3.1); unused until M2.
##   hp       — max HP at level 1, 1 star (HP).
##   damage   — damage per hit (HP); a blast deals it to everyone in "splash".
##   interval — seconds between basic actions (attack, heal or ward). Range 0.25-10.
##   range    — reach in Necropathy tiles (1 = melee; px = (range - 1) * TILE_PX + MELEE_REACH_PX, edge to edge).
##   speed    — move speed (px/s). Range 0-200.
##   radius   — body radius (px) for body-blocking and hit tests. Range 6-40.
##   mass     — push weight against other bodies (1 = a footman). Range 0.2-10.
##   armour   — fraction of incoming damage ignored (0..CombatData.ARMOUR_CAP).
##   attack   — basic attack: "melee" (instant hit + lunge), "shot" (homing
##              projectile, single target), "blast" (projectile that explodes, area).
##   shot     — SpriteData key of the projectile ("shot" / "blast" only).
##   shot_speed — projectile speed (px/s; "shot" / "blast" only). Range 100-1200.
##   splash   — blast radius in tiles ("blast" only).
##   heal     — optional: HP healed per action on the most wounded ally in reach
##              (a healer heals instead of attacking when someone needs it).
##   ward     — optional: barrier HP raised per action on the most threatened
##              ally in reach (absorbed before HP; the stronger barrier wins, no stacking).
##   crit     — optional: extra crit chance added to CombatData.BASE_CRIT (0..1).
##   prefers  — optional: role -> targeting bonus 0..1 (GDD §5.1 "class preferences").
##   undead_mult — optional: damage multiplier against undead targets (enemy rows: Purifier).
##   rite     — optional: Rite id = file scripts/combat/rites/<id>.gd ("" = none).
##   rite_args — optional: that Rite's own numbers (Dictionary; keys documented in the rite file).
##   sound    — optional: Sfx id played when the basic attack fires (SoundData.SOUNDS).
##   hit_status — optional: [status id, seconds, power 0..1] applied by every
##              damaging basic hit (not DoTs) through CombatResolver (Frost Wraith chill).
##   unlock   — optional (undead rows): absent = open from the start; {"wave": N}
##              = opens when the run's best wave reaches N (GDD §3.1; read by the
##              run layer's shop, never by the sim); {"boss": id} = opens once that
##              boss kind was ever beaten; {"kills": {"class": id, "n": N}} = opens once
##              that class has killed N foes in total (MetaState.kills); all read by Unlocks (the one reader).
##   tint     — optional (enemy rows): Color multiplied into the sprite (view only).
##   trait    — optional (enemy rows): EnemyTrait id = scripts/enemies/traits/<id>.gd
##              (a passive: auras, frontal shields, a lash). Its numbers in "trait_args".
##   trait_args — optional: that trait's numbers (keys documented in the trait file).
##   kit      — optional (miniboss / boss rows): BossKit id = scripts/enemies/bosses/<id>.gd.
##   kit_args — optional: that kit's numbers (keys documented in the kit file;
##              "phases": HP fractions where its phases start, e.g. [0.66, 0.33]).
class_name UnitData
extends RefCounted

## Class id -> row (keys above).
const UNITS: Dictionary = {
	"warrior": {
		"name": "Skeleton Warrior", "sprite": "summons/warrior", "role": "frontline", "kinship": "bone", "tier": 1,
		"hp": 60.0,  # GDD §3.4
		"damage": 10.0,  # GDD §3.4
		"interval": 1.2,  # GDD §3.4
		"range": 1.0,  # GDD §3.4
		"speed": 85.0,  # TUNING (not in GDD) Necropathy warrior move_speed
		"radius": 10.0,  # TUNING (not in GDD) Necropathy warrior radius
		"mass": 2.0,  # TUNING (not in GDD)
		"armour": 0.1,  # TUNING (not in GDD)
		"attack": "melee",
		"rite": "shield_bash",
		"rite_args": {"damage_mult": 2.0, "stun_s": 1.0},  # TUNING (not in GDD)
		"sound": "enemy_hit",
	},
	"archer": {
		"name": "Skeletal Archer", "sprite": "summons/archer", "role": "ranged", "kinship": "bone", "tier": 1,
		"hp": 30.0,  # GDD §3.4
		"damage": 8.0,  # GDD §3.4
		"interval": 1.6,  # GDD §3.4
		"range": 4.0,  # GDD §3.4
		"speed": 95.0,  # TUNING (not in GDD) Necropathy archer move_speed
		"radius": 9.0,  # TUNING (not in GDD)
		"mass": 0.8,  # TUNING (not in GDD)
		"armour": 0.0,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/arrow",
		"shot_speed": 420.0,  # TUNING (not in GDD)
		"crit": 0.05,  # TUNING (not in GDD)
		"prefers": {"caster": 0.6, "support": 0.6, "ranged": 0.3},  # GDD §5.1 "Archers prefer enemy casters"
		"rite": "volley",
		"rite_args": {"arrows": 3, "damage_mult": 1.0},  # TUNING (not in GDD)
		"sound": "spear_cast",
	},
	"mage": {
		"name": "Undead Mage", "sprite": "summons/mage", "role": "caster", "kinship": "spirit", "tier": 2,
		"hp": 35.0,  # GDD §3.4
		"damage": 14.0,  # GDD §3.4 "14 (area)"
		"interval": 2.5,  # GDD §3.4
		"range": 3.0,  # GDD §3.4
		"speed": 82.0,  # TUNING (not in GDD) Necropathy mage move_speed
		"radius": 10.0,  # TUNING (not in GDD)
		"mass": 0.8,  # TUNING (not in GDD)
		"armour": 0.0,  # TUNING (not in GDD)
		"attack": "blast", "shot": "projectiles/mage_orb",
		"shot_speed": 300.0,  # TUNING (not in GDD)
		"splash": 1.2,  # TUNING (not in GDD) ~38 px
		"rite": "soul_nova",
		"rite_args": {"radius_tiles": 2.5, "damage_mult": 1.5},  # TUNING (not in GDD)
		"sound": "mage_burst",
	},
	"mender": {
		"name": "Grave Mender", "sprite": "summons/mender", "role": "support", "kinship": "clergy", "tier": 2,
		"hp": 40.0,  # GDD §3.4
		"damage": 3.0,  # GDD §3.4 "3 (heals 8)"
		"heal": 8.0,  # GDD §3.4 "heals 8"
		"interval": 2.0,  # GDD §3.4
		"range": 3.0,  # GDD §3.4
		"speed": 90.0,  # TUNING (not in GDD) Necropathy priest move_speed
		"radius": 10.0,  # TUNING (not in GDD)
		"mass": 0.8,  # TUNING (not in GDD)
		"armour": 0.0,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/priest_bolt",
		"shot_speed": 360.0,  # TUNING (not in GDD)
		"rite": "mass_mend",
		"rite_args": {"heal": 12.0, "radius_tiles": 4.0},  # TUNING (not in GDD)
		"sound": "priest_ward",
	},
	"warder": {
		"name": "Crypt Warder", "sprite": "summons/warder", "role": "support", "kinship": "clergy", "tier": 2,
		"hp": 45.0,  # TUNING (not in GDD) Mender budget, sturdier
		"damage": 2.0,  # TUNING (not in GDD)
		"ward": 14.0,  # TUNING (not in GDD) barrier HP per ward
		"interval": 2.5,  # TUNING (not in GDD)
		"range": 3.0,  # TUNING (not in GDD)
		"speed": 90.0,  # TUNING (not in GDD) Necropathy priest move_speed
		"radius": 10.0,  # TUNING (not in GDD)
		"mass": 0.9,  # TUNING (not in GDD)
		"armour": 0.05,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/priest_bolt",
		"shot_speed": 360.0,  # TUNING (not in GDD)
		"rite": "bulwark",
		"rite_args": {"barrier": 18.0, "radius_tiles": 3.0},  # TUNING (not in GDD)
		"sound": "priest_ward",
	},
	# ------------------------------------------------ The seven newer base classes (Act I content)
	# Tier 1 budget ~ Warrior / Archer; tier 2 ~ x1.6; tier 3 ~ x2.5 (GDD §3.4).
	# Necropathy Bone Hounds: cheap, fast pack beasts; Pack Hunt (a shared prey).
	"bone_hound": {
		"name": "Bone Hound", "sprite": "summons/bone_hound", "role": "skirmisher", "kinship": "bone", "tier": 1,
		"unlock": {"wave": 15},  # GDD §3.1 "Hound at wave 15"
		"hp": 40.0,  # TUNING (not in GDD) tier 1, lighter than a Warrior
		"damage": 6.0,  # TUNING (not in GDD)
		"interval": 0.75,  # TUNING (not in GDD) fast bites (~8 dps like the Warrior)
		"range": 1.0, "speed": 130.0, "radius": 8.0, "mass": 0.7, "armour": 0.0,  # TUNING (not in GDD) Necropathy hound speed
		"attack": "melee",
		"prefers": {"ranged": 0.4, "caster": 0.4, "support": 0.3},  # TUNING (not in GDD) it runs down the back line
		"rite": "pack_hunt",
		"rite_args": {"radius_tiles": 6.0, "frenzy_s": 4.0, "bite_mult": 1.5},  # TUNING (not in GDD)
		"sound": "enemy_hit",
	},
	# Necropathy Grave Rogue: dash strike, bleed; prefers the back line.
	"rogue": {
		"name": "Grave Rogue", "sprite": "summons/rogue", "role": "skirmisher", "kinship": "champions", "tier": 2,
		"unlock": {"wave": 20},  # GDD §3.1 "Rogue at wave 20"
		"hp": 60.0,  # TUNING (not in GDD)
		"damage": 13.0,  # TUNING (not in GDD)
		"interval": 1.0,  # TUNING (not in GDD)
		"range": 1.0, "speed": 120.0, "radius": 9.0, "mass": 0.9, "armour": 0.05,  # TUNING (not in GDD)
		"attack": "melee", "crit": 0.12,  # TUNING (not in GDD)
		"prefers": {"caster": 0.7, "support": 0.7, "ranged": 0.5},  # GDD §5.1 "Rogues prefer the back line"
		"rite": "dash_strike",
		"rite_args": {"range_tiles": 7.0, "damage_mult": 2.0, "bleed_dps": 5.0, "bleed_s": 4.0},  # TUNING (not in GDD)
		"sound": "enemy_hit",
	},
	# Necropathy Corpse Abomination: a heavy blocker; stomp staggers.
	"abomination": {
		"name": "Corpse Abomination", "sprite": "summons/abomination", "role": "frontline", "kinship": "flesh", "tier": 3,
		"unlock": {"wave": 5},  # TUNING (not in GDD) DECISIONS C3: after the first miniboss
		"hp": 190.0,  # TUNING (not in GDD) tier 3 tank
		"damage": 16.0,  # TUNING (not in GDD)
		"interval": 1.5,  # TUNING (not in GDD)
		"range": 1.0, "speed": 60.0, "radius": 15.0, "mass": 5.0, "armour": 0.15,  # TUNING (not in GDD)
		"attack": "melee",
		"rite": "stomp",
		"rite_args": {"radius_tiles": 2.0, "damage_mult": 1.5, "stagger_s": 2.5},  # TUNING (not in GDD)
		"sound": "enemy_hit",
	},
	# Necropathy Crypt Gargoyle: airborne swoop onto the back line.
	"gargoyle": {
		"name": "Crypt Gargoyle", "sprite": "summons/gargoyle", "role": "skirmisher", "kinship": "constructs", "tier": 3,
		"unlock": {"wave": 10},  # TUNING (not in GDD) DECISIONS C3: after Sir Alaric
		"hp": 130.0,  # TUNING (not in GDD)
		"damage": 17.0,  # TUNING (not in GDD)
		"interval": 1.2,  # TUNING (not in GDD)
		"range": 1.0, "speed": 100.0, "radius": 12.0, "mass": 2.0, "armour": 0.25,  # TUNING (not in GDD) stone hide
		"attack": "melee",
		"prefers": {"caster": 0.5, "support": 0.5, "ranged": 0.4},  # TUNING (not in GDD)
		"rite": "swoop",
		"rite_args": {"radius_tiles": 1.5, "damage_mult": 2.0, "stun_s": 0.6, "swooped_s": 4.0},  # TUNING (not in GDD)
		"sound": "enemy_hit",
	},
	# Necropathy Frost Wraith: chill on every bolt, Deep Freeze.
	"frost_wraith": {
		"name": "Frost Wraith", "sprite": "summons/frost_wraith", "role": "caster", "kinship": "spirit", "tier": 3,
		"unlock": {"wave": 17},  # TUNING (not in GDD) DECISIONS C3
		"hp": 80.0,  # TUNING (not in GDD)
		"damage": 14.0,  # TUNING (not in GDD)
		"interval": 1.5,  # TUNING (not in GDD)
		"range": 3.5, "speed": 80.0, "radius": 10.0, "mass": 0.8, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/frost_bolt", "shot_speed": 320.0,  # TUNING (not in GDD)
		"hit_status": ["chill", 2.0, 1.0],  # TUNING (not in GDD) Necropathy chill on hit
		"rite": "deep_freeze",
		"rite_args": {"radius_tiles": 2.0, "damage_mult": 1.5, "chill_s": 3.0, "freeze_s": 2.0},  # TUNING (not in GDD)
		"sound": "mage_burst",
	},
	# Necropathy Banshee: a floating support caster; Dirge weakens.
	"banshee": {
		"name": "Banshee", "sprite": "summons/banshee", "role": "caster", "kinship": "spirit", "tier": 3,
		"unlock": {"wave": 23},  # TUNING (not in GDD) DECISIONS C3
		"hp": 85.0,  # TUNING (not in GDD)
		"damage": 11.0,  # TUNING (not in GDD)
		"interval": 1.4,  # TUNING (not in GDD)
		"range": 3.0, "speed": 85.0, "radius": 10.0, "mass": 0.8, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/shadow_bolt", "shot_speed": 320.0,  # TUNING (not in GDD)
		"rite": "dirge",
		"rite_args": {"radius_tiles": 3.0, "telegraph_s": 0.5, "damage_mult": 1.0, "weaken_s": 5.0, "weaken_power": 1.0},  # TUNING (not in GDD)
		"sound": "spear_cast",
	},
	# Necropathy Corpse Catapult: holds its ground; Bone Barrage (a led, arcing boulder).
	"corpse_catapult": {
		"name": "Corpse Catapult", "sprite": "summons/corpse_catapult", "role": "siege", "kinship": "flesh", "tier": 3,
		"unlock": {"wave": 27},  # TUNING (not in GDD) DECISIONS C3
		"hp": 100.0,  # TUNING (not in GDD)
		"damage": 22.0,  # TUNING (not in GDD) a slow, heavy area hit
		"interval": 3.0,  # TUNING (not in GDD)
		"range": 6.0, "speed": 45.0, "radius": 13.0, "mass": 3.0, "armour": 0.1,  # TUNING (not in GDD)
		"attack": "blast", "shot": "projectiles/corpse_boulder", "shot_speed": 220.0, "splash": 1.0,  # TUNING (not in GDD)
		"rite": "bone_barrage",
		"rite_args": {"radius_tiles": 1.6, "damage_mult": 2.2, "flight_s": 1.1},  # TUNING (not in GDD)
		"sound": "mage_burst",
	},
	# ------------------------------------------------ Act-unlocked classes (GDD §3.1, §7.3; Acts II-III and Act I's bosses)
	# Necropathy Powder Wraith: skeletons with lit kegs that march into a pack, burst and reform.
	"powder_wraith": {
		"name": "Powder Wraith", "sprite": "summons/powder_wraith", "role": "siege", "kinship": "bone", "tier": 1,  # GDD §3.1 / §3.2 / §4.1
		"unlock": {"boss": "vandermere"},  # GDD §3.1 "Powder Wraith by beating Vandermere"
		"hp": 50.0,  # TUNING (not in GDD) tier 1, a skeleton (Necropathy 60 vs the Warrior's 90)
		"damage": 7.0,  # TUNING (not in GDD) a short blade between kegs
		"interval": 1.1,  # TUNING (not in GDD) Necropathy attack_interval
		"range": 1.0, "speed": 96.0, "radius": 10.0, "mass": 1.0, "armour": 0.05,  # TUNING (not in GDD) Necropathy move_speed / radius
		"attack": "melee",
		"rite": "keg_burst",
		"rite_args": {"range_tiles": 6.0, "r_tiles": 1.6, "damage_mult": 3.5},  # TUNING (not in GDD)
		"sound": "enemy_hit",
	},
	# Necropathy Blood Spawn: fast vampire brawlers that heal themselves with every blow.
	"blood_spawn": {
		"name": "Blood Spawn", "sprite": "summons/blood_spawn", "role": "skirmisher", "kinship": "flesh", "tier": 2,  # GDD §3.1 / §3.2 / §4.1
		"unlock": {"boss": "carmilla"},  # GDD §3.1 "Blood Spawn by beating Carmilla"
		"hp": 85.0,  # TUNING (not in GDD) tier 2 (x1.6 a Warrior's budget), a brawler living on its bites
		"damage": 10.0,  # TUNING (not in GDD) a claw rake
		"interval": 0.75,  # TUNING (not in GDD) Necropathy 0.75 s, fast
		"range": 1.0, "speed": 104.0, "radius": 10.0, "mass": 1.0, "armour": 0.05,  # TUNING (not in GDD) Necropathy move_speed 104
		"attack": "melee",
		"rite": "bloodthirst",
		"rite_args": {"damage_mult": 2.5, "drink": 0.6},  # TUNING (not in GDD)
		"sound": "enemy_hit",
	},
	# Necropathy Bone Golem: a slow fortress of bone that holds its ground and slams.
	"bone_golem": {
		"name": "Bone Golem", "sprite": "summons/bone_golem", "role": "frontline", "kinship": "bone", "tier": 4,  # GDD §3.1 / §3.2 / §4.1
		"unlock": {"kills": {"class": "warrior", "n": 10000}},  # GDD §3.1 "Bone Golem by Warriors killing 10,000 foes in total"
		"hp": 420.0,  # TUNING (not in GDD) tier 4 (~x4 a Warrior's budget); Necropathy 420, the biggest body
		"damage": 34.0,  # TUNING (not in GDD) Necropathy 32, a slow two-handed slam
		"interval": 2.2,  # TUNING (not in GDD) Necropathy 2.2 s
		"range": 1.4, "speed": 50.0, "radius": 18.0, "mass": 8.0, "armour": 0.25,  # TUNING (not in GDD) Necropathy long arms, very slow, radius 18
		"attack": "melee",
		"rite": "bone_bulwark",
		"rite_args": {"r_tiles": 2.2, "damage_mult": 1.5, "stun_s": 0.8, "barrier_frac": 0.25},  # TUNING (not in GDD)
		"sound": "enemy_hit",
	},
	# Necropathy Fallen Seraph: dives onto packed foes and leaves a ring of cutting feathers.
	"fallen_seraph": {
		"name": "Fallen Seraph", "sprite": "summons/fallen_seraph", "role": "caster", "kinship": "clergy", "tier": 5,  # GDD §3.1 / §3.2 / §4.1
		"unlock": {"boss": "seraphine"},  # GDD §3.1 "Each by the same boss as in Necropathy" (Necropathy UnlockData: Seraphine)
		"hp": 220.0,  # TUNING (not in GDD) tier 5 (~x6.5 a tier-1 budget, split toward damage: she dives in)
		"damage": 30.0,  # TUNING (not in GDD) a feather blade
		"interval": 1.6,  # TUNING (not in GDD) Necropathy 1.6 s
		"range": 4.5, "speed": 90.0, "radius": 11.0, "mass": 1.2, "armour": 0.1,  # TUNING (not in GDD) Necropathy 140 px reach, 90 px/s
		"attack": "shot", "shot": "projectiles/seraph_feather",
		"shot_speed": 380.0,  # TUNING (not in GDD) Necropathy projectile_speed
		"prefers": {"caster": 0.3, "support": 0.3},  # TUNING (not in GDD)
		"rite": "seraph_dive",
		"rite_args": {"range_tiles": 8.0, "r_tiles": 2.0, "damage_mult": 2.5, "bleed_mult": 0.5, "bleed_s": 4.0},  # TUNING (not in GDD)
		"sound": "spear_cast",
	},
	# ------------------------------------------------ Act-unlocked classes (GDD §3.1 tier 4 ~ x1.6 tier 3)
	# Necropathy Fallen Hero (Act VIII finale class): a raised Super who slams into packs.
	"fallen_hero": {
		"name": "Fallen Hero", "sprite": "summons/fallen_hero", "role": "skirmisher", "kinship": "champions", "tier": 4,  # GDD §3.1, §3.2, §4.1
		"unlock": {"boss": "paragon"},  # GDD §3.1 "Each by the same boss as in Necropathy" (Paragon)
		"hp": 210.0,  # TUNING (not in GDD) tier 4 (Gargoyle 130 x1.6)
		"damage": 26.0,  # TUNING (not in GDD) (Gargoyle 17 x1.5)
		"interval": 1.1,  # TUNING (not in GDD)
		"range": 1.0, "speed": 100.0, "radius": 12.0, "mass": 3.0, "armour": 0.2,  # TUNING (not in GDD)
		"attack": "melee",
		"prefers": {"caster": 0.3, "support": 0.3, "ranged": 0.3},  # TUNING (not in GDD) flies at the back line
		"rite": "hero_slam",
		"rite_args": {"range_tiles": 8.0, "radius_tiles": 1.8, "damage_mult": 2.2, "stun_s": 0.4},  # TUNING (not in GDD) Necropathy slam_radius / slam_damage
		"sound": "enemy_hit",
	},
	# Necropathy Bound Oni (Act V finale class): a chained oni brute; the kanabo stuns.
	"bound_oni": {
		"name": "Bound Oni", "sprite": "summons/bound_oni", "role": "frontline", "kinship": "bound", "tier": 4,  # GDD §3.1, §3.2, §4.1
		"unlock": {"boss": "amaterasu"},  # GDD §3.1 "Each by the same boss as in Necropathy" (Amaterasu)
		"hp": 320.0,  # TUNING (not in GDD) tier 4 tank (Abomination 190 x1.7)
		"damage": 24.0,  # TUNING (not in GDD) (Abomination 16 x1.5)
		"interval": 1.6,  # TUNING (not in GDD)
		"range": 1.0, "speed": 58.0, "radius": 15.0, "mass": 6.0, "armour": 0.25,  # TUNING (not in GDD)
		"attack": "melee",
		"rite": "kanabo",
		"rite_args": {"radius_tiles": 1.4, "telegraph_s": 0.5, "damage_mult": 2.0, "stun_s": 1.2},  # TUNING (not in GDD) Necropathy smash_radius / smash_stun_duration
		"sound": "enemy_hit",
	},
	# Necropathy Draugr Thane (Act VI finale class): an undead jarl that holds the front; its frost-axe chills.
	"draugr_thane": {
		"name": "Draugr Thane", "sprite": "summons/draugr_thane", "role": "frontline", "kinship": "champions", "tier": 4,  # GDD §3.1, §3.2, §4.1
		"unlock": {"boss": "odin"},  # GDD §3.1 "Each by the same boss as in Necropathy" (Necropathy UnlockData: Odin and Fenrir)
		"hp": 300.0,  # TUNING (not in GDD) tier 4 heavy (Necropathy 230 vs the Bound Oni's 240 -> ours 320)
		"damage": 22.0,  # TUNING (not in GDD) (Necropathy 16, the Abomination's)
		"interval": 1.5,  # TUNING (not in GDD) Necropathy attack_interval 1.5 s
		"range": 1.1, "speed": 62.0, "radius": 14.0, "mass": 7.0, "armour": 0.25,  # TUNING (not in GDD) Necropathy move_speed 62, radius 14, block_mass 7
		"attack": "melee",
		"hit_status": ["chill", 1.6, 0.5],  # TUNING (not in GDD) Necropathy axe_slow 0.3 for 1.6 s on every blow
		"rite": "frost_cleave",
		"rite_args": {"r_tiles": 1.8, "half_deg": 60.0, "telegraph_s": 0.45, "damage_mult": 1.8, "chill_s": 2.2, "freeze_s": 0.0},  # TUNING (not in GDD) Necropathy cleave_radius 50 px, cleave_windup 0.45, cleave_slow_duration 2.2
		"sound": "enemy_hit",
	},
	# Necropathy Ushabti Sentinel (Act VII finale class): a stone servant that holds the line and rises from its rubble.
	"ushabti_sentinel": {
		"name": "Ushabti Sentinel", "sprite": "summons/ushabti_sentinel", "role": "frontline", "kinship": "constructs", "tier": 4,  # GDD §3.1, §3.2, §4.1
		"unlock": {"boss": "osiris"},  # GDD §3.1 "Each by the same boss as in Necropathy" (Necropathy UnlockData: Osiris and Ammit)
		"hp": 240.0,  # TUNING (not in GDD) tier 4 blocker with a second life (Necropathy 110, the Warrior's 60 x1.8)
		"damage": 18.0,  # TUNING (not in GDD) a stone fist (Necropathy 12)
		"interval": 1.3,  # TUNING (not in GDD) Necropathy attack_interval 1.3 s
		"range": 1.0, "speed": 60.0, "radius": 11.0, "mass": 5.0, "armour": 0.3,  # TUNING (not in GDD) Necropathy move_speed 70, radius 11, block_mass 5; stone
		"attack": "melee",
		"rite": "stone_reform",
		"rite_args": {"reassemble_hp": 0.5, "r_tiles": 1.6, "damage_mult": 1.5, "stun_s": 0.5},  # GDD §3.1 "reassembles once" at half health (Necropathy reassemble_hp 0.5); shockwave TUNING (Necropathy reform_radius 50 px)
	},
	# ------------------------------------------------ Act-unlocked classes of Acts VIII-IX (GDD §3.1, §7.3; DECISIONS A8-2, A9-2)
	# Necropathy Myrmidon Shade (Act VIII finale class): undead hoplites that lock shields and spear through.
	"myrmidon_shade": {
		"name": "Myrmidon Shade", "sprite": "summons/myrmidon_shade", "role": "frontline", "kinship": "champions", "tier": 3,  # GDD §3.1, §3.2, §4.1
		"unlock": {"boss": "hades"},  # GDD §3.1 "Myrmidon (Hades)"
		"hp": 150.0,  # TUNING (not in GDD) tier 3 frontline (Abomination 190, Gargoyle 130): bronze and a big shield
		"damage": 13.0,  # TUNING (not in GDD) a spear thrust
		"interval": 1.25,  # TUNING (not in GDD) Necropathy attack_interval 1.25
		"range": 1.4, "speed": 80.0, "radius": 10.0, "mass": 2.5, "armour": 0.2,  # TUNING (not in GDD) the spear outreaches a sword; Necropathy move_speed 80
		"attack": "melee",
		"rite": "phalanx_thrust",
		"rite_args": {"damage_mult": 1.8, "pierce_n": 1, "pierce_tiles": 1.2, "pierce_frac": 0.6, "grip_s": 0.0, "wall_tiles": 2.0, "wall_s": 2.5},  # TUNING (not in GDD) Necropathy pierce_fraction 0.6, wall_size 3
		"sound": "enemy_hit",
	},
	# Necropathy Succubus (Act IX class, Lilith): a bound succubus behind the ring; her kiss turns a foe.
	"succubus": {
		"name": "Succubus", "sprite": "summons/bound_succubus", "role": "support", "kinship": "bound", "tier": 4,  # GDD §3.1, §3.2, §4.1
		"unlock": {"boss": "lilith"},  # GDD §3.1 "Each by the same boss as in Necropathy" (Lilith)
		"hp": 130.0,  # TUNING (not in GDD) tier 4 support, frail (Banshee 85 x1.5)
		"damage": 18.0,  # TUNING (not in GDD) a kiss bolt (Banshee 11 x1.6)
		"interval": 1.6,  # TUNING (not in GDD) Necropathy attack_interval 1.6
		"range": 4.0, "speed": 96.0, "radius": 10.0, "mass": 0.8, "armour": 0.0,  # TUNING (not in GDD) Necropathy 160 px reach, a flier
		"attack": "shot", "shot": "projectiles/shadow_bolt", "shot_speed": 280.0,  # TUNING (not in GDD) Necropathy projectile_speed 280
		"rite": "allure",
		"rite_args": {"range_tiles": 4.5, "telegraph_s": 0.6, "charm_s": 3.0, "charm_targets": 1, "spread_tiles": 2.0},  # TUNING (not in GDD) Necropathy charm_windup 0.6, charm_duration 3
		"sound": "spear_cast",
	},
	# Necropathy Archfiend (Act IX finale class, the Morning Star): a winged heavy demon whose cleaver sweeps ranks aside.
	"archfiend": {
		"name": "Archfiend", "sprite": "summons/archfiend", "role": "frontline", "kinship": "bound", "tier": 5,  # GDD §3.1, §3.2, §4.1
		"unlock": {"boss": "morning_star"},  # GDD §3.1 "Each by the same boss as in Necropathy" (the Morning Star)
		"hp": 500.0,  # TUNING (not in GDD) tier 5 heavy (Bone Golem t4 420 x1.2)
		"damage": 38.0,  # TUNING (not in GDD) a cleaver blow (Bone Golem 34)
		"interval": 1.6,  # TUNING (not in GDD) Necropathy attack_interval 1.6
		"range": 1.3, "speed": 70.0, "radius": 15.0, "mass": 7.0, "armour": 0.25,  # TUNING (not in GDD) Necropathy long cleaver, 70 px/s, radius 15
		"attack": "melee",
		"rite": "hellfire_cleave",
		"rite_args": {"r_tiles": 1.8, "arc_deg": 70.0, "telegraph_s": 0.4, "damage_mult": 1.8, "weaken_s": 0.0},  # TUNING (not in GDD) Necropathy cleave_radius 46 px, cleave_arc 70, windup 0.4
		"sound": "enemy_hit",
	},
	# Necropathy Bound Ophan (Act X finale class): a wheel of bone and eyes that circles the ring, then rolls through the densest pack.
	"bound_ophan": {
		"name": "Bound Ophan", "sprite": "summons/bound_ophan", "role": "skirmisher", "kinship": "spirit", "tier": 5,  # GDD §3.1, §3.2, §4.1
		"unlock": {"boss": "host_voice"},  # GDD §3.1 "Each by the same boss as in Necropathy" (the Voice)
		"hp": 230.0,  # TUNING (not in GDD) tier 5 (Fallen Seraph 220): a bone wheel that rolls into the pack
		"damage": 24.0,  # TUNING (not in GDD) a rim blow (Necropathy 10 vs a Warrior's 8, x tier budget)
		"interval": 1.1,  # TUNING (not in GDD) Necropathy 1.1 s
		"range": 1.0, "speed": 100.0, "radius": 12.0, "mass": 4.0, "armour": 0.2,  # TUNING (not in GDD) Necropathy: a wheel rolls fast
		"attack": "melee",
		"rite": "orbit_roll",
		"rite_args": {"range_tiles": 8.0, "pack_r_tiles": 1.6, "orbit_s": 0.6, "roll_s": 0.5, "roll_past_px": 48.0,
			"roll_w_px": 8.0, "damage_mult": 2.0, "stun_s": 0.3, "roll_back": 0},  # TUNING (not in GDD) Necropathy roll_orbit 0.8 s, roll_damage 22 (x2.2 a rim blow)
		"sound": "enemy_hit",
	},
	# ------------------------------------------------ Act-unlocked classes of Acts XI-XII (GDD §3.1, §7.3; DECISIONS A11-2, A12-2)
	# Necropathy Spawn of the Deep (Act XI finale class, Vhal'Neth): tentacled spawn that seize foes and hold them fast.
	"spawn_of_the_deep": {
		"name": "Spawn of the Deep", "sprite": "summons/spawn_of_the_deep", "role": "frontline", "kinship": "flesh", "tier": 4,  # GDD §3.1, §3.2, §4.1
		"unlock": {"boss": "vhalneth"},  # GDD §3.1 "Each by the same boss as in Necropathy" (Vhal'Neth)
		"hp": 300.0,  # TUNING (not in GDD) tier 4 heavy (Necropathy 210 vs the Abomination's 260; Bound Oni 320)
		"damage": 18.0,  # TUNING (not in GDD) a tentacle lash (Necropathy 14)
		"interval": 1.4,  # TUNING (not in GDD) Necropathy attack_interval 1.4 s
		"range": 1.1, "speed": 66.0, "radius": 15.0, "mass": 6.0, "armour": 0.2,  # TUNING (not in GDD) Necropathy move_speed 66, radius 15, block_mass 6
		"attack": "melee",
		"rite": "grasp",
		"rite_args": {"grasp_n": 1, "reach_tiles": 1.6, "hold_s": 2.0, "damage_mult": 1.5, "sweep_tiles": 0.0, "sweep_mult": 2.0, "stagger_s": 1.5},  # TUNING (not in GDD) Necropathy grasp (one foe held)
		"sound": "enemy_hit",
	},
	# Necropathy Grave Drone (Act XII class, the Motherboard): skull drones hovering over the army, firing bone darts.
	"grave_drone": {
		"name": "Grave Drone", "sprite": "summons/grave_drone", "role": "ranged", "kinship": "constructs", "tier": 3,  # GDD §3.1, §3.2, §4.1
		"unlock": {"boss": "motherboard"},  # GDD §3.1 "Drone (Motherboard)"
		"hp": 70.0,  # TUNING (not in GDD) tier 3, frail (Necropathy 30 = an archer's)
		"damage": 11.0,  # TUNING (not in GDD) a bone dart (Necropathy 6 vs the archer's 8)
		"interval": 1.1,  # TUNING (not in GDD) Necropathy attack_interval 1.2 s
		"range": 4.5, "speed": 100.0, "radius": 8.0, "mass": 0.6, "armour": 0.0,  # TUNING (not in GDD) Necropathy 190 px reach, 100 px/s, radius 7
		"attack": "shot", "shot": "projectiles/scrap_bolt", "shot_speed": 460.0,  # TUNING (not in GDD) Necropathy projectile_speed 460
		"rite": "volley",
		"rite_args": {"arrows": 3, "damage_mult": 1.2},  # TUNING (not in GDD) a fan of darts at three foes
		"sound": "spear_cast",
	},
	# Necropathy Iron Revenant (Act XII finale class, Deus Ex Machina): an undead war-frame; arcing shells, missile salvos.
	"iron_revenant": {
		"name": "Iron Revenant", "sprite": "summons/iron_revenant", "role": "ranged", "kinship": "constructs", "tier": 5,  # GDD §3.1, §3.2, §4.1
		"unlock": {"boss": "deus_ex_machina"},  # GDD §3.1 "Each by the same boss as in Necropathy" (Deus Ex Machina)
		"hp": 380.0,  # TUNING (not in GDD) tier 5 ranged heavy (Archfiend t5 500: a frame, not a wall)
		"damage": 30.0,  # TUNING (not in GDD) a cannon shell
		"interval": 1.8,  # TUNING (not in GDD)
		"range": 5.0, "speed": 55.0, "radius": 15.0, "mass": 6.0, "armour": 0.25,  # TUNING (not in GDD) Necropathy radius 15
		"attack": "blast", "shot": "projectiles/iron_shell", "shot_speed": 380.0, "splash": 0.8,  # TUNING (not in GDD) arcing shells
		"rite": "missile_salvo",
		"rite_args": {"missiles": 2, "range_tiles": 6.0, "radius_tiles": 1.0, "damage_mult": 2.0, "flight_s": 0.9},  # TUNING (not in GDD) Necropathy salvo_radius 40 px
		"sound": "mage_burst",
	},
	# ------------------------------------------------ Act-unlocked classes of Acts XIII-XIV (GDD §3.1, §7.3; DECISIONS A13-2, A14-2)
	# Necropathy Ghost Saucer (Act XIII finale class, the Harvester): a raised saucer that hovers over the army, beams and lifts foes.
	"ghost_saucer": {
		"name": "Ghost Saucer", "sprite": "summons/ghost_saucer", "role": "ranged", "kinship": "constructs", "tier": 5,  # GDD §3.1, §3.2, §4.1
		"unlock": {"boss": "concord_harvester"},  # GDD §3.1 "Each by the same boss as in Necropathy" (the Harvester)
		"hp": 200.0,  # TUNING (not in GDD) tier 5 ranged, a hull (Fallen Seraph t5 caster 220)
		"damage": 26.0,  # TUNING (not in GDD) a beam (Fallen Seraph 30)
		"interval": 1.3,  # TUNING (not in GDD) Necropathy attack_interval 1.3
		"range": 4.5, "speed": 96.0, "radius": 10.0, "mass": 1.0, "armour": 0.1,  # TUNING (not in GDD) Necropathy attack_range 170 px, move 96, radius 10
		"attack": "shot", "shot": "projectiles/frost_bolt", "shot_speed": 420.0,  # TUNING (not in GDD) a short cold beam (Necropathy "saucer_beam")
		"rite": "saucer_lift",
		"rite_args": {"range_tiles": 5.3, "telegraph_s": 0.5, "lift_s": 1.5, "lifts": 1, "drop_mult": 2.0, "drop_r_tiles": 1.1},  # TUNING (not in GDD) Necropathy lift_range 170 px, lift_duration 1.2 s, lift_radius 36 px
		"sound": "spear_cast",
	},
	# Necropathy Bonehorn (Act XIV finale class, Old Gravejaw): a skeletal horned charger that tramples through packs.
	"bonehorn": {
		"name": "Bonehorn", "sprite": "summons/bonehorn", "role": "skirmisher", "kinship": "bone", "tier": 4,  # GDD §3.1, §3.2, §4.1
		"unlock": {"boss": "prim_gravejaw"},  # GDD §3.1 "Each by the same boss as in Necropathy" (Old Gravejaw)
		"hp": 230.0,  # TUNING (not in GDD) tier 4 skirmisher (Fallen Hero 210): a bone charger
		"damage": 22.0,  # TUNING (not in GDD) a horn blow (Fallen Hero 26)
		"interval": 1.1,  # TUNING (not in GDD) Necropathy attack_interval 1.1
		"range": 1.0, "speed": 96.0, "radius": 12.0, "mass": 4.0, "armour": 0.15,  # TUNING (not in GDD) Necropathy move 96, radius 12
		"attack": "melee",
		"rite": "trample_charge",
		"rite_args": {"range_tiles": 8.0, "pack_r_tiles": 1.5, "min_foes": 3, "past_tiles": 1.9, "telegraph_s": 0.45, "run_s": 0.6,
			"w_px": 8.0, "damage_mult": 2.0, "stun_s": 0.4, "roar_r_tiles": 0.0, "roar_stun_s": 0.0},  # TUNING (not in GDD) Necropathy charge_range 260 px, charge_past 60 px, windup 0.45, rim 8, min_enemies 3
		"sound": "enemy_hit",
	},
	# Necropathy Ossuary Oak (Act XV finale class, the campaign's): a slow tree of bone that roots in place and lashes every foe around it.
	"ossuary_oak": {
		"name": "Ossuary Oak", "sprite": "summons/ossuary_oak", "role": "frontline", "kinship": "bone", "tier": 5,  # GDD §3.1, §3.2, §4.1
		"unlock": {"boss": "wild_green_mother"},  # GDD §3.1 "Each by the same boss as in Necropathy" (the Green Mother)
		"hp": 320.0,  # Necropathy max_hp 320 (a blocker of bone; Bone Golem 420)
		"damage": 18.0,  # TUNING (not in GDD) a branch blow (Necropathy 14, x tier budget)
		"interval": 1.6,  # Necropathy attack_interval 1.6 s
		"range": 1.3, "speed": 44.0, "radius": 16.0, "mass": 8.0, "armour": 0.3,  # Necropathy move_speed 44 ("slow"), radius 16, block_mass 8; armour TUNING
		"attack": "melee",
		"rite": "root_lash",
		"rite_args": {"r_tiles": 2.0, "trigger": 2, "damage_mult": 1.4, "barrier_frac": 0.15, "root_s": 0.0},  # TUNING (not in GDD) Necropathy lash_radius 70 px, lash_trigger 2, root_mass (here a barrier: it holds)
		"sound": "enemy_hit",
	},
}
