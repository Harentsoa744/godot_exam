class_name Pnj
extends Interactif
## Personnage non joueur. Une pression sur E lance son dialogue.
##
## dialogue_id    : dialogue joué par défaut (identifiant dans dialogues.json)
## dialogue_apres : dialogue joué quand le drapeau « drapeau_apres » est posé
##                  (par exemple après la réussite d'un minijeu)

@export var nom_affiche := "PNJ"
@export var dialogue_id := ""
@export var dialogue_apres := ""
@export var drapeau_apres := ""
@export var couleur := Color("E4572E")


func interagir() -> void:
	var id := dialogue_id
	if dialogue_apres != "" and GameState.a_drapeau(drapeau_apres):
		id = dialogue_apres
	if id != "":
		await Dialogue.jouer(id, image)
		if not GameState.a_drapeau(drapeau_apres):
			get_parent().lancer_minijeu()


@export var apparence := "marchand"
@onready var image = load("res://art/" + apparence + ".png")
var souffle := 0.0
func _process(delta):
	souffle += delta * 3.2
	queue_redraw()

func _draw() -> void:
	draw_texture_rect_region(image, Rect2(-36,-50 + round(sin(souffle)*2),72,72 - round(sin(souffle)*2)),Rect2(0,0,64,64))
	_dessiner_invite()
