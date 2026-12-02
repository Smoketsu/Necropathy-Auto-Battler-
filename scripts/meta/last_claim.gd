## LastClaim: the waves past the end of the campaign (GDD §7.4, revised by
## owner decision: DECISIONS Z8). A run that wins past the last BUILT wave
## (Campaign: built stages x WAVES_PER_STAGE; 450 with all 15 acts) simply goes
## on: every wave after it mixes TWO acts, picked per wave from a hash of (run
## seed, wave): the first act's formation (template, cells, lead) with every
## second regular swapped for the second act's kind, both acts' rules in one
## fight (act key "a+b", ActRule.for_fight() -> rules/claim_pair.gd), and E(w)
## still growing with the wave number. It is no longer a mode to enter: the
## record (waves won past the last built wave) is kept in
## MetaState.last_claim_best and adds Soul Ash through MetaModifiers.ash_mult().
## Read by Descent.enemy_board() / begin(); recorded by MetaModifiers.on_fight().
class_name LastClaim
extends RefCounted


## The last built wave of the campaign (the end of its last act).
static func last_wave() -> int:
	return Campaign.stage_ids().size() * FormationData.WAVES_PER_STAGE


## True when wave `wave` is a Last Claim wave (past the last built wave).
static func is_claim_wave(wave: int) -> bool:
	return wave > last_wave()


## True when run `s`'s next fight is a Last Claim wave.
static func active(s: RunState) -> bool:
	return is_claim_wave(s.wave)


## The two act ids wave `wave` of run seed `run_seed` mixes (distinct, in campaign order of the pick).
static func acts(run_seed: int, wave: int) -> Array[String]:
	var rng := RandomNumberGenerator.new()  # Claim-only random source (never the sim's).
	rng.seed = [run_seed, wave, "claim"].hash()
	var n := CampaignData.ACTS.size()
	var a := rng.randi() % n
	var b := (a + 1 + rng.randi() % maxi(n - 1, 1)) % n
	return [String(CampaignData.ACTS[a]["id"]), String(CampaignData.ACTS[b]["id"])]


## The BattleSim act key of run `s`'s next fight: "a+b" in the Last Claim, else "" (the wave's act).
static func act_key(s: RunState) -> String:
	if not active(s):
		return ""
	var ab := acts(s.run_seed, s.wave)
	return ab[0] + "+" + ab[1]


## The enemy board of run `s`'s next Last Claim wave (before difficulty, which Descent applies).
static func enemy_board(s: RunState) -> Array:
	var ab := acts(s.run_seed, s.wave)
	var out := FormationBuilder.build(ab[0], s.wave, s.run_seed)
	var other := FormationBuilder.build(ab[1], s.wave, s.run_seed ^ 0x5bd1e995)  # Its own formation stream.
	for i in range(1, mini(out.size(), other.size()), 2):  # Every second regular (index 0 = lead or first regular).
		out[i]["kind"] = String(other[i]["kind"])
	return out


## Records run `s`'s Last Claim depth into `m` (MetaModifiers.on_fight()).
static func record(m: MetaState, s: RunState) -> void:
	m.last_claim_best = maxi(m.last_claim_best, s.best_wave - last_wave())
