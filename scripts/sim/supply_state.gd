class_name SupplyState
extends RefCounted
## Caisse qui flotte à un endroit fixe. Sa couleur dit sa catégorie ; l'arme qu'elle
## contient est tirée au hasard au moment où on la ramasse.

var id: int = 0
## "flancs" (arme principale) ou "secondaire" (arme d'avant ou d'arrière). Les anciennes
## sortes ("arriere", "avant", "soin") restent comprises, pour les essais.
var kind: String = "soin"
## L'arme sortie de la caisse au dernier ramassage.
var item: String = ""
var pos: Vector2 = Vector2.ZERO
var active: bool = true
var timer: float = 0.0
