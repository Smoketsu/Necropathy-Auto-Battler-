## LastClaim: the endless endgame (GDD §7.4, §9.5). It opens once the last
## BUILT wave has been won (Campaign: built stages x WAVES_PER_STAGE; 300 with
## Acts I-X, 450 once all 15 acts exist), for good (MetaState.best_wave_ever).
## A descent standing at or past that wave may enter it (enter()): from then on
## every wave mixes TWO acts, picked per wave from a hash of (run seed, wave):
## the first act's formation (template, cells, lead) with every second regular
## swapped for the second act's kind, both acts' rules in one fight (act key
## "a+b", ActRule.for_fight() -> rules/claim_pair.gd), and E(w) still growing
## with the wave number. The record (waves cleared past the entry) is kept in
## MetaState.last_claim_best and adds Soul Ash through MetaModifiers.ash_mult().
## Read by Descent.enemy_board() / begin(); recorded by MetaModifiers.on_fight().
class_name LastClaim
extends RefCounted


## The last built wave of the campaign (the end of its last act).
static func last_wave() -> int:
	return Campaign.stage_ids().size() * FormationData.WAVES_PER_STAGE


## True once `m` has ever won the last built wave.
static func open(m: MetaState) -> bool:
	return m != null and m.best_wave_ever >= last_wave()


## "" when run `s` may enter the Last Claim now, else the short reason.
static func enter_reason(s: RunState) -> String:
	if s.claim_from > 0:
		return "Already in the Last Claim"
	if not open(s.meta.state):
		return "Clear wave %d first" % last_wave()
	if s.best_wave < last_wave():
		return "Reach wave %d in this descent" % last_wave()
	return ""


## Enters the Last Claim with run `s` (refused: the reason): the next fight is
## the first Last Claim wave (best wave + 1, pushed).
static func enter(s: RunState) -> String:
	var why := enter_reason(s)
	if why != "":
		return why
	s.claim_from = s.best_wave + 1
	s.farm = false
	s.wave = s.claim_from
	return ""


## True when run `s`'s next fight is a Last Claim wave.
static func active(s: RunState) -> bool:
	return s.claim_from > 0 and s.wave >= s.claim_from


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
	if s.claim_from > 0:
		m.last_claim_best = maxi(m.last_claim_best, s.best_wave - s.claim_from + 1)


## The UI's line: {"open": bool, "last_wave", "best": record, "depth": this descent's depth (0 outside), "ash_mult": x from the record}.
static func info(s: RunState) -> Dictionary:
	var m := s.meta.state
	var best := m.last_claim_best if m != null else 0
	return {"open": open(m), "last_wave": last_wave(), "best": best,
			"depth": maxi(0, s.best_wave - s.claim_from + 1) if s.claim_from > 0 else 0,
			"ash_mult": 1.0 + LichdomData.CLAIM_ASH_PER_WAVE * float(best)}
