class_name PlayerCommand
extends RefCounted
## Ce qu'un joueur demande pendant un tick. Manettes, clavier et bots produisent
## exactement ce paquet ; plus tard, le réseau transmettra ce même paquet.

## Direction voulue dans le monde (longueur 0 à 1).
var move: Vector2 = Vector2.ZERO
var fire_left: bool = false
var fire_right: bool = false
## Bouton A (avant) : appuyé à ce tick-ci, et tenu.
var front_pressed: bool = false
var front_held: bool = false
## Bouton B (arrière) : appuyé à ce tick-ci, et tenu.
var rear_pressed: bool = false
var rear_held: bool = false
