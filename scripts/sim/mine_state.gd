class_name MineState
extends RefCounted
## Mine larguée derrière un navire : s'arme après un instant, explose au contact.

var id: int = 0
var author: int = -1
var pos: Vector2 = Vector2.ZERO
var prev_pos: Vector2 = Vector2.ZERO
var vel: Vector2 = Vector2.ZERO
var arm: float = 1.0
var born_tick: int = 0
