class_name ShellState
extends RefCounted
## Projectile en cloche : obus de mortier, baril de soufre ou appât à kraken.
## Il part du navire et tombe sur un point fixe après un temps de vol.

var id: int = 0
var author: int = -1
var origin: Vector2 = Vector2.ZERO
var target: Vector2 = Vector2.ZERO
var time: float = 0.0
var flight: float = 1.0
## "mortier", "soufre" ou "appat".
var kind: String = "mortier"
## Appât : temps de vol jusqu'à l'eau ; le tentacule frappe à la fin de flight.
var land: float = 1.0
