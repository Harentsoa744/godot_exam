class_name Rondin
extends Node2D
## Un rondin de la rivière (scène elements/rondin.tscn).
## Il glisse le long de sa voie ; certains portent un cœur (nœud « Coeur »).
##
## ZONE DE MARCHE : le nœud ZoneMarche/Forme (un rectangle) définit où le
## personnage peut se tenir sur le rondin. Ouvrez rondin.tscn, sélectionnez
## « Forme » et changez sa taille / sa position avec la souris : ça s'applique
## aux 24 rondins. Seule une forme rectangulaire est prise en compte.

var vitesse := 0.0
var coeur: Sprite2D

@onready var forme: CollisionShape2D = $ZoneMarche/Forme


func _ready() -> void:
	coeur = get_node_or_null("Coeur")


## Vrai si le point (en coordonnées globales) est dans la zone de marche.
func contient(point: Vector2) -> bool:
	var rect := forme.shape as RectangleShape2D
	if rect == null:
		return false
	var local := forme.to_local(point)
	var moitie := rect.size / 2.0
	return absf(local.x) < moitie.x and absf(local.y) < moitie.y


func a_coeur() -> bool:
	return coeur != null


## Retire le cœur (ramassé par le joueur, ou absent sur ce rondin).
func retirer_coeur() -> void:
	if coeur != null:
		coeur.queue_free()
		coeur = null
