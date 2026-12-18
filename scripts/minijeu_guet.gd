extends Minijeu
## Le guet : avancer quand le voleur a le dos tourné, s'arrêter quand il regarde.
##
## Tous les éléments visibles sont des nœuds de scenes/minijeux/runner.tscn :
##   Decor, Papier, Voleur, Joueur, SignalAlerte, Compteur, Panneau, Musique, Sons.

const TOLERANCE := 0.2   # secondes pour s'arrêter après le retournement

enum { DOS, ALERTE, REGARDE }

@export var vitesse := 150.0
@export var duree := 40.0
@export var chances_depart := 3
## Position X du papier moins 45 : le joueur gagne en l'atteignant.
@export var arrivee := 1060.0
@export var titre := "Le guet"
@export_multiline var consigne := "Maintiens Espace, D ou → pour avancer. Lâche quand le voleur se retourne.\nPrends le papier avant 40 secondes. Tu as 3 chances."

var etat := DOS
var chrono := 2.0
var temps := 0.0
var chances := 3
var actif := false
var _depart := Vector2.ZERO
var _duree_regard := 0.0

@onready var joueur: Sprite2D = $Joueur
@onready var voleur: Sprite2D = $Voleur
@onready var papier: Sprite2D = $Papier
@onready var signal_alerte: Label = $SignalAlerte
@onready var compteur: Label = $Compteur
@onready var panneau: Panel = $Panneau
@onready var info: Label = $Panneau/Info
@onready var bouton: Button = $Panneau/Bouton
@onready var musique: AudioStreamPlayer = $Musique


func _ready() -> void:
	chances = chances_depart
	temps = duree
	if musique.stream:
		musique.stream.loop = true
	_depart = joueur.position

	info.text = titre + "\n\n" + consigne
	bouton.pressed.connect(_action)
	_maj_affichage()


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


func _physics_process(delta: float) -> void:
	if not actif:
		return
	temps = maxf(0.0, temps - delta)
	chrono -= delta
	if chrono <= 0.0:
		_changer_etat()

	var avance := Input.is_action_pressed("droite") or Input.is_physical_key_pressed(KEY_SPACE)
	if avance:
		joueur.position.x += vitesse * delta
		joueur.frame = 10 + int(Time.get_ticks_msec() / 130.0) % 4
	else:
		joueur.frame = 10

	# Repéré : on avance encore alors que le voleur regarde.
	var duree_regard := 0.0 if etat != REGARDE else _duree_regard - chrono
	if etat == REGARDE and avance and duree_regard > TOLERANCE:
		_reperer()
	_maj_affichage()

	if joueur.position.x >= arrivee:
		_conclure(true)
	elif chances <= 0 or temps <= 0.0:
		_conclure(false)


func _changer_etat() -> void:
	match etat:
		DOS:
			etat = ALERTE
			chrono = 0.6
		ALERTE:
			etat = REGARDE
			chrono = randf_range(1.0, 2.0)
			_duree_regard = chrono
		REGARDE:
			etat = DOS
			chrono = randf_range(1.2, 3.0)


func _reperer() -> void:
	chances -= 1
	joueur.position = _depart
	_jouer_son("obstacle")
	etat = DOS
	chrono = 2.0


func _maj_affichage() -> void:
	# Ligne 1 de la planche de sprites : vers la gauche ; ligne 2 : vers la droite.
	voleur.frame = 5 if etat == REGARDE else 10
	signal_alerte.text = "?" if etat == ALERTE else ("!" if etat == REGARDE else "")
	compteur.text = "%d s     Chances : %d" % [ceili(temps), chances]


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
	if reussi:
		papier.hide()
		GameState.ajouter_objet("Plan du refuge")
		info.text = "Papier en main ! Le plan indique le vieux refuge."
		bouton.text = "Continuer"
	else:
		info.text = "Le voleur t'a échappé !\n\n" + consigne
		bouton.text = "Recommencer"
	panneau.show()
