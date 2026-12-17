extends Minijeu
## La réserve du marché : chaque planche touchée devient rouge puis disparaît.
## Il faut ramasser les trois preuves du voleur, puis atteindre la cage.

const COLONNES := 13
const LIGNES := 7
const TAILLE := 80.0
const ORIGINE := Vector2(120, 104)
const PREUVES := ["gant", "masque", "levier"]
const FRUITS := ["banane", "mangue", "tomate", "ananas"]
const DELAI_CHUTE := 0.5   # secondes entre le rouge et la disparition
const VITESSE := 260.0
const CONSIGNE := "Flèches ou ZQSD. Chaque planche touchée devient rouge puis tombe.\nRamasse le gant, le masque et le levier, puis rejoins la cage."

enum { INTACTE, ROUGE, TROU }

var etats: Array[int] = []
var chronos: Array[float] = []
var objets := {}  # numéro de planche -> Sprite2D
var preuves := 0
var fruits := 0
var actif := false
var joueur := Sprite2D.new()
var panneau := Panel.new()
var info := Label.new()
var compteur := Label.new()
var bouton := Button.new()
var illustration := Sprite2D.new()
var audio := AudioStreamPlayer.new()
var musique := AudioStreamPlayer.new()
var planches := Node2D.new()
var animation := 0.0


func _ready() -> void:
	add_child(audio)
	add_child(musique)
	musique.stream = load("res://sons/planches.mp3")
	musique.stream.loop = true
	musique.volume_db = -10
	var decor := Sprite2D.new()
	decor.texture = load("res://art/fond_cases.png")
	decor.centered = false
	add_child(decor)

	etats.resize(COLONNES * LIGNES)
	etats.fill(INTACTE)
	chronos.resize(COLONNES * LIGNES)
	chronos.fill(DELAI_CHUTE)
	add_child(planches)
	planches.draw.connect(_dessiner_planches)

	joueur.texture = load("res://art/explorateur.png")
	joueur.hframes = 5
	joueur.vframes = 4
	# Départ au centre de la planche du milieu.
	joueur.position = ORIGINE + Vector2(6.5, 3.5) * TAILLE
	joueur.offset = Vector2(0, -24)  # les pieds sont à la position du joueur
	# Les preuves sont réparties dans trois coins, les fruits ailleurs.
	var coins := [0, COLONNES - 1, (LIGNES - 1) * COLONNES, LIGNES * COLONNES - 1]
	coins.shuffle()
	for i in PREUVES.size():
		_poser_objet(coins[i], PREUVES[i])
	for i in 6:
		_poser_objet(_case_libre(), FRUITS.pick_random())
	add_child(joueur)

	add_child(compteur)
	compteur.position = Vector2(24, 16)
	compteur.add_theme_font_size_override("font_size", 30)
	compteur.add_theme_constant_override("outline_size", 8)
	compteur.add_theme_color_override("font_outline_color", Color.BLACK)
	_maj_compteur()

	add_child(panneau)
	panneau.z_index = 5
	panneau.position = Vector2(185, 174)
	panneau.size = Vector2(910, 360)
	panneau.add_child(info)
	info.position = Vector2(25, 24)
	info.size = Vector2(860, 150)
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	info.add_theme_font_size_override("font_size", 24)
	info.text = "La réserve du marché\n\n" + CONSIGNE
	panneau.add_child(illustration)
	illustration.position = Vector2(455, 220)
	panneau.add_child(bouton)
	bouton.position = Vector2(345, 285)
	bouton.size = Vector2(220, 50)
	bouton.text = "Commencer"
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
		actif = true
		musique.play()


