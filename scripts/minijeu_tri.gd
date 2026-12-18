extends Minijeu
## Minijeu modèle : le Tri.
## Dix objets arrivent un par un au centre. Flèche gauche (ou Q) : bac de gauche.
## Flèche droite (ou D) : bac de droite. Il faut au moins SEUIL bons tris.
##
## Les éléments sont des nœuds de minijeu_tri.tscn : BacGauche, BacDroit
## (avec leur Libelle), Objet (Cercle + Tache), Info, Aide.
## À adapter : libellés et couleurs (panneau Inspecteur), images des objets,
## nombre d'objets, seuil de réussite, retours visuels et sonores.

const TOTAL := 10
const SEUIL := 7

@export var libelle_gauche := "Mûrs"
@export var libelle_droite := "Abîmés"
@export var couleur_gauche := Color("76B729")
@export var couleur_droite := Color("C0392B")

var _numero := 0
var _score := 0
var _categorie := 0
var _actif := false

@onready var bac_gauche: ColorRect = $BacGauche
@onready var bac_droit: ColorRect = $BacDroit
@onready var cercle: Polygon2D = $Objet/Cercle
@onready var tache: Polygon2D = $Objet/Tache
@onready var _label_info: Label = $Info


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("F3EFE6"))
	bac_gauche.color = couleur_gauche
	bac_droit.color = couleur_droite
	$BacGauche/Libelle.text = libelle_gauche
	$BacDroit/Libelle.text = libelle_droite
	_nouvel_objet()
	_actif = true


func _unhandled_input(event: InputEvent) -> void:
	if not _actif:
		return
	if event.is_action_pressed("gauche"):
		_trier(0)
	elif event.is_action_pressed("droite"):
		_trier(1)


func _trier(cote: int) -> void:
	if cote == _categorie:
		_score += 1
		retour_succes()
	else:
		retour_echec()
	_numero += 1
	if _numero >= TOTAL:
		_actif = false
		_label_info.text = "Terminé"
		terminer(_score >= SEUIL, _score)
	else:
		_nouvel_objet()


func _nouvel_objet() -> void:
	_categorie = randi() % 2
	_label_info.text = "Objet %d / %d     Score : %d" % [_numero + 1, TOTAL, _score]
	var couleur := couleur_gauche if _categorie == 0 else couleur_droite
	cercle.color = couleur
	tache.visible = _categorie == 1
	tache.color = couleur.darkened(0.45)


## Retours à compléter pendant la séance « game feel » :
## tween, son, particules, secousse de caméra...
func retour_succes() -> void:
	pass


func retour_echec() -> void:
	pass
