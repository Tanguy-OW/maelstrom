class_name SupplyState
extends RefCounted
## Caisse qui flotte à un endroit fixe : boulets (remplit la réserve) ou objet.

var id: int = 0
## "boulets" ou "objet".
var kind: String = "boulets"
## Pour un objet : "flammes", "reparation", "vitesse" ou "bouclier".
var item: String = ""
var pos: Vector2 = Vector2.ZERO
var active: bool = true
var timer: float = 0.0
