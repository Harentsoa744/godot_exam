extends Minijeu
## La réserve du marché : chaque planche touchée devient rouge puis disparaît.
## Il faut ramasser les trois preuves du voleur, puis atteindre la cage.
##
## Tous les éléments visibles sont des nœuds de scenes/minijeux/clicker.tscn :
##   Decor, Planches (grille de scènes elements/planche.tscn), Objets, Joueur,
##   Compteur, Panneau (Info, Illustration, Bouton), Musique, Sons.

const COLONNES := 13
const LIGNES := 7
const TAILLE := 80.0
const PREUVES := ["gant", "masque", "levier"]
const FRUITS := ["banane", "mangue", "tomate", "ananas"]
const OBJET_SCENE := preload("res://scenes/minijeux/elements/objet_case.tscn")

@export var vitesse := 260.0
@export var titre := "La réserve du marché"
@export_multiline var consigne := "Flèches ou ZQSD. Chaque planche touchée devient rouge puis tombe.\nRamasse le gant, le masque et le levier, puis rejoins la cage."

var cases: Array[Planche] = []
var objets := {}  # numéro de planche -> ObjetCase
var preuves := 0
var fruits := 0
var actif := false
var animation := 0.0
var _origine := Vector2.ZERO

@onready var planches: Node2D = $Planches
@onready var noeud_objets: Node2D = $Objets
@onready var joueur: Sprite2D = $Joueur
@onready var compteur: Label = $Compteur
@onready var panneau: Panel = $Panneau
@onready var info: Label = $Panneau/Info
@onready var illustration: Sprite2D = $Panneau/Illustration
@onready var bouton: Button = $Panneau/Bouton
@onready var musique: AudioStreamPlayer = $Musique


var _titre_label: Label


func _ready() -> void:
	musique.stream.loop = true

	# Les planches sont rangées d'après leur position dans la grille.
	_origine = planches.position
	cases.resize(COLONNES * LIGNES)
	for noeud in planches.get_children():
		if noeud is Planche:
			var colonne := int(noeud.position.x / TAILLE)
			var ligne := int(noeud.position.y / TAILLE)
			cases[ligne * COLONNES + colonne] = noeud

	# Les preuves sont réparties dans trois coins, les fruits ailleurs.
	var coins := [0, COLONNES - 1, (LIGNES - 1) * COLONNES, LIGNES * COLONNES - 1]
	coins.shuffle()
	for i in PREUVES.size():
		_poser_objet(coins[i], PREUVES[i])
	for i in 6:
		_poser_objet(_case_libre(), FRUITS.pick_random())
	_maj_compteur()

	preparer_nuit()
	consigne += "\nAprès 5 s, seule ta lampe éclaire le sol."
	if GameState.difficile:
		consigne += " Les planches jaunes vont tomber !"
	_titre_label = Style.ajouter_titre(info, titre, Style.ORANGE)
	info.text = consigne
	bouton.pressed.connect(_action)


func _action() -> void:
	if _termine:
		if GameState.minijeu_reussi(nom_minijeu):
			bouton.disabled = true
			retour()
		else:
			get_tree().reload_current_scene()
	else:
		panneau.hide()
		await _compte_a_rebours()
		actif = true
		musique.play()


