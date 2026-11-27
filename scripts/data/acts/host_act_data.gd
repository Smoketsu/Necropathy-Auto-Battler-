## Act X, the Celestial Host (GDD §7.3; Necropathy's Celestial Host, the end of
## Part II; Gravewatch's scripts/data/acts/host_act_data.gd): the lesser
## lights in swarms, Virtues and Powers in the ranks, the choir that heals and
## calls, the guardians (Cherubim and Ophanim) and the three gates of heaven.
## Merged by CampaignData.ACT_FILES: ACT (the act row), STAGES (its three
## stages, CampaignData.STAGES keys) and KINDS (its enemy kinds, UnitData /
## EnemyData keys). Sprites are Necropathy's host/ art (copied from Gravewatch;
## heaven's colours: silver, cerulean and white). Kind ids carry a "host_"
## prefix (unique across the acts). Relative stats only: HP and damage are E_0
## values on Act I's scale. Data only, no logic.
##
## Traits of this act (scripts/enemies/traits/host/, trait_args documented there):
##   host/lunge   — the Power: a telegraphed lunge that cuts the first bodies in a line.
##   host/cherub  — the Cherub: every few seconds its flaming sword sweeps all round it.
##   host/herald  — the Herald: a trumpet blast calls a squad of lesser lights.
##   shogunate/cavalry — reused by the Ophan: the wheel rolls through the lines (BossKit.charge).
##   aura "rally" — reused by the Dominion: the angels near him march and strike faster.
## Kits (scripts/enemies/bosses/): cherub_of_the_gate, spheres_dominion,
## seventh_herald, seraiel, throne, voice.
extends RefCounted

## The act row (CampaignData.ACTS keys, plus rule_id / rule_args).
const ACT: Dictionary = {
	"id": "host", "name": "the Celestial Host", "numeral": "X",  # GDD §7.3 (Necropathy's Act X, the end of Part II)
	"stages": ["silver_stair", "wheel_of_thrones", "empyrean"],  # GDD §7.3 (Necropathy's Act X stages)
	"rule": "Hallowed Light: sweeping shafts of light; undead caught in one deal less damage",  # GDD §5.2 (open row; DECISIONS A10-1)
	"rule_kinds": ["host_choir_angel", "host_cherub", "host_ophan"],  # TUNING (not in GDD) the choir and the guardians weigh more in waves 6-9
	"rule_id": "hallowed_light",  # DECISIONS A10-1
	"rule_args": {
		"first_s": 1.0,  # TUNING (not in GDD) s before the first shaft's warning
		"every_s": 7.0,  # TUNING (not in GDD) s between two shafts (waves 1-5 and 10)
		"every_full_s": 5.0,  # TUNING (not in GDD) s between two shafts in waves 6-9 ("the act's rule at full strength", GDD §7.1)
		"warn_s": 1.2,  # TUNING (not in GDD) s a shaft shows where it enters before it burns (Gravewatch warn 3 s)
		"speed_px": 50.0,  # TUNING (not in GDD) px/s a burning shaft sweeps (Gravewatch 30-32 px/s on a far larger map)
		"width_px": 80.0,  # TUNING (not in GDD) px across a shaft (about 1.7 grid cells; Gravewatch 80-86)
		"weaken": 0.6,  # TUNING (not in GDD) damage x of an undead hit dealt from inside a shaft (Gravewatch weaken 0.7)
		"axes": [0],  # TUNING (not in GDD) shaft orientations in turn: 0 = a band across the depth sweeping row by row (left / right)
		"axes_full": [0, 1],  # TUNING (not in GDD) waves 6-9: also 1 = a band along the front sweeping column by column (top / bottom)
	},
}

