## Einherjar (the Hall of the Slain; Necropathy / Gravewatch norse/einherjar: the
## gold-lit heroes of the hall rise once more when they fall): the first lethal
## blow leaves it standing at rise_hp of its max HP. It rides the ONE death-
## prevention path, the reassembly that Synergies.prevent_death() reads from
## u.vars "reassemble" (the Bone kinship's key; it emits "reassemble").
## trait_args: rise_hp (share of max HP it rises with, 0..1).
extends EnemyTrait


func setup(_sim: BattleSim, u: BattleUnit) -> void:
	u.vars["reassemble"] = float(u.kit_args.get("rise_hp", 0.5))