func _dessiner_planches() -> void:
	# Fond sombre : on voit clairement le vide sous les planches tombées.
	planches.draw_rect(Rect2(ORIGINE, Vector2(COLONNES, LIGNES) * TAILLE), Color("24160f"))
	for i in etats.size():
		if etats[i] == TROU:
			continue
		var coin := ORIGINE + Vector2(i % COLONNES, i / COLONNES) * TAILLE
		var bois := Color("b9854c") if etats[i] == INTACTE else Color("d63b2f")
		planches.draw_rect(Rect2(coin + Vector2(3, 3), Vector2(74, 74)), bois)
		var ombre := bois.darkened(0.35)
		planches.draw_line(coin + Vector2(10, 70), coin + Vector2(70, 10), ombre, 8.0)
		planches.draw_rect(Rect2(coin + Vector2(7, 7), Vector2(66, 66)), ombre, false, 7.0)
		for clou in [Vector2(8, 8), Vector2(72, 8), Vector2(8, 72), Vector2(72, 72)]:
			planches.draw_circle(coin + clou, 2.5, Color("2b1a10"))


## Numéro de la planche située sous une position.
func _case_sous(pos: Vector2) -> int:
	var c := Vector2i(((pos - ORIGINE) / TAILLE).floor())
	c = c.clamp(Vector2i.ZERO, Vector2i(COLONNES - 1, LIGNES - 1))
	return c.y * COLONNES + c.x


func _physics_process(delta: float) -> void:
	if not actif:
		return
	var direction := Input.get_vector("gauche", "droite", "haut", "bas")
	var limite := ORIGINE + Vector2(COLONNES, LIGNES) * TAILLE
	joueur.position = (joueur.position + direction * VITESSE * delta).clamp(ORIGINE + Vector2.ONE, limite - Vector2.ONE)
	_animer(direction, delta)

	# Les planches rouges finissent par tomber.
	for i in etats.size():
		if etats[i] == ROUGE:
			chronos[i] -= delta
			if chronos[i] <= 0.0:
				etats[i] = TROU

	var sous := _case_sous(joueur.position)
	if etats[sous] == INTACTE:
		etats[sous] = ROUGE
	planches.queue_redraw()

	if etats[sous] == TROU:
		_conclure(false)
	elif objets.has(sous):
		_ramasser(sous)


func _poser_objet(case_objet: int, nom: String) -> void:
	var objet := Sprite2D.new()
	objet.texture = load("res://art/" + nom + ".png")
	objet.scale = Vector2.ONE * (60.0 / maxf(objet.texture.get_width(), objet.texture.get_height()))
	objet.position = ORIGINE + Vector2(case_objet % COLONNES + 0.5, case_objet / COLONNES + 0.5) * TAILLE
	objet.set_meta("nom", nom)
	add_child(objet)
	objets[case_objet] = objet


## Une planche intacte, sans objet et différente de celle du joueur.
func _case_libre() -> int:
	var libres: Array[int] = []
	for i in etats.size():
		if etats[i] == INTACTE and not objets.has(i) and i != _case_sous(joueur.position):
			libres.append(i)
	return -1 if libres.is_empty() else libres.pick_random()


func _ramasser(case_objet: int) -> void:
	var nom: String = objets[case_objet].get_meta("nom")
	objets[case_objet].queue_free()
	objets.erase(case_objet)
	if nom == "cage":
		_conclure(true)
		return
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
	audio.stream = load("res://sons/" + nom + ".wav")
	audio.play()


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
	if reussi:
		audio.stream = load("res://sons/victoire_marche.mp3")
		audio.play()
	else:
		_jouer_son("echec")
	GameState.enregistrer_minijeu(nom_minijeu, reussi, fruits)
	fini.emit(reussi, fruits)
	if reussi:
		GameState.ajouter_objet("Tissu rayé")
		info.text = "Cage retrouvée ! Un tissu rayé est accroché à la porte."
		illustration.texture = load("res://art/ouverte.png")
		bouton.text = "Continuer"
	else:
		joueur.hide()
		info.text = "Tu es tombé !\n\n" + CONSIGNE
		bouton.text = "Recommencer"
	panneau.show()
