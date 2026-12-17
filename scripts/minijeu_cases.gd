extends Minijeu
## Les planches qui tombent : chaque planche touchée devient rouge puis disparaît.
## Il faut rester debout jusqu'à la fin du chrono.

const COLONNES := 13
const LIGNES := 7
const TAILLE := 80.0
const ORIGINE := Vector2(120, 104)
const DUREE := 30.0
const DELAI_CHUTE := 1.0   # secondes entre le rouge et la disparition
const VITESSE := 260.0
const CONSIGNE := "Déplace-toi avec les flèches ou ZQSD. Chaque planche touchée devient rouge puis tombe.\nTiens 30 secondes sans tomber."

enum { INTACTE, ROUGE, TROU }

var etats: Array[int] = []
var chronos: Array[float] = []
var temps := DUREE
var actif := false
var joueur := Sprite2D.new()
var panneau := Panel.new()
var info := Label.new()
var compteur := Label.new()
var bouton := Button.new()
var illustration := Sprite2D.new()
var audio := AudioStreamPlayer.new()
var planches := Node2D.new()
var animation := 0.0


func _ready() -> void:
	add_child(audio)
	var decor := Sprite2D.new()
	decor.texture = load("res://art/fond_clicker.png")
	decor.centered = false
	decor.modulate = Color(0.75, 0.75, 0.75)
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
	add_child(joueur)

	add_child(compteur)
	compteur.position = Vector2(24, 16)
	compteur.add_theme_font_size_override("font_size", 30)
	compteur.add_theme_constant_override("outline_size", 8)
	compteur.add_theme_color_override("font_outline_color", Color.BLACK)
	compteur.text = "%d s" % int(DUREE)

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
	info.text = "Retrouver la cage\n\n" + CONSIGNE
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


func _dessiner_planches() -> void:
	# Fond sombre : on voit clairement le vide sous les planches tombées.
	planches.draw_rect(Rect2(ORIGINE, Vector2(COLONNES, LIGNES) * TAILLE), Color("24160f"))
	for i in etats.size():
		if etats[i] == TROU:
			continue
		var coin := ORIGINE + Vector2(i % COLONNES, i / COLONNES) * TAILLE
		var bois := Color("b9854c") if etats[i] == INTACTE else Color("d63b2f")
		planches.draw_rect(Rect2(coin + Vector2(3, 3), Vector2(74, 74)), bois)
		for k in [1, 2]:
			planches.draw_line(coin + Vector2(3, 3 + k * 25), coin + Vector2(77, 3 + k * 25), bois.darkened(0.3), 2.0)
		planches.draw_rect(Rect2(coin + Vector2(3, 3), Vector2(74, 74)), bois.darkened(0.45), false, 3.0)


## Numéro de la planche située sous une position.
func _case_sous(pos: Vector2) -> int:
	var c := Vector2i(((pos - ORIGINE) / TAILLE).floor())
	c = c.clamp(Vector2i.ZERO, Vector2i(COLONNES - 1, LIGNES - 1))
	return c.y * COLONNES + c.x


func _physics_process(delta: float) -> void:
	if not actif:
		return
	temps = maxf(0.0, temps - delta)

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
	compteur.text = "%d s" % ceili(temps)

	if etats[sous] == TROU:
		_conclure(false)
	elif temps <= 0.0:
		_conclure(true)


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
	audio.stream = load("res://sons/victoire.wav" if reussi else "res://sons/echec.wav")
	audio.play()
	var tenu := int(DUREE - temps)
	GameState.enregistrer_minijeu(nom_minijeu, reussi, tenu)
	fini.emit(reussi, tenu)
	if reussi:
		GameState.ajouter_objet("Tissu rayé")
		info.text = "Cage retrouvée ! Un tissu rayé est accroché à la porte."
		illustration.texture = load("res://art/ouverte.png")
		bouton.text = "Continuer"
	else:
		joueur.hide()
		info.text = "Tu es tombé après %d secondes.\n\n%s" % [tenu, CONSIGNE]
		bouton.text = "Recommencer"
	panneau.show()
