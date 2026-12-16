class_name ShellState
extends RefCounted
## Obus de mortier : part du navire, tombe sur un point fixe après un temps de vol.

var id: int = 0
var author: int = -1
var origin: Vector2 = Vector2.ZERO
var target: Vector2 = Vector2.ZERO
var time: float = 0.0
var flight: float = 1.0
