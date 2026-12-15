class_name FloaterState
extends RefCounted
## Objet flottant qu'on peut pousser et toucher. À l'étape 1a : cible d'entraînement.
## Les barils de l'étape 1b reprendront ce modèle.

var id: int = 0
var home: Vector2 = Vector2.ZERO
var pos: Vector2 = Vector2.ZERO
var prev_pos: Vector2 = Vector2.ZERO
var vel: Vector2 = Vector2.ZERO
var hp: float = 0.0
var active: bool = true
var respawn_timer: float = 0.0
