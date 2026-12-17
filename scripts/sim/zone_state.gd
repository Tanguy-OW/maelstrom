class_name ZoneState
extends RefCounted
## Zone posée sur l'eau : feu grégeois, nappe d'huile, fumée, nuage de soufre.

var id: int = 0
## "feu", "huile", "fumee" ou "soufre".
var kind: String = ""
var author: int = -1
var pos: Vector2 = Vector2.ZERO
var radius: float = 1.0
var life: float = 1.0
var max_life: float = 1.0
## Délai avant qu'elle agisse (l'huile laisse le temps à son poseur de s'éloigner).
var arm: float = 0.0
## Huile enflammée : secondes de feu restantes (0 = pas en feu).
var burning: float = 0.0
