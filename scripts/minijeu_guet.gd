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


var _titre_label: Label


func _ready() -> void:
	chances = chances_depart
	temps = duree
	if musique.stream:
		musique.stream.loop = true
	_depart = joueur.position

	preparer_gravier()
	consigne = "Avance avec → ou Espace. Arrête-toi quand le voleur regarde.\nSur les cailloux, maintiens aussi Maj pour marcher doucement.\nCourir ou rester longtemps fait monter le bruit."
	_titre_label = Style.ajouter_titre(info, titre, Style.ORANGE)
	info.text = consigne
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
	var doucement := Input.is_key_pressed(KEY_SHIFT)
	bruit_du_pas(delta, avance, doucement)
	if avance:
		joueur.position.x += vitesse * delta * (0.58 if doucement else 1.0)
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
	GameState.alertes += 1
	secousse()
	bruit = 0
	sejour = 0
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
	_titre_label.text = "Bravo !" if reussi else ""
	if reussi:
		papier.hide()
		GameState.ajouter_objet("Plan du refuge")
		info.text = "Papier en main ! Rapporte le plan à l’escaladeur."
		bouton.text = "Continuer"
	else:
		_titre_label.text = "Le voleur t'a échappé !"
		info.text = consigne
		bouton.text = "Recommencer"
	panneau.show()
	accent(info)
	if reussi:
		etincelles(joueur.position)
	else:
		secousse()

var graviers: Array[float] = []
var bruit := 0.0
var sejour := 0.0
var jauge := ProgressBar.new()
var crissement := AudioStreamPlayer.new()
var cadence := 0.0

func preparer_gravier() -> void:
	graviers.assign([300.,520.,730.,920.] if GameState.difficile else [365.,655.,890.])
	for x in graviers:
		for i in 5:
			var pierre := Sprite2D.new()
			pierre.texture = preload("res://art/pierre.png")
			pierre.scale = Vector2.ONE * 0.32
			pierre.position = Vector2(x-28+i*14,592+(i%2)*8)
			add_child(pierre)
			move_child(pierre,joueur.get_index())
	jauge.position = Vector2(970,30)
	jauge.size = Vector2(240,22)
	jauge.show_percentage = false
	add_child(jauge)
	var etiquette := Label.new()
	etiquette.text = "Bruit des pas"
	etiquette.position = Vector2(970,4)
	etiquette.add_theme_constant_override("outline_size",5)
	add_child(etiquette)
	crissement.stream = preload("res://sons/gravier.wav")
	add_child(crissement)

func bruit_du_pas(delta: float, avance: bool, doux: bool) -> void:
	var sur_pierres := false
	for x in graviers:
		if absf(joueur.position.x-x) <= 38:
			sur_pierres = true
	if sur_pierres:
		sejour += delta
		var gain := 11.0 if doux and avance else (100.0 if avance else 21.0)
		bruit += delta * (gain + sejour * 12) * (1.25 if GameState.difficile else 1.0)
		cadence -= delta
		if cadence <= 0:
			crissement.volume_db = lerpf(-28,-6,clampf(bruit/100,0,1))
			crissement.play()
			cadence = 0.24
		if etat == DOS:
			chrono -= delta * bruit / 42
			if bruit >= 75:
				chrono = 0
	else:
		sejour = 0
		bruit -= delta * 42
	bruit = clampf(bruit,0,100)
	jauge.value = bruit
	jauge.modulate = Color("ff965a") if bruit >= 60 else Color("a8e3bb")