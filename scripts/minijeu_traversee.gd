extends Minijeu
## La traversée : sauter de rondin en rondin pour rejoindre le médaillon sur l'autre rive.

const DEPART := Vector2(70, 360)
const MEDAILLON := Vector2(1185, 360)
const RIVE_GAUCHE := 150.0
const RIVE_DROITE := 1090.0
const VOIES := 8
const PREMIERE_VOIE := 205.0
const ECART := 115.0
const ROND_DEMI_LARGEUR := 47.0
const ROND_DEMI_LONGUEUR := 92.0
const HAUT := -150.0     # les rondins reviennent de l'autre côté de l'écran
const BAS := 870.0
const VITESSE := 250.0
const DUREE := 90.0
const MAX_CHANCES := 5
const REPIT := 0.25      # secondes de tolérance entre deux rondins
const CONSIGNE := "Flèches ou ZQSD. Saute de rondin en rondin pour rejoindre le médaillon.\nL'eau te fait reculer. Les cœurs donnent une chance. Tu as 90 secondes."

var rondins: Array[Sprite2D] = []
var chances := 3
var temps := DUREE
var repit := REPIT
var actif := false
var animation := 0.0
var joueur := Sprite2D.new()
var medaillon := Sprite2D.new()
var panneau := Panel.new()
var info := Label.new()
var compteur := Label.new()
var illustration := Sprite2D.new()
var bouton := Button.new()
var audio := AudioStreamPlayer.new()
var musique := AudioStreamPlayer.new()
var eclaboussure := ColorRect.new()


func _ready() -> void:
	add_child(audio)
	add_child(musique)
	if ResourceLoader.exists("res://sons/planches.mp3"):
		musique.stream = load("res://sons/planches.mp3")
		musique.stream.loop = true
		musique.volume_db = -10

	var decor := Sprite2D.new()
	decor.texture = load("res://art/fond_esquive.png")
	decor.centered = false
	add_child(decor)

	medaillon.texture = load("res://art/medaillon.png")
	medaillon.position = MEDAILLON
	medaillon.scale = Vector2.ONE * 0.7
	add_child(medaillon)
	var flottement := medaillon.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	flottement.tween_property(medaillon, "position:y", MEDAILLON.y - 8, 0.7)
	flottement.tween_property(medaillon, "position:y", MEDAILLON.y + 8, 0.7)

	_creer_rondins()

	joueur.texture = load("res://art/explorateur.png")
	joueur.hframes = 5
	joueur.vframes = 4
	joueur.frame = 10
	joueur.position = DEPART
	joueur.offset = Vector2(0, -20)
	add_child(joueur)

	eclaboussure.color = Color(0.7, 0.85, 1.0, 0.0)
	eclaboussure.mouse_filter = Control.MOUSE_FILTER_IGNORE
	eclaboussure.size = Vector2(1280, 720)
	eclaboussure.z_index = 4
	add_child(eclaboussure)

	add_child(compteur)
	compteur.position = Vector2(24, 16)
	compteur.add_theme_font_size_override("font_size", 30)
	compteur.add_theme_constant_override("outline_size", 8)
	compteur.add_theme_color_override("font_outline_color", Color.BLACK)

	add_child(panneau)
	panneau.z_index = 5
	panneau.position = Vector2(185, 174)
	panneau.size = Vector2(910, 340)
	panneau.add_child(info)
	info.position = Vector2(25, 24)
	info.size = Vector2(860, 170)
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	info.add_theme_font_size_override("font_size", 24)
	info.text = "La traversée\n\n" + CONSIGNE
	panneau.add_child(illustration)
	illustration.position = Vector2(455, 215)
	panneau.add_child(bouton)
	bouton.position = Vector2(345, 270)
	bouton.size = Vector2(220, 50)
	bouton.text = "Commencer"
	bouton.focus_mode = Control.FOCUS_NONE
	bouton.pressed.connect(_action)
	_maj_compteur()


func _creer_rondins() -> void:
	for v in VOIES:
		# Les voies vont alternativement vers le bas et vers le haut.
		var vitesse := randf_range(55.0, 95.0) * (1.0 if v % 2 == 0 else -1.0)
		var decalage := randf_range(0.0, 340.0)
		for k in 3:
			var rondin := Sprite2D.new()
			rondin.texture = load("res://art/rondin.png")
			rondin.rotation = PI / 2.0
			rondin.scale = Vector2.ONE * 2.0
			rondin.position = Vector2(PREMIERE_VOIE + v * ECART, HAUT + decalage + k * 340.0)
			rondin.set_meta("vitesse", vitesse)
			if randf() < 0.18:
				var coeur := Sprite2D.new()
				coeur.texture = load("res://art/coeur.png")
				coeur.rotation = -PI / 2.0
				coeur.scale = Vector2.ONE * 0.2
				rondin.add_child(coeur)
				rondin.set_meta("coeur", coeur)
			add_child(rondin)
			rondins.append(rondin)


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


func _rondin_sous_joueur() -> Sprite2D:
	for r in rondins:
		if absf(joueur.position.x - r.position.x) < ROND_DEMI_LARGEUR \
				and absf(joueur.position.y - r.position.y) < ROND_DEMI_LONGUEUR:
			return r
	return null


func _physics_process(delta: float) -> void:
	if not actif:
		return
	temps = maxf(0.0, temps - delta)
	for r in rondins:
		r.position.y = wrapf(r.position.y + float(r.get_meta("vitesse")) * delta, HAUT, BAS)

	var direction := Input.get_vector("gauche", "droite", "haut", "bas")
	joueur.position += direction * VITESSE * delta
	joueur.position.x = clampf(joueur.position.x, 25.0, 1255.0)
	joueur.position.y = clampf(joueur.position.y, 40.0, 690.0)
	_animer(direction, delta)

	var dans_leau := joueur.position.x > RIVE_GAUCHE and joueur.position.x < RIVE_DROITE
	var rondin := _rondin_sous_joueur()
	if rondin != null:
		repit = REPIT
		joueur.position.y += float(rondin.get_meta("vitesse")) * delta
		if joueur.position.y > 690.0 or joueur.position.y < 40.0:
			_tomber()
			return
		if rondin.has_meta("coeur"):
			rondin.get_meta("coeur").queue_free()
			rondin.remove_meta("coeur")
			chances = mini(MAX_CHANCES, chances + 1)
			_jouer_son("bonus")
	elif dans_leau:
		repit -= delta
		if repit <= 0.0:
			_tomber()
			return
	else:
		repit = REPIT

	_maj_compteur()
	if joueur.position.distance_to(MEDAILLON) < 60.0:
		_conclure(true)
	elif temps <= 0.0:
		_conclure(false)


func _tomber() -> void:
	chances -= 1
	_jouer_son("obstacle")
	eclaboussure.color.a = 0.6
	create_tween().tween_property(eclaboussure, "color:a", 0.0, 0.4)
	joueur.position = DEPART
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
		GameState.ajouter_objet("Médaillon")
		info.text = "Médaillon retrouvé !"
		illustration.texture = load("res://art/medaillon.png")
		bouton.text = "Continuer"
	else:
		joueur.hide()
		info.text = "La rivière t'a vaincu !\n\n" + CONSIGNE
		bouton.text = "Recommencer"
	panneau.show()
