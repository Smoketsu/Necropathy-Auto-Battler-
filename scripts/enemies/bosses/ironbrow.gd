## Old Ironbrow, the Horned Titan (the Great Plain's boss; Necropathy
## BossIronbrow / Gravewatch primeval/ironbrow):
##   The Charge — he lowers his horns and runs through his target, breaking the
##                line: BossKit.charge() (charge_* kit_args; a long stun).
##   His Herd   — (from phase 2) his herd stampedes behind him: one herd along
##                the grid column of the densest undead knot (Stampedes.herd(),
##                the act rule's run; herd_* kit_args).
##   The Break  — phase 3: a horn snaps (form_kind's look) and he charges more
##                often (phase_cooldown), damage x form_mult.
## kit_args: BossKit.charge()'s charge_*; herd_sprite and the Stampedes keys
## tele_s, lane_w_px, speed_px, hp_frac, boss_mult, stun_s, herd_hp, blow_mult;
## form_kind, form_mult; BossKit's own.
extends BossKit

## The shared row swap (a unit changes row mid-fight; the view follows its sprite).
const Werewolf: GDScript = preload("res://scripts/enemies/traits/court/werewolf.gd")
## The act rule's herd run (shared).
const Stampedes: GDScript = preload("res://scripts/enemies/rules/stampedes.gd")


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # His numbers.
	match id:
		"charge":
			return charge(sim, u, u.target)
		"herd":
			var c: int = Stampedes.densest_column(sim, BattleUnit.UNDEAD)  # The lane.
			if c < 0:
				return false
			pose(sim, u, 1, 0.8)
			if sim.record_events:
				sim.emit({"type": "rule", "src": u.id, "text": "His Herd"})
			Stampedes.herd(sim, Stampedes.column_y(c), a, String(a.get("herd_sprite", "primeval/duckbill")), sim.rule)
			return true
	return false


func on_phase(sim: BattleSim, u: BattleUnit, phase: int) -> void:
	if phase == 3:
		Werewolf.transform(sim, u, String(u.kit_args.get("form_kind", "ironbrow_broken")), float(u.kit_args.get("form_mult", 1.2)))
