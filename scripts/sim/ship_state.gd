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
## Le dernier adversaire qui a touché ce navire, et quand (en secondes de manche).
var last_enemy_author: int = -1
var last_enemy_time: float = -100.0
## Les trois places d'armes ("" = vide) et leurs munitions (coups, ou secondes
## pour les armes qu'on tient). Sans arme de flanc, on a la petite bordée de base.
var rear: String = ""
var rear_ammo: float = 0.0
var main: String = ""
var main_ammo: float = 0.0
var front: String = ""
var front_ammo: float = 0.0
var rear_cd: float = 0.0
var front_cd: float = 0.0
## Arme tenue en action à ce tick (feu, mur, fumée, charge), pour l'affichage.
var rear_on: bool = false
var front_on: bool = false
## Effets subis : immobilisé (grappin), perte de contrôle (soufre), protection
## contre ces deux effets, brûlure, glissade (huile), aveuglé (fumée), ralenti (ramés).
var held: float = 0.0
var stun: float = 0.0
var cc_immune: float = 0.0
var burn: float = 0.0
var burn_author: int = -1
var oil: float = 0.0
var blind: float = 0.0
var slow: float = 0.0
## Grappin : le câble en cours (cible = place d'un navire, ou -1).
var hook_target: int = -1
## Point fixe accroché (pied du kraken, rocher) quand hook_anchor_on.
var hook_anchor: Vector2 = Vector2.ZERO
var hook_anchor_on: bool = false
## Baril remorqué au grappin (id du flotteur, -1 aucun), et longueur du câble.
var hook_floater: int = -1
var hook_len: float = 0.0
var hook_time: float = 0.0
## Amarre lancée sans grappin (sur une bitte) : elle lâche seule au bout de moor_time.
var moored: bool = false
## Dans un port de réparation (index, -1 dehors), et horloge des « +1 » de coque.
var dock: int = -1
var repair_clock: float = 0.0
## Siphon : délai avant d'en reprendre un.
var siphon_cd: float = 0.0
## Jets de feu en cours (flammes), pour l'affichage.
var jet_left: bool = false
var jet_right: bool = false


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
