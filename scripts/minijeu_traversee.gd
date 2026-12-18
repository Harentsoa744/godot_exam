extends Minijeu
## La traversée : sauter de rondin en rondin pour rejoindre le médaillon sur l'autre rive.
##
## Tous les éléments visibles sont des nœuds de scenes/minijeux/esquive.tscn :
##   Decor, Medaillon, Voies (8 voies de 3 rondins, scène elements/rondin.tscn),
##   Joueur, Eclaboussure, Compteur, Panneau, Musique, Sons.
## Pour déplacer une voie, changez la position X de son nœud « VoieN ».

const RIVE_GAUCHE := 150.0
const RIVE_DROITE := 1090.0
const HAUT := -150.0     # les rondins reviennent de l'autre côté de l'écran
const BAS := 870.0
const ESPACEMENT := 340.0  # distance entre deux rondins d'une même voie
const MAX_CHANCES := 5
const REPIT := 0.25      # secondes de tolérance entre deux rondins

@export var vitesse := 250.0
@export var duree := 90.0
@export var chances_depart := 3
@export_range(0.0, 1.0) var proba_coeur := 0.18
@export var titre := "La traversée"
@export_multiline var consigne := "Flèches ou ZQSD. Saute de rondin en rondin pour rejoindre le médaillon.\nL'eau te fait reculer. Les cœurs donnent une chance. Tu as 90 secondes."

var rondins: Array[Rondin] = []
var chances := 3
var temps := 0.0
var repit := REPIT
var actif := false
var animation := 0.0
var _depart := Vector2.ZERO
var _pos_medaillon := Vector2.ZERO

@onready var joueur: Sprite2D = $Joueur
@onready var medaillon: Sprite2D = $Medaillon
@onready var voies: Node2D = $Voies
@onready var eclaboussure: ColorRect = $Eclaboussure
@onready var compteur: Label = $Compteur
@onready var panneau: Panel = $Panneau
@onready var info: Label = $Panneau/Info
@onready var illustration: Sprite2D = $Panneau/Illustration
@onready var bouton: Button = $Panneau/Bouton
@onready var musique: AudioStreamPlayer = $Musique


var _titre_label: Label


func _ready() -> void:
	chances = chances_depart
	temps = duree
	if musique.stream:
		musique.stream.loop = true

	_depart = joueur.position
	_pos_medaillon = medaillon.position
	var flottement := medaillon.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	flottement.tween_property(medaillon, "position:y", _pos_medaillon.y - 8, 0.7)
	flottement.tween_property(medaillon, "position:y", _pos_medaillon.y + 8, 0.7)

	_preparer_rondins()

	if GameState.difficile:
		consigne += "\nSeul le bout doré, en haut de chaque rondin, te porte."
	_titre_label = Style.ajouter_titre(info, titre, Style.JAUNE)
	info.text = consigne
	bouton.pressed.connect(_action)
	_maj_compteur()


## Donne à chaque voie une vitesse et un décalage au hasard.
func _preparer_rondins() -> void:
	var numero := 0
	for voie in voies.get_children():
		# Les voies vont alternativement vers le bas et vers le haut.
		var vit := randf_range(55.0, 95.0) * (1.0 if numero % 2 == 0 else -1.0)
		var decalage := randf_range(0.0, ESPACEMENT)
		for noeud in voie.get_children():
			if noeud is Rondin:
				noeud.vitesse = vit
				noeud.position.y += decalage
				if randf() >= proba_coeur:
					noeud.retirer_coeur()
				rondins.append(noeud)
		numero += 1


func _action() -> void:
	if _termine:
		if GameState.minijeu_reussi(nom_minijeu):
			bouton.disabled = true
			retour()
		else:
			get_tree().reload_current_scene()
	else:
		panneau.hide()
		actif = true
		if musique.stream:
			musique.play()


## Rondin dont la zone de marche (ZoneMarche/Forme, voir rondin.tscn) contient le joueur.
func _rondin_sous_joueur() -> Rondin:
	for r in rondins:
		if r.contient(joueur.global_position):
			return r
	return null


func _physics_process(delta: float) -> void:
	if not actif:
		return
	temps = maxf(0.0, temps - delta)
	for r in rondins:
		r.position.y = wrapf(r.position.y + r.vitesse * delta, HAUT, BAS)

	var direction := Input.get_vector("gauche", "droite", "haut", "bas")
	joueur.position += direction * vitesse * delta
	joueur.position.x = clampf(joueur.position.x, 25.0, 1255.0)
	joueur.position.y = clampf(joueur.position.y, 40.0, 690.0)
	_animer(direction, delta)

	var dans_leau := joueur.position.x > RIVE_GAUCHE and joueur.position.x < RIVE_DROITE
	var rondin := _rondin_sous_joueur()
	if rondin != null:
		repit = REPIT
		joueur.position.y += rondin.vitesse * delta
		if joueur.position.y > 690.0 or joueur.position.y < 40.0:
			_tomber()
			return
		if rondin.a_coeur():
			rondin.retirer_coeur()
			chances = mini(MAX_CHANCES, chances + 1)
			etincelles(joueur.position)
			accent(compteur)
			_jouer_son("bonus")
	elif dans_leau:
		repit -= delta
		if repit <= 0.0:
			_tomber()
			return
	else:
		repit = REPIT

	_maj_compteur()
	if joueur.position.distance_to(_pos_medaillon) < 60.0:
		_conclure(true)
	elif temps <= 0.0:
		_conclure(false)


func _tomber() -> void:
	GameState.chutes += 1
	secousse()
	chances -= 1
	_jouer_son("obstacle")
	eclaboussure.color.a = 0.6
	create_tween().tween_property(eclaboussure, "color:a", 0.0, 0.4)
	joueur.position = _depart
	repit = REPIT
	_maj_compteur()
	if chances <= 0:
		_conclure(false)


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


func _maj_compteur() -> void:
	compteur.text = "%d s     %s" % [ceili(temps), "♥ ".repeat(maxi(0, chances))]


func _jouer_son(nom: String) -> void:
	get_node("Sons/" + nom).play()


func _conclure(reussi: bool) -> void:
	if _termine:
		return
	_termine = true
	actif = false
	musique.stop()
	_jouer_son("victoire" if reussi else "echec")
	GameState.enregistrer_minijeu(nom_minijeu, reussi, chances)
	fini.emit(reussi, chances)
	_titre_label.text = "Bravo !" if reussi else ""
	if reussi:
		GameState.ajouter_objet("Médaillon")
		info.text = "Rapporte le médaillon au pêcheur !"
		illustration.texture = load("res://art/medaillon.png")
		bouton.text = "Continuer"
	else:
		joueur.hide()
		_titre_label.text = "La rivière t'a vaincu !"
		info.text = consigne
		bouton.text = "Recommencer"
	panneau.show()
	accent(info)
	if reussi:
		etincelles(joueur.position)
	else:
		secousse()