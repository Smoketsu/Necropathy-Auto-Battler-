## The Librarian (the Hollow Archive's miniboss; Necropathy LibrarianKit):
##   Index — the eye opens and reads the densest knot: a beam (beam_len_tiles,
##           beam_w_px) x beam_mult that weakens for beam_weaken_s.
##   Lash  — its tendrils thrash round it (KitMoves.slam()): x lash_mult, a stun.
## kit_args: beam_len_tiles, beam_w_px, beam_tele_s, beam_mult, beam_weaken_s;
## lash_r_tiles, lash_tele_s, lash_mult, lash_stun_s; BossKit's own.
extends BossKit

## The shared telegraphed line (Harbourmaster.throw_line()).
const Harbourmaster: GDScript = preload("res://scripts/enemies/bosses/harbourmaster.gd")


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"index":
			var r := float(a.get("beam_w_px", 40.0))  # Knot radius for the aim (px).
			return Harbourmaster.throw_line(sim, u, densest(sim, u, r), float(a.get("beam_len_tiles", 10.0)), r,
					float(a.get("beam_tele_s", 1.2)), float(a.get("beam_mult", 1.5)), "weaken", float(a.get("beam_weaken_s", 3.0)), "beam_hit")
		"lash":
			return KitMoves.slam(sim, u, float(a.get("lash_r_tiles", 2.6)), float(a.get("lash_tele_s", 0.9)),
					float(a.get("lash_mult", 1.6)), "stun", float(a.get("lash_stun_s", 0.6)), "drowned_tendrils")
	return false
