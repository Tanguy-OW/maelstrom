class_name FloaterState
extends RefCounted
## Baril de poudre flottant : on le pousse, on le remorque au grappin, un tir le fait sauter.

var id: int = 0
var home: Vector2 = Vector2.ZERO
var pos: Vector2 = Vector2.ZERO
var prev_pos: Vector2 = Vector2.ZERO
var vel: Vector2 = Vector2.ZERO
var hp: float = 0.0
var active: bool = true
var respawn_timer: float = 0.0
## Baril de poudre : dernier joueur à l'avoir touché, et mèche allumée (secondes avant l'explosion, -1 éteinte).
var last_author: int = -1
var fuse: float = -1.0
var siphon_cd: float = 0.0
