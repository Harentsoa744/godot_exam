extends Minijeu
## Le guet : avancer quand le voleur a le dos tourné, s'arrêter quand il regarde.

const DEPART := Vector2(100, 565)
const ARRIVEE := 1060.0
const VITESSE := 150.0
const DUREE := 40.0
const TOLERANCE := 0.2   # secondes pour s'arrêter après le retournement
const CONSIGNE := "Maintiens Espace, D ou → pour avancer. Lâche quand le voleur se retourne.\nPrends le papier avant 40 secondes. Tu as 3 chances."

enum { DOS, ALERTE, REGARDE }

var etat := DOS
var chrono := 2.0
var temps := DUREE
var chances := 3
var actif := false
var joueur := Sprite2D.new()
var voleur := Sprite2D.new()
var papier := Sprite2D.new()
var signal_alerte := Label.new()
var panneau := Panel.new()
var info := Label.new()
var compteur := Label.new()
var bouton := Button.new()
var audio := AudioStreamPlayer.new()
var musique := AudioStreamPlayer.new()


func _ready() -> void:
	add_child(audio)
	add_child(musique)
	if ResourceLoader.exists("res://sons/planches.mp3"):
		musique.stream = load("res://sons/planches.mp3")
		musique.stream.loop = true
		musique.volume_db = -10

	var decor := Sprite2D.new()
	decor.texture = load("res://art/fond_runner.png")
	decor.centered = false
	add_child(decor)

	papier.texture = load("res://art/papier.png")
	papier.position = Vector2(ARRIVEE + 45, 590)
	papier.scale = Vector2.ONE * 0.6
	add_child(papier)
	_preparer_perso(voleur, "voleur", Vector2(1170, 565))
	_preparer_perso(joueur, "explorateur", DEPART)
	joueur.frame = 10

	add_child(signal_alerte)
	signal_alerte.position = Vector2(1145, 420)
	signal_alerte.add_theme_font_size_override("font_size", 72)
	signal_alerte.add_theme_constant_override("outline_size", 12)
	signal_alerte.add_theme_color_override("font_outline_color", Color.BLACK)

	add_child(compteur)
	compteur.position = Vector2(24, 16)
	compteur.add_theme_font_size_override("font_size", 30)
	compteur.add_theme_constant_override("outline_size", 8)
	compteur.add_theme_color_override("font_outline_color", Color.BLACK)

	add_child(panneau)
	panneau.z_index = 5
	panneau.position = Vector2(185, 174)
	panneau.size = Vector2(910, 300)
	panneau.add_child(info)
	info.position = Vector2(25, 24)
	info.size = Vector2(860, 180)
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	info.add_theme_font_size_override("font_size", 24)
	info.text = "Le guet\n\n" + CONSIGNE
	panneau.add_child(bouton)
	bouton.position = Vector2(345, 225)
	bouton.size = Vector2(220, 50)
	bouton.text = "Commencer"
	bouton.focus_mode = Control.FOCUS_NONE
	bouton.pressed.connect(_action)
	_maj_affichage()


func _preparer_perso(perso: Sprite2D, nom: String, pos: Vector2) -> void:
	perso.texture = load("res://art/" + nom + ".png")
	perso.hframes = 5
	perso.vframes = 4
	perso.position = pos
	perso.scale = Vector2.ONE * 1.5
	add_child(perso)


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
		joueur.position.x += VITESSE * delta
		joueur.frame = 10 + int(Time.get_ticks_msec() / 130.0) % 4
	else:
		joueur.frame = 10

	# Repéré : on avance encore alors que le voleur regarde.
	var duree_regard := 0.0 if etat != REGARDE else float(voleur.get_meta("duree")) - chrono
	if etat == REGARDE and avance and duree_regard > TOLERANCE:
		_reperer()
	_maj_affichage()

	if joueur.position.x >= ARRIVEE:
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
			voleur.set_meta("duree", chrono)
		REGARDE:
			etat = DOS
			chrono = randf_range(1.2, 3.0)


func _reperer() -> void:
	chances -= 1
	joueur.position = DEPART
	_jouer_son("obstacle")
	etat = DOS
	chrono = 2.0


func _maj_affichage() -> void:
	# Ligne 1 de la planche de sprites : vers la gauche ; ligne 2 : vers la droite.
	voleur.frame = 5 if etat == REGARDE else 10
	signal_alerte.text = "?" if etat == ALERTE else ("!" if etat == REGARDE else "")
	compteur.text = "%d s     Chances : %d" % [ceili(temps), chances]


func _jouer_son(nom: String) -> void:
	audio.stream = load("res://sons/" + nom + ".wav")
	audio.play()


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
		info.text = "Le voleur t'a échappé !\n\n" + CONSIGNE
		bouton.text = "Recommencer"
	panneau.show()
