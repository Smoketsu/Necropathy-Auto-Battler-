## Bloodfeast (Act III, the Sanguine Court; GDD §5.2 "enemies heal on hit"):
## every damaging blow an enemy lands (basic attacks, Rites, telegraphed blows;
## not bleed pulses) heals it for `share` of the damage that landed (share_full
## in waves 6-9), through CombatResolver.heal() (the heal event shows it).
## rule_args (CampaignData.ACTS "court"): share, share_full (0..1).
## Counter: rule_stats "blood_healed" (HP the Court healed this way).
extends ActRule


func on_dealt(sim: BattleSim, src: BattleUnit, _dst: BattleUnit, amount: float, dot: bool) -> void:
	if src == null or dot or not src.alive or src.side != BattleUnit.ENEMY:
		return
	var a := args(sim)  # Its numbers.
	var got := CombatResolver.heal(sim, src, src, amount * float(a.get("share_full" if full(sim) else "share", 0.0)))  # HP healed.
	if got > 0.0:
		count(sim, "blood_healed", got)