## Stage id -> row (CampaignData.STAGES keys).
const STAGES: Dictionary = {
	"silver_stair": {
		"name": "the Silver Stair", "floor": "tiles/silver_stair_stair",  # GDD §7.3 (Necropathy silver_stair; Gravewatch tile)
		"miniboss": "host_cherub_of_the_gate", "boss": "host_seraiel",  # GDD §7.2 / Gravewatch CLAUDE.md Act X row
		"table": {
			"frontline": [["host_virtue", 3.0, 1], ["host_cherub", 1.0, 4]],  # TUNING (not in GDD) Necropathy's Stair: Virtues, then the guardians
			"skirmisher": [["host_lesser_light", 3.0, 1], ["host_power", 2.0, 2]],  # TUNING (not in GDD)
			"support": [["host_choir_angel", 1.0, 3]],  # TUNING (not in GDD)
		},
	},
	"wheel_of_thrones": {
		"name": "the Wheel of Thrones", "floor": "tiles/wheel_stars",  # GDD §7.3 (Necropathy wheel_of_thrones; Gravewatch tile)
		"miniboss": "host_dominion_of_the_spheres", "boss": "host_throne",  # GDD §7.2 / Gravewatch CLAUDE.md Act X row
		"table": {
			"frontline": [["host_virtue", 2.5, 1]],  # TUNING (not in GDD)
			"skirmisher": [["host_lesser_light", 2.0, 1], ["host_power", 2.0, 1], ["host_ophan", 1.2, 3]],  # TUNING (not in GDD) the wheels of this sphere
			"caster": [["host_herald", 1.0, 2]],  # TUNING (not in GDD)
			"support": [["host_dominion", 1.0, 4]],  # TUNING (not in GDD)
		},
	},
	"empyrean": {
		"name": "the Empyrean", "floor": "tiles/empyrean_petals",  # GDD §7.3 (Necropathy empyrean; Gravewatch tile)
		"miniboss": "host_seventh_herald", "boss": "host_voice",  # GDD §7.2 / Gravewatch CLAUDE.md Act X row
		"table": {
			"frontline": [["host_virtue", 2.0, 1], ["host_cherub", 1.0, 3]],  # TUNING (not in GDD)
			"skirmisher": [["host_power", 2.0, 1], ["host_ophan", 1.0, 2]],  # TUNING (not in GDD)
			"caster": [["host_herald", 1.0, 1]],  # TUNING (not in GDD)
			"support": [["host_choir_angel", 1.5, 1]],  # TUNING (not in GDD) the Choir of the rose
		},
	},
}

