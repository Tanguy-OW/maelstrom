class_name ProjectileState
extends RefCounted

var id: int = 0
## Place du joueur qui a tiré.
var author: int = -1
var pos: Vector2 = Vector2.ZERO
var prev_pos: Vector2 = Vector2.ZERO
var vel: Vector2 = Vector2.ZERO
var life: float = 0.0
var max_life: float = 0.0
## Boulet ramé : ralentit la cible touchée.
var chain: bool = false