## Affiche 3, 2, 1, Go ! au centre de l'écran avant le début de la partie.
func _compte_a_rebours() -> void:
	var couche := CanvasLayer.new()
	couche.layer = 20
	add_child(couche)
	var chiffre := Label.new()
	couche.add_child(chiffre)
	chiffre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	chiffre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	chiffre.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	chiffre.pivot_offset = get_viewport_rect().size / 2
	for texte in ["3", "2", "1", "Go !"]:
		var dernier: bool = texte == "Go !"
		Style.appliquer_titre(chiffre, Style.ORANGE if dernier else Style.JAUNE, 110 if dernier else 160)
		chiffre.add_theme_constant_override("outline_size", 16)
		chiffre.text = texte
		chiffre.scale = Vector2.ONE * 1.6
		chiffre.create_tween().tween_property(chiffre, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if dernier:
			_jouer_son("bonus")
		await get_tree().create_timer(0.8).timeout
	couche.queue_free()


## Numéro de la planche située sous une position.
func _case_sous(pos: Vector2) -> int:
	var c := Vector2i(((pos - _origine) / TAILLE).floor())
	c = c.clamp(Vector2i.ZERO, Vector2i(COLONNES - 1, LIGNES - 1))
	return c.y * COLONNES + c.x


func _physics_process(delta: float) -> void:
	if not actif:
		return
	var direction := Input.get_vector("gauche", "droite", "haut", "bas")
	var limite := _origine + Vector2(COLONNES, LIGNES) * TAILLE
	joueur.position = (joueur.position + direction * vitesse * delta).clamp(_origine + Vector2.ONE, limite - Vector2.ONE)
	_animer(direction, delta)
	avancer_nuit(delta)

	# Les planches rouges finissent par tomber.
	for planche in cases:
		planche.avancer(delta)

	var sous := _case_sous(joueur.position)
	cases[sous].toucher()

	if cases[sous].etat == Planche.TROU:
		_conclure(false)
	elif objets.has(sous):
		_ramasser(sous)


func _poser_objet(case_objet: int, nom: String) -> void:
	var objet: ObjetCase = OBJET_SCENE.instantiate()
	objet.configurer(nom)
	objet.position = _origine + Vector2(case_objet % COLONNES + 0.5, case_objet / COLONNES + 0.5) * TAILLE
	noeud_objets.add_child(objet)
	objets[case_objet] = objet


## Une planche intacte, sans objet et différente de celle du joueur.
func _case_libre() -> int:
	var libres: Array[int] = []
	for i in cases.size():
		if cases[i].etat == Planche.INTACTE and not objets.has(i) and i != _case_sous(joueur.position):
			libres.append(i)
	return -1 if libres.is_empty() else libres.pick_random()


func _ramasser(case_objet: int) -> void:
	var nom: String = objets[case_objet].nom
	objets[case_objet].queue_free()
	objets.erase(case_objet)
	if nom == "cage":
		_conclure(true)
		return
	etincelles(joueur.position)
	accent(compteur)
	_jouer_son("bonus")
	if nom in PREUVES:
		preuves += 1
		if preuves == PREUVES.size():
			var case_cage := _case_libre()
			if case_cage >= 0:
				_poser_objet(case_cage, "cage")
	else:
		fruits += 1
	_maj_compteur()


func _maj_compteur() -> void:
	compteur.text = "Preuves %d / 3     Fruits %d" % [preuves, fruits]
	if preuves == PREUVES.size():
		compteur.text += "     Rejoins la cage !"


func _jouer_son(nom: String) -> void:
	get_node("Sons/" + nom).play()


## Planche de sprites : une ligne par direction (bas, gauche, droite, haut).
func _animer(direction: Vector2, delta: float) -> void:
	var ligne := joueur.frame / 5
	if direction == Vector2.ZERO:
		joueur.frame = ligne * 5
		return
	if absf(direction.x) > absf(direction.y):
		ligne = 2 if direction.x > 0 else 1
	else:
		ligne = 0 if direction.y > 0 else 3
	animation += delta * 8.0
	joueur.frame = ligne * 5 + int(animation) % 4


func _conclure(reussi: bool) -> void:
	if _termine:
		return
	_termine = true
	actif = false
	musique.stop()
	_jouer_son("victoire_marche" if reussi else "echec")
	GameState.enregistrer_minijeu(nom_minijeu, reussi, fruits)
	fini.emit(reussi, fruits)
	_titre_label.text = "Bravo !" if reussi else ""
	if reussi:
		GameState.ajouter_objet("Cage")
		GameState.ajouter_objet("Tissu rayé")
		info.text = "Cage retrouvée ! Un tissu rayé est accroché à la porte. Rapporte la cage au marchand."
		illustration.texture = load("res://art/ouverte.png")
		bouton.text = "Continuer"
	else:
		joueur.hide()
		_titre_label.text = "Tu es tombé !"
		info.text = consigne
		bouton.text = "Recommencer"
	panneau.show()
	accent(info)
	if reussi:
		etincelles(joueur.position)
	else:
		secousse()

var horloge := 0.0
var prochain_jaune := 4.0
var vagues := 0
var nuit := ColorRect.new()
var lampe := ShaderMaterial.new()

func preparer_nuit() -> void:
	var shader := Shader.new()
	shader.code = "shader_type canvas_item; uniform vec2 centre; uniform float rayon; void fragment(){float d=distance(UV*vec2(1280.,720.),centre); COLOR=vec4(0.018,0.014,0.023,smoothstep(rayon-40.,rayon,d));}"
	lampe.shader = shader
	lampe.set_shader_parameter("rayon", 170.0 if GameState.difficile else 240.0)
	nuit.material = lampe
	nuit.size = Vector2(1280,720)
	nuit.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nuit.z_index = 2
	compteur.z_index = 3
	add_child(nuit)
	nuit.hide()

func avancer_nuit(delta: float) -> void:
	horloge += delta
	if horloge >= 5:
		nuit.show()
		lampe.set_shader_parameter("centre",joueur.position)
	if GameState.difficile and horloge >= prochain_jaune and vagues < 5:
		prochain_jaune += 4
		vagues += 1
		var proches: Array[Planche] = []
		for i in cases.size():
			var distance_case := joueur.position.distance_to(cases[i].global_position + Vector2(40,40))
			if distance_case > 85 and distance_case < 158 and cases[i].etat == Planche.INTACTE and not objets.has(i):
				proches.append(cases[i])
		if not proches.is_empty():
			proches.pick_random().avertir()