## Kind id -> row (UnitData / EnemyData keys; trait_args / kit_args documented in the trait and kit files).
const KINDS: Dictionary = {
	# The lesser lights (Necropathy "Fodder swarm"): small winged orbs of light; quick, frail, many.
	"host_lesser_light": {
		"name": "Lesser Light", "sprite": "host/lesser_light", "role": "skirmisher", "rank": "fodder",
		"hp": 28.0, "damage": 4.0, "interval": 0.9,  # TUNING (not in GDD) Gravewatch 26 / 3
		"range": 1.0, "speed": 72.0, "radius": 8.0, "mass": 0.4, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
	},
	# A Virtue (Necropathy "Virtue | Blockers"): a silver spearman with a mirror mask; holds the line.
	"host_virtue": {
		"name": "Virtue", "sprite": "host/virtue", "role": "frontline", "rank": "fodder",
		"hp": 72.0, "damage": 6.0, "interval": 1.2,  # TUNING (not in GDD) Gravewatch 115 / 7
		"range": 1.5, "speed": 46.0, "radius": 11.0, "mass": 1.8, "armour": 0.25,  # TUNING (not in GDD) the spear reaches a little further
		"attack": "melee", "sound": "enemy_hit",
	},
	# A Power (Necropathy): a blade of white flame; a telegraphed lunge cuts the first two bodies in its line.
	"host_power": {
		"name": "Power", "sprite": "host/power", "role": "skirmisher", "rank": "fodder",
		"hp": 60.0, "damage": 7.0, "interval": 1.1,  # TUNING (not in GDD) Gravewatch 100 / 7
		"range": 1.0, "speed": 56.0, "radius": 10.0, "mass": 1.0, "armour": 0.1,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "host/lunge",
		"trait_args": {"first_s": 2.5, "every_s": 5.5, "tele_s": 0.6, "len_tiles": 3.0, "w_px": 8.0, "mult": 2.2, "targets": 2},  # TUNING (not in GDD) Necropathy: 0.6 s white line, two summons, every 5.5 s
	},
	# The choir (Necropathy "Choir Angel"): her hymn heals the angels around her; a priority target.
	"host_choir_angel": {
		"name": "Choir Angel", "sprite": "host/choir_angel", "role": "support", "rank": "elite",
		"hp": 100.0, "damage": 4.0, "interval": 2.0,  # TUNING (not in GDD) Necropathy heal every 2.4 s
		"heal": 12.0,  # TUNING (not in GDD) Gravewatch 26 on a far bigger HP scale
		"range": 3.0, "speed": 42.0, "radius": 11.0, "mass": 0.9, "armour": 0.1,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/radiant_bolt", "shot_speed": 300.0,  # TUNING (not in GDD)
		"sound": "priest_ward",
	},
	# The choir (Necropathy "Herald"): a trumpet blast calls a squad of lesser lights.
	"host_herald": {
		"name": "Herald", "sprite": "host/herald", "role": "caster", "rank": "elite",
		"hp": 110.0, "damage": 7.0, "interval": 1.5,  # TUNING (not in GDD) Gravewatch 360 / 8
		"range": 3.0, "speed": 44.0, "radius": 11.0, "mass": 1.0, "armour": 0.2,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/radiant_bolt", "shot_speed": 320.0,  # TUNING (not in GDD)
		"sound": "mage_burst",
		"trait": "host/herald",
		"trait_args": {"first_s": 3.0, "every_s": 9.0, "calls": 2, "tele_s": 0.8, "squad": [["host_lesser_light", 3]], "gap_px": 22.0},  # TUNING (not in GDD) Gravewatch: 2 calls of lights
	},
	# The high orders (Necropathy "Dominion"): a sceptre of light rings; the angels near him march and strike faster.
	"host_dominion": {
		"name": "Dominion", "sprite": "host/dominion", "role": "support", "rank": "elite",
		"hp": 150.0, "damage": 12.0, "interval": 1.3,  # TUNING (not in GDD) Gravewatch 620 / 16
		"range": 1.2, "speed": 40.0, "radius": 13.0, "mass": 3.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "aura", "trait_args": {"status": "rally", "radius_tiles": 3.4, "every_ticks": 5, "seconds": 0.6},  # TUNING (not in GDD) Gravewatch banner_aura 110 px
	},
	# The guardians (Necropathy "Cherub"): four faces, four wings of eyes and a flaming sword that sweeps all round it.
	"host_cherub": {
		"name": "Cherub", "sprite": "host/cherub", "role": "frontline", "rank": "elite",
		"hp": 200.0, "damage": 12.0, "interval": 1.3,  # TUNING (not in GDD) Gravewatch 540 / 14
		"range": 1.2, "speed": 34.0, "radius": 15.0, "mass": 5.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "host/cherub",
		"trait_args": {"first_s": 3.0, "every_s": 7.0, "r_tiles": 1.8, "tele_s": 1.0, "mult": 1.8, "stun_s": 0.6},  # TUNING (not in GDD) Gravewatch reach 72 px, every 7 s
	},
	# The guardians (Necropathy "Ophan"): a burning wheel within a wheel; it rolls straight through the lines.
	"host_ophan": {
		"name": "Ophan", "sprite": "host/ophan", "role": "skirmisher", "rank": "elite",
		"hp": 150.0, "damage": 13.0, "interval": 1.2,  # TUNING (not in GDD) Gravewatch 380 / 18
		"range": 1.0, "speed": 50.0, "radius": 14.0, "mass": 4.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "shogunate/cavalry",
		"trait_args": {"first_s": 3.5, "every_s": 8.0, "charge_tele_s": 0.8, "charge_s": 0.6, "charge_len_tiles": 7.0,
			"charge_w_px": 6.0, "charge_mult": 1.6, "charge_stun_s": 0.3},  # TUNING (not in GDD) Gravewatch roll every 9 s, "rolls straight through the ring"
	},
	# Judgment's elite (Necropathy "Judge"): the sins return as Judges in the boss fights (Seraiel's Trial, the Voice's Last Word).
	"host_judge": {
		"name": "Judge", "sprite": "host/judge", "role": "frontline", "rank": "elite",
		"hp": 170.0, "damage": 15.0, "interval": 1.2,  # TUNING (not in GDD) Gravewatch 820 / 26
		"range": 1.2, "speed": 46.0, "radius": 13.0, "mass": 3.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
	},
	# ---------------------------------------------------------------- minibosses (wave 5)
	# The Silver Stair's (Necropathy cherub_of_the_gate): its sword turns a full circle; it keeps the gate.
	"host_cherub_of_the_gate": {
		"name": "The Cherub of the Gate", "sprite": "host/cherub_of_the_gate", "role": "frontline", "rank": "miniboss",
		"hp": 640.0, "damage": 14.0, "interval": 1.4,  # TUNING (not in GDD)
		"range": 1.3, "speed": 30.0, "radius": 22.0, "mass": 10.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "cherub_of_the_gate",
		"kit_args": {
			"first_s": 3.0, "cooldown_s": 5.5, "attacks": [["sweep", 1], ["gate_line", 1]],  # TUNING (not in GDD) Necropathy: a full circle every 6 s
			"sweep_r_tiles": 2.4, "sweep_tele_s": 1.0, "sweep_mult": 1.8, "sweep_stun_s": 0.8,  # TUNING (not in GDD) Gravewatch reach 110 px
			"line_len_tiles": 8.0, "line_w_px": 26.0, "line_tele_s": 1.0, "line_mult": 2.0,  # TUNING (not in GDD) the sword thrown along the stair
		},
	},
	# The Wheel of Thrones' (Necropathy dominion_of_the_spheres): keeps every angel near him quick and whole.
	"host_dominion_of_the_spheres": {
		"name": "The Dominion of the Spheres", "sprite": "host/dominion_of_the_spheres", "role": "support", "rank": "miniboss",
		"hp": 600.0, "damage": 14.0, "interval": 1.3,  # TUNING (not in GDD) a little under: his spheres keep the column alive
		"range": 1.2, "speed": 32.0, "radius": 20.0, "mass": 9.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "spheres_dominion",
		"kit_args": {
			"first_s": 2.5, "cooldown_s": 5.0, "attacks": [["spheres", 1], ["sceptre", 1]],  # TUNING (not in GDD)
			"sphere_r_tiles": 5.0, "sphere_heal": 0.08, "sphere_rally_s": 4.0,  # TUNING (not in GDD) Gravewatch radius 170 px, regen 2.5%/s; here a pulse: 8% max HP and a rally
			"sceptre_r_tiles": 2.2, "sceptre_tele_s": 1.0, "sceptre_mult": 1.7, "sceptre_stun_s": 0.6,  # TUNING (not in GDD)
		},
	},
	# The Empyrean's (Necropathy herald_of_the_seventh_trumpet): each blast calls the squad of an earlier zone, seven in all.
	"host_seventh_herald": {
		"name": "The Herald of the Seventh Trumpet", "sprite": "host/herald_of_the_seventh_trumpet", "role": "caster", "rank": "miniboss",
		"hp": 600.0, "damage": 13.0, "interval": 1.3,  # TUNING (not in GDD)
		"range": 1.2, "speed": 32.0, "radius": 20.0, "mass": 9.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "seventh_herald",
		"kit_args": {
			"first_s": 2.5, "cooldown_s": 5.0, "attacks": [["trumpet", 1], ["blast", 1]],  # TUNING (not in GDD)
			"squads": [[["host_lesser_light", 3]], [["host_virtue", 2]], [["host_power", 2]], [["host_lesser_light", 3]],
				[["host_virtue", 1], ["host_power", 1]], [["host_cherub", 1]], [["host_ophan", 1]]],  # TUNING (not in GDD) Gravewatch's seven squads, cut down
			"squad_tele_s": 1.0, "squad_gap_px": 26.0,  # TUNING (not in GDD)
			"blast_r_tiles": 2.6, "blast_tele_s": 1.0, "blast_mult": 1.5, "blast_stun_s": 1.0,  # TUNING (not in GDD) Gravewatch radius 150 px, stun 1.6 s
		},
	},
	# ---------------------------------------------------------------- bosses (wave 10)
	# Seraiel, Warden of the Gate (Necropathy BossSeraiel): the Sword sweeps around him; the Gate closes a lane
	# with a still shaft of light; the Trial (phase 2 on) sends Judges.
	"host_seraiel": {
		"name": "Seraiel, Warden of the Gate", "sprite": "host/seraiel", "role": "frontline", "rank": "boss",
		"hp": 950.0, "damage": 15.0, "interval": 1.2,  # TUNING (not in GDD)
		"range": 1.4, "speed": 34.0, "radius": 22.0, "mass": 10.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"sigil": "dark_command",  # TUNING (not in GDD) his first clear: the Warrior's sigil (the Sword)
		"kit": "seraiel",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2
			"first_s": 2.5, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.9, 0.65],  # TUNING (not in GDD) Gravewatch sword every 7 s, 4.5 s in phase 3
			"attacks": [["sword", 1], ["gate", 1], ["trial", 2]],  # GDD §7.2 (Necropathy's Sword, Gate and Trial)
			"sword_r_tiles": 2.6, "sword_tele_s": 0.9, "sword_mult": 2.0, "sword_stun_s": 0.8,  # TUNING (not in GDD) Gravewatch reach 120 px
			"gates": [1, 1, 2], "gate_w_px": 44.0, "gate_tele_s": 1.4, "gate_mult": 2.2, "gate_weaken_s": 4.0,  # TUNING (not in GDD) Gravewatch gate_width 120, gates_p3 2
			"judges": [0, 1, 2], "judge_kind": "host_judge", "judge_tele_s": 1.2, "judge_gap_px": 34.0,  # TUNING (not in GDD) Gravewatch trial_judges 2
		},
	},
	# The Throne (Necropathy BossThrone): its rims turn most of every hit; the wheels part on a rhythm and the
	# burning Core can be hurt; it rolls through the lines; its Gaze (phase 2 on) burns lanes.
	"host_throne": {
		"name": "The Throne", "sprite": "host/throne", "role": "frontline", "rank": "boss",
		"hp": 820.0, "damage": 16.0, "interval": 1.2,  # TUNING (not in GDD) under Seraiel: its rims make it the act's toughest wall
		"range": 1.3, "speed": 30.0, "radius": 24.0, "mass": 12.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"sigil": "bone_plating",  # TUNING (not in GDD) armour for armour
		"kit": "throne",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2
			"first_s": 2.0, "cooldown_s": 4.5, "phase_cooldown": [1.0, 0.9, 0.8],  # TUNING (not in GDD)
			"attacks": [["core", 1], ["roll", 1], ["gaze", 2]],  # GDD §7.2 (Necropathy's Core, Rolling and Gaze)
			"rim_mult": 0.5,  # TUNING (not in GDD) share of a hit the closed rims let through (Gravewatch 0.25 on towers)
			"core_s": 5.0,  # TUNING (not in GDD) s the Core stays open (Gravewatch core_time 8 s)
			"charge_tele_s": 1.0, "charge_s": 0.8, "charge_len_tiles": 10.0, "charge_w_px": 10.0, "charge_mult": 2.0, "charge_stun_s": 0.6,  # TUNING (not in GDD) Gravewatch roll_damage 60
			"gazes": [1, 1, 2], "gaze_w_px": 40.0, "gaze_tele_s": 1.2, "gaze_mult": 1.8, "gaze_weaken_s": 4.0,  # TUNING (not in GDD) Gravewatch gazes 2, width 110
		},
	},
	# The Voice (Necropathy BossVoice): it never moves. The Holy falls on the densest knots; Be Not Afraid
	# (phase 2 on) stuns every undead not under a barrier; the Last Word (phase 3) sends Judges in waves.
	"host_voice": {
		"name": "The Voice", "sprite": "host/voice", "role": "caster", "rank": "boss",
		"hp": 1050.0, "damage": 13.0, "interval": 1.4,  # TUNING (not in GDD) the act's (and Part II's) last boss
		"range": 4.0, "speed": 0.0, "radius": 24.0, "mass": 12.0, "armour": 0.25,  # TUNING (not in GDD) Gravewatch speed 0: it stands at the heart of the rose
		"attack": "blast", "shot": "projectiles/radiant_bolt", "shot_speed": 320.0, "splash": 1.0,  # TUNING (not in GDD)
		"sound": "mage_burst",
		"sigil": "turning_bones",  # DECISIONS A10-3: the Throne of Bones' sigil drops from the boss that opens the Bound Ophan
		"kit": "voice",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2
			"first_s": 2.5, "cooldown_s": 4.8, "phase_cooldown": [1.0, 0.9, 0.8],  # TUNING (not in GDD)
			"attacks": [["holy", 1], ["fear", 2], ["word", 3]],  # GDD §7.2 (Necropathy's Holy, Be Not Afraid and the Last Word)
			"holy": [2, 3, 3], "holy_r_tiles": 1.4, "holy_tele_s": 1.4, "holy_mult": 2.0,  # TUNING (not in GDD)
			"fear_r_tiles": 9.0, "fear_tele_s": 2.0, "fear_stun_s": 1.6,  # TUNING (not in GDD) Gravewatch fear_warn 2 s, fear_stun 2 s: the whole field, a barrier shields
			"word": [["host_judge", 2]], "word_tele_s": 1.2, "word_gap_px": 34.0,  # TUNING (not in GDD) Gravewatch word waves, capped
			"cast_pose_s": 0.7,  # TUNING (not in GDD)
		},
	},
}
