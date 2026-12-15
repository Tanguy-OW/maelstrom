class_name GameConfig
extends Resource
## Tous les réglages du jeu, en un seul endroit (bible, section 3).
## Les valeurs sont des hypothèses de départ, à mesurer en jeu.

@export_group("Navire")
@export var ship_max_speed: float = 10.0
@export var ship_accel: float = 16.0
@export var ship_decel: float = 10.0
@export var ship_turn_rate_deg: float = 180.0
## Part du virage disponible à l'arrêt (le reste vient avec la vitesse).
@export var ship_turn_at_rest: float = 0.55
## Amortissement de la glissade latérale (1/s) : plus bas = plus de dérive.
@export var ship_lateral_grip: float = 5.0
## Demi-longueur du segment central de la coque (capsule).
@export var ship_half_length: float = 1.0
@export var ship_radius: float = 0.68
@export var ship_hull: float = 100.0
@export var ship_respawn_delay: float = 3.0
@export var spawn_invulnerability: float = 2.0
@export var input_deadzone: float = 0.2

@export_group("Bordées")
@export var cannon_cooldown: float = 1.5
@export var cannon_balls: int = 3
@export var cannon_ball_damage: float = 7.0
@export var cannon_range: float = 14.0
@export var cannon_ball_speed: float = 23.0
@export var cannon_spread_deg: float = 4.0
@export var cannon_inherit_velocity: float = 0.5
@export var cannon_recoil: float = 0.8
@export var ball_radius: float = 0.2
@export var ball_knockback: float = 0.35

@export_group("Collisions")
@export var ram_damage_threshold: float = 4.0
@export var ram_damage_per_speed: float = 2.5
@export var ram_damage_max: float = 10.0
@export var ram_immunity: float = 0.5
@export var restitution: float = 0.35

@export_group("Cibles d'entraînement")
@export var target_radius: float = 0.9
@export var target_hp: float = 42.0
@export var target_respawn: float = 3.0
## Masse d'une cible par rapport à un navire.
@export var target_mass_ratio: float = 0.35
@export var target_damping: float = 1.5

@export_group("Arène")
@export var arena_width: float = 64.0
@export var arena_height: float = 36.0

@export_group("Simulation")
@export var tick_rate: int = 60
