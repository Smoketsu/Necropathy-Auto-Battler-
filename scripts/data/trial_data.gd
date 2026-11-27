## TrialData: the Oath trials (GDD §9.5): fixed-seed challenges with fixed
## boards, each built from a few modifiers the sim already has (enemy HP /
## damage, undead HP / damage, a forced act or act pair and its rule). They pay
## a relic or a cosmetic flag, never power beyond what a relic already is.
## Logic in scripts/meta/trials.gd; this file holds data only.
class_name TrialData
extends RefCounted

## Trial ids in list order.
const ORDER: Array[String] = ["hardened_faith", "purge_the_unholy", "vengeful_dead", "blunted_bones", "tide_and_blade"]  # TUNING (not in GDD)
## Trial rows. Keys:
##   name        — shown name (GDD §9.5's run-modifier names where they fit).
##   desc        — one line: what is changed.
##   seed        — the fixed run seed (>= 1).
##   board       — BoardData.TEST_BOARDS id (the fixed board).
##   board_mult  — x every board entry's mult (stands in for levels). Range 0.1-1e6.
##   wave_from   — first wave (>= 1); the trial is waves wave_from .. wave_from + waves - 1, each fought once.
##   waves       — waves to win, all of them (1-10).
##   act         — CampaignData.ACTS id whose stages / rule the waves use; "a+b" = both acts' rules (first act's table).
##   enemy_mult  — x enemy HP and damage. Range 0.1-10.
##   undead_hp   — x board HP (hp_mult). Range 0.1-10.
##   undead_dmg  — x board damage (dmg_mult). Range 0.1-10.
##   reward      — {"relic": RelicData id} (owned for good) or {"flag": cosmetic id} (MetaState.cosmetics).
const TRIALS: Dictionary = {
	"hardened_faith": {"name": "Hardened Faith", "desc": "The Covenant's first act at x1.6 strength", "seed": 101,
		"board": "default", "board_mult": 1.5, "wave_from": 1, "waves": 10, "act": "covenant",
		"enemy_mult": 1.6, "undead_hp": 1.0, "undead_dmg": 1.0, "reward": {"relic": "bone_abacus"}},  # TUNING (not in GDD)
	"purge_the_unholy": {"name": "Purge the Unholy", "desc": "The Sanctum with undead HP x0.6", "seed": 102,
		"board": "full", "board_mult": 4.0, "wave_from": 21, "waves": 10, "act": "covenant",
		"enemy_mult": 1.0, "undead_hp": 0.6, "undead_dmg": 1.0, "reward": {"flag": "title_unpurged"}},  # TUNING (not in GDD)
	"vengeful_dead": {"name": "Vengeful Dead", "desc": "Ravensmoor under the Bloodfeast, enemies x1.3", "seed": 103,
		"board": "bonds", "board_mult": 40.0, "wave_from": 61, "waves": 5, "act": "court",
		"enemy_mult": 1.3, "undead_hp": 1.0, "undead_dmg": 1.0, "reward": {"relic": "black_banner"}},  # TUNING (not in GDD)
	"blunted_bones": {"name": "Blunted Bones", "desc": "Skid Row with undead damage x0.6", "seed": 104,
		"board": "bonds", "board_mult": 300.0, "wave_from": 91, "waves": 5, "act": "city",
		"enemy_mult": 1.0, "undead_hp": 1.0, "undead_dmg": 0.6, "reward": {"flag": "banner_blunted"}},  # TUNING (not in GDD)
	"tide_and_blade": {"name": "Tide and Blade", "desc": "Boarding and the Draw in one fight", "seed": 105,
		"board": "bonds", "board_mult": 3000.0, "wave_from": 121, "waves": 5, "act": "shogunate+corsair",
		"enemy_mult": 1.0, "undead_hp": 1.0, "undead_dmg": 1.0, "reward": {"relic": "grave_lantern"}},  # TUNING (not in GDD)
}
