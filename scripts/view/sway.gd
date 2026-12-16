class_name Sway
extends Node3D
## Balancement lent (tentacules, algues) : purement visuel.

var phase := 0.0
var amount := 0.12
var speed := 1.1


func _process(_delta: float) -> void:
	var t := Time.get_ticks_msec() * 0.001 * speed + phase
	rotation = Vector3(sin(t) * amount, sin(t * 0.7) * amount * 0.6, cos(t * 0.9) * amount)
