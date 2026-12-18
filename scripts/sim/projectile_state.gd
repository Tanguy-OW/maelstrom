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
## "boulet" (bordée de base), "bordee" (arme « bordées »), "javelot", "couleuvrine" (un gros boulet qui repousse), "rame" (boulets ramés :
## ralentit) ou "canon" (canon avant).
var kind: String = "boulet"
var damage: float = 7.0
