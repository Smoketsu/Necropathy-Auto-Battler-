## Boarding (Act II, the Black Tide; GDD §5.2 "half the enemy wave arrives on
## your flank after 5 s"): at the start a share of the enemy wave (the
## miniboss / boss never) is held back; tele_s before delay_s their landing
## marks show on the undead side's flanks (the arena's top and bottom edges
## beside the undead rows in `rows`), then they land there. share_full (half)
## in waves 6-9, `share` otherwise. Who boards is fixed by board order (every
## 1/share-th eligible entry), so no RNG is used. The Ghost Bosun, Marrec and
## Vandermere call boarding crews through land(). Until every held boarder has
## landed the fight cannot be won (sim.pending).
## rule_args (CampaignData.ACTS "corsair"): delay_s, tele_s, share, share_full
## (0..1), mark_r_px, inset_px (px), rows (undead grid rows, 0 = front).
## Counter: "boarders" (units that landed; also the boss crews landed by land()).
extends ActRule


func board(sim: BattleSim, enemy_board: Array) -> Array:
	var share := float(args.get("share_full" if full_strength() else "share", 0.0))  # Share that boards.
	var keep: Array = []  # Placed at the start.
	var held: Array = []  # [kind, mult] of the boarders.
	var acc := 0.0  # Running share (every 1/share-th eligible entry boards).
	for e: Dictionary in enemy_board:
		var rank := String(EnemyData.KINDS[e["kind"]].get("rank", ""))  # The lead never boards.
		if rank != "boss" and rank != "miniboss":
			acc += share
			if acc >= 1.0 - 0.0001:
				acc -= 1.0
				held.append([String(e["kind"]), float(e.get("mult", 1.0))])
				continue
		keep.append(e)
	if not held.is_empty():
		sim.pending += held.size()
		var tele := float(args.get("tele_s", 1.0))  # Mark time (s).
		sim.later(maxf(float(args.get("delay_s", 5.0)) - tele, CombatData.DT), func() -> void:
			land(sim, held, tele, -1, true))
	return keep


## Lands `crew` ([[kind, mult], ...]) on the undead flank: marks for `tele_s`,
## then each one joins the fight (sim.spawn) at its mark. `src` = the unit id
## that called them (-1 = the act rule). `counted`: the crew is already in
## sim.pending (the held boarders); otherwise it is added now.
static func land(sim: BattleSim, crew: Array, tele_s: float, src: int, counted: bool = false) -> void:
	var a: Dictionary = Campaign.act_row("corsair").get("rule_args", {})  # Boarding's numbers (any act may call a crew).
	var rows: Array = a.get("rows", [1, 2, 3])  # Flank rows in turn.
	var r := float(a.get("mark_r_px", 14.0))  # Mark radius (px).
	var inset := float(a.get("inset_px", 16.0))  # px inside the edge.
	var box := BoardData.ARENA_RECT  # Playable area.
	if not counted:
		sim.pending += crew.size()
	var spots: Array = []  # Landing point of each.
	for i in crew.size():
		var row := int(rows[(i / 2) % rows.size()])  # Undead row it lands beside.
		var x := BattleSim.cell_pos(BattleUnit.UNDEAD, Vector2i(0, row)).x + float(i / (2 * rows.size())) * r * 2.0  # px.
		var y := box.position.y + inset if i % 2 == 0 else box.end.y - inset  # Top / bottom flank.
		spots.append(Vector2(x, y))
		if sim.record_events:
			sim.emit({"type": "telegraph", "src": src, "shape": "circle", "pos": spots[i], "r": r, "ticks": BossKit.ticks(tele_s)})
	sim.later(tele_s, func() -> void:
		for i in crew.size():
			if sim.record_events:
				sim.emit({"type": "fx", "src": src, "id": "tide_splash", "pos": spots[i], "size": r * 4.0})
			sim.spawn(BattleUnit.ENEMY, String(crew[i][0]), spots[i], float(crew[i][1]))
		sim.pending -= crew.size()
		if sim.rule != null:  # Counted by the fight's rule (a boss crew outside Act II is not).
			sim.rule.count("boarders", crew.size()))
