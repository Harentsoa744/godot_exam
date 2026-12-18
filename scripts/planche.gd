class_name Planche
extends Node2D
## Une planche du marché (scène elements/planche.tscn).
## Intacte -> rouge (quand le joueur la touche) -> trou (après delai_chute).
## Les images (bois, diagonale, cadre, clous) sont des nœuds de la scène.

enum { INTACTE, ROUGE, TROU, JAUNE }

@export var delai_chute := 0.5   # secondes entre le rouge et la disparition
@export var couleur_intacte := Color("b9854c")
@export var couleur_rouge := Color("d63b2f")

var etat := INTACTE
var _chrono := 0.0

@onready var bois: ColorRect = $Bois
@onready var diagonale: Line2D = $Diagonale
@onready var cadre: Line2D = $Cadre


func _ready() -> void:
	_maj()


## Le joueur marche dessus : une planche intacte devient rouge.
func toucher() -> void:
	if etat != INTACTE:
		return
	etat = ROUGE
	_chrono = delai_chute
	_maj()


## À appeler à chaque image : une planche rouge finit par tomber.
func avancer(delta: float) -> void:
	if etat != ROUGE and etat != JAUNE:
		return
	_chrono -= delta
	if _chrono <= 0.0:
		etat = TROU
		_maj()


func _maj() -> void:
	visible = etat != TROU
	var couleur := couleur_intacte if etat == INTACTE else couleur_rouge
	if etat == JAUNE:
		couleur = Color("ffdc25")
	var ombre := couleur.darkened(0.35)
	bois.color = couleur
	diagonale.default_color = ombre
	cadre.default_color = ombre

func avertir() -> void:
	etat = JAUNE
	_chrono = 2.0
	_maj()
