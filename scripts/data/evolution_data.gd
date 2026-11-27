## EvolutionData: the unit evolutions (GDD §3.3, §8.2): a 3-star unit holding
## its paired evolution sigil becomes its Necropathy evolution (pairings from
## Necropathy's summon_evolution_data.gd; numbers simplified from it and from
## Gravewatch's evolution_data.gd). An evolved unit keeps its base class id
## (`kind`) for kinships, Bonds, levels and the pool; the sim builds it from
## the base row with this row's multipliers and overrides (Evolutions.row()).
## A later act's unit evolution is one more row here (+ its sigil in SigilData
## and its art). Data only, no logic.
class_name EvolutionData
extends RefCounted

## Evolution id -> row. Keys:
##   from      — UnitData class id that evolves (must be 3-star).
##   name      — shown name of the evolved unit.
##   sprite    — SpriteData key of the evolved art (assets/sprites/<key>.png + _walk strip).
##   sigil     — SigilData id that triggers it (held by the `from` unit; consumed by the evolution).
##   partner   — optional: a second UnitData class that must be owned at 3 stars;
##               that unit is consumed (Mender + Warder -> the Profane Bishop).
##   mult      — {"hp": x, "damage": x, "heal": x, "ward": x}: multipliers on the
##               base row's numbers (missing = x1). Range 1-3.
##   set       — row keys replaced outright (any UnitData key: radius, armour,
##               crit, ward, rite, ...). Values in that key's units.
##   rite_args — keys merged over the base row's rite_args (that Rite's own numbers).
const EVOLUTIONS: Dictionary = {
	"death_knight": {"from": "warrior", "name": "Death Knight", "sprite": "summons/death_knight", "sigil": "dark_command",
		"mult": {"hp": 1.5, "damage": 1.35},  # Necropathy death_knight mult (max_hp 1.5, damage 1.35)
		"set": {"radius": 12.0, "armour": 0.2},  # TUNING (not in GDD)
		"rite_args": {"damage_mult": 3.0, "stun_s": 1.5}},  # TUNING (not in GDD) Necropathy bash_damage x2
	"gravebow": {"from": "archer", "name": "Gravebow", "sprite": "summons/gravebow", "sigil": "unholy_precision",
		"mult": {"hp": 1.3, "damage": 1.3},  # TUNING (not in GDD)
		"set": {"crit": 0.15},  # TUNING (not in GDD) Necropathy: piercing, cursing arrows -> sharper aim
		"rite_args": {"arrows": 5}},  # TUNING (not in GDD) splitting arrows
	"lich": {"from": "mage", "name": "Lich", "sprite": "summons/lich", "sigil": "forbidden_knowledge",
		"mult": {"hp": 1.4, "damage": 1.3},  # Necropathy lich max_hp 1.4; damage TUNING
		"set": {"splash": 1.6},  # TUNING (not in GDD) Forbidden Knowledge's wider splash
		"rite_args": {"radius_tiles": 3.5, "damage_mult": 2.0}},  # TUNING (not in GDD)
	"bone_colossus": {"from": "abomination", "name": "Bone Colossus", "sprite": "summons/bone_colossus", "sigil": "bone_plating",
		"mult": {"hp": 1.6, "damage": 1.2},  # Necropathy bone_colossus max_hp 1.6; damage TUNING
		"set": {"radius": 19.0, "armour": 0.25},  # Necropathy radius 19; armour TUNING
		"rite_args": {"radius_tiles": 2.6, "damage_mult": 2.0}},  # TUNING (not in GDD) bigger stomp
	"shadow_reaper": {"from": "rogue", "name": "Shadow Reaper", "sprite": "summons/shadow_reaper", "sigil": "bound_souls",
		"mult": {"hp": 1.35, "damage": 1.25},  # Necropathy shadow_reaper mult
		"rite_args": {"damage_mult": 2.6, "bleed_dps": 8.0}},  # TUNING (not in GDD) stacking bleeds
	"cathedral_horror": {"from": "gargoyle", "name": "Cathedral Horror", "sprite": "summons/cathedral_horror", "sigil": "unholy_resilience",
		"mult": {"hp": 1.4, "damage": 1.25},  # Necropathy cathedral_horror mult
		"set": {"armour": 0.25},  # TUNING (not in GDD) stone form
		"rite_args": {"radius_tiles": 2.0, "stun_s": 1.0}},  # TUNING (not in GDD) wider swoop, dive stun
	"winter_revenant": {"from": "frost_wraith", "name": "Winter Revenant", "sprite": "summons/winter_revenant", "sigil": "soul_recycling",
		"mult": {"hp": 1.25, "damage": 1.25},  # Necropathy winter_revenant mult
		"rite_args": {"radius_tiles": 2.7, "freeze_s": 3.0}},  # Necropathy Deep Freeze radius +35%; freeze TUNING
	"hellhound": {"from": "bone_hound", "name": "Hellhound", "sprite": "summons/hellhound", "sigil": "blood_scent",
		"mult": {"hp": 1.35, "damage": 1.3},  # TUNING (not in GDD)
		"set": {"speed": 130.0},  # TUNING (not in GDD) Blood Scent: faster
		"rite_args": {"bite_mult": 2.0}},  # TUNING (not in GDD) burning bites
	"keening_lady": {"from": "banshee", "name": "Keening Lady", "sprite": "summons/keening_lady", "sigil": "mournsong",
		"mult": {"hp": 1.3, "damage": 1.3},  # TUNING (not in GDD)
		"rite_args": {"radius_tiles": 4.0, "weaken_s": 7.0}},  # TUNING (not in GDD) Mournsong: longer, wider Dirge
	"ossuary_engine": {"from": "corpse_catapult", "name": "Ossuary Engine", "sprite": "summons/ossuary_engine", "sigil": "siegecraft",
		"mult": {"hp": 1.3, "damage": 1.35},  # TUNING (not in GDD)
		"rite_args": {"radius_tiles": 2.0, "damage_mult": 3.0}},  # TUNING (not in GDD) three boulders' worth
	"profane_bishop": {"from": "mender", "partner": "warder", "name": "Profane Bishop", "sprite": "summons/bishop", "sigil": "dark_benediction",
		"mult": {"hp": 1.5, "damage": 1.3, "heal": 1.4},  # TUNING (not in GDD)
		"set": {"ward": 20.0},  # TUNING (not in GDD) heals AND wards (the Warder's 14 x 1.4)
		"rite_args": {"heal": 18.0, "radius_tiles": 5.0}},  # TUNING (not in GDD)
	# Part I act-unlocked classes (Necropathy summon_evolution_data.gd pairings).
	"magazine_lord": {"from": "powder_wraith", "name": "Magazine Lord", "sprite": "summons/magazine_lord", "sigil": "slow_match",
		"mult": {"hp": 1.5, "damage": 1.3},  # Necropathy magazine_lord mult (max_hp 1.5, damage 1.3)
		"set": {"radius": 12.0},  # Necropathy radius 12
		"rite_args": {"r_tiles": 2.0, "damage_mult": 4.2}},  # TUNING (not in GDD) Necropathy keg_radius x1.25, two kegs a march
	"nosferatu": {"from": "blood_spawn", "name": "Nosferatu", "sprite": "summons/nosferatu", "sigil": "thirst_eternal",
		"mult": {"hp": 1.4, "damage": 1.3},  # Necropathy nosferatu mult
		"set": {"radius": 11.0},  # Necropathy radius 11
		"rite_args": {"damage_mult": 3.0, "drink": 0.9}},  # TUNING (not in GDD) Necropathy: they drink deep
	"ossuary_titan": {"from": "bone_golem", "name": "Ossuary Titan", "sprite": "summons/ossuary_titan", "sigil": "grave_masonry",
		"mult": {"hp": 1.4, "damage": 1.3},  # Necropathy ossuary_titan mult
		"set": {"radius": 19.0, "mass": 10.0},  # Necropathy radius 19, block_mass 12
		"rite_args": {"r_tiles": 2.75, "damage_mult": 1.8, "barrier_frac": 0.35}},  # TUNING (not in GDD) Necropathy slam_radius x1.25, a bone barrier
	"ruin_seraph": {"from": "fallen_seraph", "name": "Seraph of Ruin", "sprite": "summons/ruin_seraph", "sigil": "fallen_grace",
		"mult": {"hp": 1.3, "damage": 1.2},  # Necropathy ruin_seraph mult
		"set": {"radius": 11.0},  # Necropathy radius 11
		"rite_args": {"r_tiles": 2.6, "damage_mult": 3.0}},  # TUNING (not in GDD) Necropathy: a second, wider ring of feathers (ring_growth 0.4)
	# Part II act-unlocked classes (Acts VI-VII).
	"barrow_king": {"from": "draugr_thane", "name": "Barrow King", "sprite": "summons/barrow_king", "sigil": "cold_iron",
		"mult": {"hp": 1.4, "damage": 1.3},  # Necropathy barrow_king mult
		"set": {"radius": 16.0, "mass": 10.0},  # Necropathy radius 16, block_mass 10
		"rite_args": {"r_tiles": 2.35, "freeze_s": 1.0}},  # Necropathy cleave_radius x1.3, cleave_freeze_duration 1.0
	"eternal_guard": {"from": "ushabti_sentinel", "name": "Eternal Guard", "sprite": "summons/eternal_guard", "sigil": "answering_words",
		"mult": {"hp": 1.5, "damage": 1.3},  # Necropathy eternal_guard mult
		"set": {"radius": 13.0},  # Necropathy radius 13
		"rite_args": {"reassemble_hp": 0.75, "r_tiles": 2.1, "damage_mult": 2.1}},  # Necropathy reassemble_hp 0.75, reform_radius x1.3, reform_damage x1.4
	# Act units of Acts IV-V and VIII-IX (Necropathy summon_evolution_data.gd pairings; DECISIONS A8-3, A9-3).
	"black_paragon": {"from": "fallen_hero", "name": "Black Paragon", "sprite": "summons/black_paragon", "sigil": "origin_story",
		"mult": {"hp": 1.5, "damage": 1.35},  # Necropathy black_paragon mult (max_hp 1.5, damage 1.35)
		"set": {"radius": 13.0},  # Necropathy radius 13
		"rite_args": {"chain": 1, "stun_s": 0.6, "radius_tiles": 2.2}},  # Necropathy chain_slams 1, slam_stun 0.6, slam_radius x1.2
	"oni_lord": {"from": "bound_oni", "name": "Oni Lord", "sprite": "summons/oni_lord", "sigil": "onis_resolve",
		"mult": {"hp": 1.4, "damage": 1.3},  # Necropathy oni_lord mult (max_hp 1.4, damage 1.3)
		"set": {"radius": 17.0, "mass": 8.0},  # Necropathy radius 17; mass TUNING (block_mass 10)
		"rite_args": {"quake_r_tiles": 2.8, "quake_frac": 0.5}},  # Necropathy quake_radius 92 px, quake_fraction 0.5
	"legion_of_tartarus": {"from": "myrmidon_shade", "name": "Legion of Tartarus", "sprite": "summons/legion_of_tartarus", "sigil": "myrmidon_oath",
		"mult": {"hp": 1.4, "damage": 1.3},  # Necropathy legion_of_tartarus mult (max_hp 1.4, damage 1.3)
		"set": {"radius": 11.0, "mass": 3.5, "armour": 0.25},  # Necropathy radius 11; mass / armour TUNING (harder shields)
		"rite_args": {"pierce_n": 3, "pierce_frac": 0.8, "grip_s": 1.0, "wall_s": 3.5}},  # Necropathy pierce_count 2 (+1), grip_time 1.0; wall TUNING (wall_cut 0.45)
	"lilim_matriarch": {"from": "succubus", "name": "Lilim Matriarch", "sprite": "summons/lilim_matriarch", "sigil": "sweet_surrender",
		"mult": {"hp": 1.35, "damage": 1.3},  # Necropathy lilim_matriarch mult (max_hp 1.35, damage 1.3)
		"set": {"radius": 12.0},  # Necropathy radius 12
		"rite_args": {"charm_targets": 2, "spread_tiles": 2.8}},  # Necropathy charm_targets 2, charm_spread 90 px
	"prince_of_hell": {"from": "archfiend", "name": "Prince of Hell", "sprite": "summons/prince_of_hell", "sigil": "crown_of_horns",
		"mult": {"hp": 1.4, "damage": 1.3},  # Necropathy prince_of_hell mult (max_hp 1.4, damage 1.3)
		"set": {"radius": 17.0, "mass": 9.0},  # Necropathy radius 17; mass TUNING (block_mass 10)
		"rite_args": {"arc_deg": 180.0, "weaken_s": 3.0}},  # Necropathy cleave_arc 180 (a full circle), dread_duration 3
	# Act X: Necropathy's Throne of Bones (Bound Ophan + Turning Bones): rolls harder and wider, and back again.
	"throne_of_bones": {"from": "bound_ophan", "name": "Throne of Bones", "sprite": "summons/throne_of_bones", "sigil": "turning_bones",
		"mult": {"hp": 1.5, "damage": 1.3},  # Necropathy throne_of_bones mult (max_hp 1.5, damage 1.3)
		"set": {"radius": 15.0},  # Necropathy radius 15
		"rite_args": {"damage_mult": 2.8, "roll_w_px": 12.0, "roll_back": 1}},  # Necropathy roll_damage x1.4, roll_rim x1.5, roll_back 1
	# Act units of Acts XI-XII (Necropathy summon_evolution_data.gd pairings; DECISIONS A11-2, A12-2).
	"leviathan": {"from": "spawn_of_the_deep", "name": "Leviathan", "sprite": "summons/leviathan", "sigil": "crushing_depths",
		"mult": {"hp": 1.4, "damage": 1.25},  # Necropathy leviathan mult (max_hp 1.4, damage 1.25)
		"set": {"radius": 18.0},  # Necropathy radius 18
		"rite_args": {"grasp_n": 2, "sweep_tiles": 2.4, "sweep_mult": 2.0}},  # Necropathy grasp_targets 2, sweep_radius 80 px, sweep_fraction 2.0
	"wraith_drone": {"from": "grave_drone", "name": "Wraith Drone", "sprite": "summons/wraith_drone", "sigil": "overclock",
		"mult": {"hp": 1.35, "damage": 1.2},  # Necropathy wraith_drone mult (max_hp 1.35, damage 1.2)
		"set": {"radius": 9.0},  # Necropathy radius 8 (+1 for its flame)
		"rite_args": {"arrows": 5}},  # TUNING (not in GDD) Necropathy dart_count 3, piercing: a wider fan
	"deus_revenant": {"from": "iron_revenant", "name": "Deus Revenant", "sprite": "summons/deus_revenant", "sigil": "recoil_frame",
		"mult": {"hp": 1.35, "damage": 1.2},  # Necropathy deus_revenant mult (max_hp 1.35, damage 1.2)
		"set": {"radius": 17.0},  # Necropathy radius 17
		"rite_args": {"missiles": 4, "damage_mult": 2.5}},  # Necropathy salvo_missiles 4, salvo_fraction 2.5
	# Act units of Acts XIII-XIV (Necropathy summon_evolution_data.gd pairings; DECISIONS A13-2, A14-2).
	"black_mothership": {"from": "ghost_saucer", "name": "Black Mothership", "sprite": "summons/black_mothership", "sigil": "crop_circles",
		"mult": {"hp": 1.5, "damage": 1.3},  # Necropathy black_mothership mult (max_hp 1.5, damage 1.3)
		"set": {"radius": 12.0},  # Necropathy radius 12
		"rite_args": {"lifts": 2, "drop_r_tiles": 1.4}},  # Necropathy lifts 2, lift_radius x1.3
	"fossil_tyrant": {"from": "bonehorn", "name": "Fossil Tyrant", "sprite": "summons/fossil_tyrant", "sigil": "petrified_horns",
		"mult": {"hp": 1.5, "damage": 1.3},  # Necropathy fossil_tyrant mult (max_hp 1.5, damage 1.3)
		"set": {"radius": 16.0, "mass": 6.0},  # Necropathy radius 16; mass TUNING (a tyrant's bulk)
		"rite_args": {"damage_mult": 2.8, "w_px": 12.0, "roar_r_tiles": 2.5, "roar_stun_s": 0.8}},  # Necropathy charge_damage x1.4, charge_rim x1.5, roar_radius 80 px, roar_stun 0.8
	# Act XV: Necropathy's World-Root Warden (Ossuary Oak + Heartwood, "Deep Roots" there): lashes harder and wider, and roots.
	"world_root_warden": {"from": "ossuary_oak", "name": "World-Root Warden", "sprite": "summons/world_root_warden", "sigil": "heartwood",
		"mult": {"hp": 1.5, "damage": 1.3},  # Necropathy world_root_warden mult (max_hp 1.5, damage 1.3)
		"set": {"radius": 18.0},  # Necropathy radius 18
		"rite_args": {"damage_mult": 1.96, "r_tiles": 2.6, "root_s": 1.2}},  # Necropathy lash_damage x1.4, lash_radius x1.3, root_time 1.2 s
}

## Army Cap an evolved unit takes on the board (GDD §3.3 "2 board slots' worth").
const CAP_COST: int = 2  # GDD §3.3
## Stars a unit needs to evolve (GDD §3.3 "a 3-star unit").
const STARS: int = 3  # GDD §3.3
