## BattleShot: one projectile in flight in a BattleSim (an Archer's arrow, a
## Mage's orb, a priest's bolt). Plain data, stepped by BattleSim._step_shots()
## and drawn by the battle view. A "shot" homes on its target and hits only it;
## a "blast" flies to its target and explodes on everyone of the other side
## within `splash`. If the target dies first the shot flies on to the target's
## last position: a shot then fizzles, a blast still explodes. Its damage is
## reserved on the target while it flies (BattleUnit.incoming; overkill
## reservation) and released when it lands.
class_name BattleShot
extends RefCounted

## The unit that fired it (may die while it flies; it still gets the credit).
var src: BattleUnit = null
## The unit it flies at.
var dst: BattleUnit = null
## Position now (px).
var pos: Vector2 = Vector2.ZERO
## Position at the start of the last tick (px; the view interpolates).
var prev_pos: Vector2 = Vector2.ZERO
## Where it flies once `dst` is dead (dst's last position, px).
var aim: Vector2 = Vector2.ZERO
## Speed (px/s).
var speed: float = 300.0
## Damage on landing (HP, before the resolver's multipliers).
var damage: float = 0.0
## Blast radius (px); 0 = a single-target shot.
var splash: float = 0.0
## Damage reserved on dst while it flies (released on landing).
var reserved: float = 0.0
## SpriteData key of its art.
var sprite: String = ""
## False once it has landed or fizzled (the sim drops it the next tick).
var alive: bool = true
