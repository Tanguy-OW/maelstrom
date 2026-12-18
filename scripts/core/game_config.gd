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
## Barils de poudre : un tir ou le feu allume la mèche (2 s, décision de Tanguy du 18 déc.) ;
## on a le temps de fuir, ou de pousser le baril vers un autre. Pris dans une explosion,
## un baril saute après barrel_chain_fuse : la chaîne se voit, un baril après l'autre.
@export var target_hp: float = 8.0
@export var target_respawn: float = 9.0
@export var barrel_fuse: float = 2.0
@export var barrel_chain_fuse: float = 0.35
@export var barrel_fire_fuse: float = 2.0
@export var barrel_blast: float = 3.6
@export var barrel_damage: float = 30.0
@export var barrel_knockback: float = 11.0
## Un baril qui file plus vite que ça contre une coque saute.
@export var barrel_impact_speed: float = 8.0
## Masse d'une cible par rapport à un navire.
@export var target_mass_ratio: float = 0.35
@export var target_damping: float = 1.5

@export_group("Arène")
## Agrandissement de toutes les cartes (Tanguy, 18 déc. : « les cartes sont vraiment trop
## petites »). Les navires gardent leur taille ; tout le décor s'écarte et grandit.
@export var arena_scale: float = 1.35
@export var arena_width: float = 64.0
@export var arena_height: float = 36.0

@export_group("Simulation")
@export var tick_rate: int = 60

@export_group("Caisses")
@export var supply_radius: float = 1.1
## Secondes avant qu'une caisse réapparaisse : armes, et caisse blanche de réparation.
@export var weapon_respawn: float = 8.0
@export var repair_respawn: float = 20.0
@export var repair_amount: float = 25.0
## Munitions d'une arme ramassée : coups, ou secondes pour les armes qu'on tient.
@export var weapon_shots: int = 10
@export var weapon_seconds: float = 10.0

@export_group("Bordée de base")
## Sans arme de flanc : un boulet de chaque côté, lent à recharger.
@export var base_cooldown: float = 2.0
@export var base_damage: float = 9.0

@export_group("Éperon")
## Part des dégâts prise par l'attaquant quand sa proue frappe le flanc de l'autre.
@export var ram_attacker_share: float = 0.33

@export_group("Flancs")
## Bordées : trois boulets en éventail, faibles, longue portée.
@export var bordee_damage: float = 6.0
@export var bordee_range: float = 18.0
@export var bordee_fan_deg: float = 7.0
## Javelots : un seul trait, rapide et précis.
@export var javelin_damage: float = 11.0
@export var javelin_speed: float = 30.0
@export var javelin_range: float = 16.0
@export var javelin_cooldown: float = 0.7
## Boulets ramés : faibles, ralentissent la cible.
## Couleuvrine (caisse ivoire) : un seul gros boulet, lent à recharger, qui fait mal et repousse fort.
@export var culverin_damage: float = 24.0
@export var culverin_cooldown: float = 2.6
@export var culverin_speed: float = 26.0
@export var culverin_range: float = 20.0
@export var culverin_knockback: float = 6.0
@export var culverin_recoil: float = 2.5
@export var culverin_shots: int = 6
@export var chain_damage: float = 5.0
@export var chain_cooldown: float = 1.2
@export var chain_slow_time: float = 4.0
@export var chain_slow_factor: float = 0.4
## Flammes : jet continu, très courte portée.
@export var flames_length: float = 5.0
@export var flames_width: float = 2.4
@export var flames_dps: float = 20.0
## Mortier : obus en cloche sur le flanc, qui tombe après un temps de vol.
@export var mortar_range: float = 15.0
@export var mortar_flight: float = 1.1
@export var mortar_blast: float = 3.4
@export var mortar_damage: float = 26.0
@export var mortar_cooldown: float = 1.6

@export_group("Arrière")
@export var mine_arm_time: float = 1.0
@export var mine_radius: float = 0.55
@export var mine_blast: float = 3.2
@export var mine_damage: float = 26.0
@export var mines_per_player: int = 3
@export var mine_knockback: float = 7.0
@export var mine_cooldown: float = 0.5
## Feu grégeois : traînée de petites flaques de feu ; on brûle encore après.
@export var fire_radius: float = 1.15
@export var fire_life: float = 4.0
@export var fire_dps: float = 7.0
@export var burn_time: float = 3.0
@export var burn_dps: float = 4.0
## Mur : arrête les tirs qui viennent de l'arrière, mais ralentit.
@export var wall_width: float = 3.4
@export var wall_speed: float = 0.8
## Nappe d'huile : glissade, et s'embrase au contact du feu.
@export var oil_radius: float = 2.0
@export var oil_life: float = 14.0
@export var oil_arm: float = 0.8
@export var oil_time: float = 2.5
@export var oil_per_player: int = 3
@export var oil_cooldown: float = 0.8
## Fumée : ceux qui sont dedans tirent au hasard.
@export var smoke_radius: float = 2.7
@export var smoke_life: float = 4.0
@export var smoke_spread_deg: float = 12.0

