class_name PlayerCommand
extends RefCounted
## Ce qu'un joueur demande pendant un tick. Manettes, clavier et bots produisent
## exactement ce paquet ; plus tard, le réseau transmettra ce même paquet.

## Direction voulue dans le monde (longueur 0 à 1).
var move: Vector2 = Vector2.ZERO
var fire_left: bool = false
var fire_right: bool = false
## Bouton A enfoncé à ce tick-ci (front montant). Grappin à partir de l'étape 1b.
var action_pressed: bool = false
## Bouton B (front montant) : larguer une mine.
var mine_pressed: bool = false
## Bouton X (front montant) : utiliser l'objet ramassé.
var item_pressed: bool = false
