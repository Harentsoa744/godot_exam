class_name ObjetCase
extends Sprite2D
## Un objet posé sur une planche du marché (preuve, fruit ou cage).
## Scène : elements/objet_case.tscn. L'image est choisie avec configurer().

const TAILLE_MAX := 60.0

var nom := ""


func configurer(nom_objet: String) -> void:
	nom = nom_objet
	texture = load("res://art/" + nom + ".png")
	scale = Vector2.ONE * (TAILLE_MAX / maxf(texture.get_width(), texture.get_height()))