@export_group("Avant")
## Bélier : charge (vitesse) et gros dégâts de proue ; le choc abîme aussi son navire.
@export var charge_speed: float = 1.6
@export var charge_damage: float = 22.0
@export var charge_self: float = 0.25
## Canon avant : un boulet droit devant.
@export var bow_damage: float = 12.0
@export var bow_range: float = 16.0
@export var bow_cooldown: float = 0.9
## Grappin : immobilise la cible, et le tireur, quelques secondes.
@export var hook_range: float = 10.0
@export var hook_cooldown: float = 1.0
@export var hook_max_time: float = 3.0
@export var hook_break_distance: float = 14.0
@export var hook_max_on_target: int = 2
## Le câble se raccourcit : il tire la cible (ou un baril) vers le tireur.
@export var hook_reel_speed: float = 5.0
@export var hook_min_len: float = 3.2
## Soufre : baril lancé devant, nuage qui fait tourner en rond.
@export var sulfur_range: float = 7.0
@export var sulfur_flight: float = 0.6
@export var sulfur_radius: float = 2.8
@export var sulfur_cloud: float = 1.2
@export var sulfur_time: float = 4.0
@export var sulfur_cooldown: float = 1.2
## Après un grappin ou du soufre, on ne peut plus le subir pendant ce temps.
@export var cc_immunity: float = 3.0
## Un naufrage sans auteur adverse (kraken automatique, son propre baril, un équipier) compte
## pour le dernier adversaire qui a touché la victime dans ces secondes-là.
@export var kill_credit_window: float = 5.0
## Prolongation : au plus tant de secondes, puis la manche s'arrête sur une égalité.
@export var overtime_max: float = 30.0
## Appât à kraken : il tombe, des bulles, puis un tentacule frappe tout le monde.
@export var bait_range: float = 8.0
@export var bait_flight: float = 0.5
@export var bait_delay: float = 1.0
@export var bait_radius: float = 2.6
@export var bait_damage: float = 30.0
@export var bait_cooldown: float = 1.5
## Baie du Kraken : le kraken frappe de lui-même là où les navires se pressent.
## Des bulles l'annoncent ; on a le temps de s'écarter.
## Réglage d'essai (touche F2) : le kraken frappe-t-il de lui-même ? Les points sensibles restent.
@export var kraken_auto: bool = true
@export var kraken_first: float = 12.0
@export var kraken_period: float = 14.0
@export var kraken_warn: float = 2.0
## Les points sensibles, au bout des six bras : un tir dessus et le kraken frappe
## l'ennemi le plus proche de ce bras, au crédit du tireur. Puis le bras se rendort.
@export var kraken_lure_warn: float = 1.5
@export var kraken_lure_rest: float = 20.0
@export var kraken_lure_range: float = 16.0
## Bittes d'amarrage : sans arme d'avant, A lance une amarre sur la bitte la plus proche
## (à moins de moor_range) et le navire pivote autour, le temps de moor_time.
@export var moor_range: float = 7.5

## Lagon des Marées. La mer reste haute tide_high secondes (dont tide_warn d'alerte),
## descend en tide_move, reste basse tide_low, remonte en tide_move. À marée basse les bancs
## de sable sortent (obstacles) et les siphons s'ouvrent : on plonge dans l'un, on ressort
## par son jumeau, de l'autre côté de la barre.
@export var tide_high: float = 26.0
@export var tide_warn: float = 4.0
@export var tide_move: float = 3.0
@export var tide_low: float = 16.0
## Aspiration vers un siphon ouvert (unités/s² au bord de la zone d'appel).
@export var siphon_pull: float = 5.0
## Pendant que la mer descend, poussée (unités/s²) qui fait glisser hors des bancs.
@export var tide_slide: float = 16.0
## Temps avant de pouvoir reprendre un siphon.
@export var siphon_cooldown: float = 3.0
@export var moor_time: float = 2.5
## Ports de réparation : on y reprend lentement de la coque, à condition d'y rester presque immobile.
@export var dock_repair: float = 2.5
@export var dock_max_speed: float = 3.0

@export_group("Manches")
@export var match_time: float = 180.0
## Naufrages pour gagner : chacun pour soi, et par équipe.
@export var ffa_target: int = 7
@export var team_target: int = 8
## Part des dégâts qu'on inflige à un équipier.
@export var friendly_fire: float = 0.5

@export_group("Roi de la colline")
@export var hill_radius: float = 6.5
## Secondes avant que l'Œil change de place, et secondes de présence pour gagner.
@export var hill_move: float = 30.0
@export var hill_target: int = 30

@export_group("Pont-levis")
## Secondes pendant lesquelles le pont-levis reste levé (canal ouvert).
@export var drawbridge_open: float = 24.0
## Secondes pendant lesquelles il reste baissé (canal fermé).
@export var drawbridge_closed: float = 16.0
## Durée de la manœuvre (descente ou montée).
@export var drawbridge_move: float = 2.5
## Avertissement (cloche, lanternes rouges) avant la descente.
@export var drawbridge_warn: float = 4.0

@export_group("Course")
## Tours de baie pour gagner, durée maximale de la course, et compte à rebours du départ.
@export var race_laps: int = 5
@export var race_time: float = 240.0
@export var race_countdown: float = 3.0

@export_group("Capture du drapeau")
## Coffres rapportés pour gagner, durée de la manche, retour seul d'un coffre tombé,
## et vitesse de celui qui porte un coffre (il est chargé).
@export var flag_target: int = 3
@export var flag_time: float = 300.0
@export var flag_return: float = 20.0
@export var flag_carrier_speed: float = 0.85
@export var flag_touch: float = 1.9
