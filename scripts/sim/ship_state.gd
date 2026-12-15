class_name ShipState
extends RefCounted
## État d'un navire dans la simulation. L'affichage le lit, il n'y écrit jamais.

var id: int = 0
## Place du joueur (0 à 3), qui donne sa couleur et sa figure de proue.
var slot: int = 0
var pos: Vector2 = Vector2.ZERO
var prev_pos: Vector2 = Vector2.ZERO
var vel: Vector2 = Vector2.ZERO
## Cap en radians. 0 = vers la droite de l'écran, PI/2 = vers le bas.
var heading: float = 0.0
var prev_heading: float = 0.0
var hull: float = 100.0
var cd_left: float = 0.0
var cd_right: float = 0.0
var invuln: float = 0.0
var alive: bool = true
var respawn_timer: float = 0.0
var spawn_pos: Vector2 = Vector2.ZERO
var spawn_heading: float = 0.0
var last_damage_author: int = -1


func forward() -> Vector2:
	return Vector2(cos(heading), sin(heading))


## Bâbord : la gauche du navire quand on regarde vers sa proue.
func left() -> Vector2:
	var f := forward()
	return Vector2(f.y, -f.x)


func stern_point(half_length: float) -> Vector2:
	return pos - forward() * half_length


func bow_point(half_length: float) -> Vector2:
	return pos + forward() * half_length
