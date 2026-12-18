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
	if Dialogue.actif or Transition.occupe:
		return
	var defi: String = get_parent().minijeu_nom
	var preuve: String = GameState.PREUVES[defi]
	var remise := "remis_" + defi
	if GameState.a_drapeau(remise):
		await Dialogue.jouer(dialogue_apres, image)
	elif GameState.a_objet(preuve):
		await Dialogue.dire(nom_affiche, "Tu me donnes la preuve : " + preuve + ". Merci !", image)
		GameState.inventaire.erase(preuve)
		GameState.poser_drapeau(remise)
		get_parent()._maj_hud()
		await Dialogue.jouer(dialogue_apres, image)
		if defi == "clicker" and GameState.minijeux[defi]["score"] >= (5 if GameState.difficile else 4):
			GameState.ajouter_objet("Graine de baobab dorée")
			await Dialogue.dire(nom_affiche, "Tous ces fruits ! Tiens, cette graine de baobab dorée est pour toi. Garde le secret !", image)
	else:
		await Dialogue.jouer(dialogue_id, image)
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
