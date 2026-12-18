extends Minijeu
# Les trois modèles utilisent des objets qui apparaissent à intervalles réguliers.
const FONDS = {"clicker":"marche", "esquive":"riviere", "runner":"colline"}
const INDICES = {"clicker":"tissu", "esquive":"medaillon", "runner":"papier"}
const NOMS = {"clicker":"Tissu rayé", "esquive":"Médaillon", "runner":"Plan du refuge"}
const TITRES = {"clicker":"Retrouver la cage", "esquive":"Retrouver le médaillon", "runner":"Retrouver le papier"}
const CONSIGNES = {
	"clicker":"Clique sur les produits du marché (+1). Évite les objets du voleur (−1).\nAtteins 10 points en 30 secondes.",
	"esquive":"Utilise ← et → pour éviter les rochers et les branches.\nLes fruits rendent un cœur. Attrape le médaillon et finis avec au moins 3 cœurs.",
	"runner":"Appuie sur Espace pour sauter les obstacles (−1) et prendre les jetons (+1).\nAtteins 10 points et attrape le papier en 40 secondes."
}
var score := 0
var coeurs := 5
var temps := 30.0
var actif := false
var indice_pris := false
var prochain := 0.4
var nombre := 0
var objets: Array[Sprite2D] = []
var joueur: Sprite2D
var vitesse_saut := 0.0
var panneau := Panel.new()
var info := Label.new()
var compteur := Label.new()
var bouton := Button.new()
var illustration := Sprite2D.new()

var audio := AudioStreamPlayer.new()

func jouer_son(nom: String):
	audio.stream = load("res://sons/" + nom + ".wav")
	audio.play()

func image(nom: String) -> Texture2D:
	return load("res://art/" + nom + ".png")

func _ready():
	add_child(audio)
	var decor := Sprite2D.new()
	decor.texture = image("fond_" + nom_minijeu)
	decor.centered = false
	decor.modulate = Color(0.90,0.90,0.90)
	add_child(decor)
	if nom_minijeu != "clicker":
		joueur = Sprite2D.new()
		joueur.texture = image("explorateur")
		joueur.hframes = 5
		joueur.vframes = 4
		joueur.position = Vector2(640,600) if nom_minijeu == "esquive" else Vector2(240,565)
		joueur.frame = 0 if nom_minijeu == "esquive" else 10
		add_child(joueur)
		var souffle := joueur.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		souffle.tween_property(joueur,"scale:y",0.95,0.5)
		souffle.tween_property(joueur,"scale:y",1.0,0.5)
	if nom_minijeu == "runner":
		temps = 40
		var sol := ColorRect.new()
		sol.color = Color("876440")
		sol.position = Vector2(0,597)
		sol.size = Vector2(1280,12)
		add_child(sol)
	add_child(compteur)
	compteur.position = Vector2(24,16)
	compteur.add_theme_font_size_override("font_size",26)
	compteur.add_theme_constant_override("outline_size",6)
	add_child(panneau)
	panneau.z_index = 5
	panneau.position = Vector2(185,174)
	panneau.size = Vector2(910,360)
	panneau.add_child(info)
	info.position = Vector2(25,24)
	info.size = Vector2(860,150)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	info.add_theme_font_size_override("font_size",24)
	info.text = TITRES[nom_minijeu] + "\n\n" + CONSIGNES[nom_minijeu]
	panneau.add_child(illustration)
	illustration.position = Vector2(455,200)
	panneau.add_child(bouton)
	bouton.position = Vector2(345,275)
	bouton.size = Vector2(220,50)
	bouton.text = "Commencer"
	bouton.pressed.connect(action)

func action():
	if _termine:
		if GameState.minijeu_reussi(nom_minijeu):
			retour()
		else:
			get_tree().reload_current_scene()
	else:
		panneau.hide()
		actif = true

func apparaitre():
	nombre += 1
	var nom: String
	var type := "bonus"
	var pos := Vector2(randf_range(65,1215),80)
	match nom_minijeu:
		"clicker":
			if randf() < 0.28:
				nom = ["gant","masque","levier"].pick_random()
				type = "obstacle"
			else:
				nom = ["banane","mangue","tomate","panier","ananas"].pick_random()
		"esquive":
			if nombre % 6 == 0 and not indice_pris:
				nom = "medaillon"
				type = "indice"
			elif nombre % 3 == 0:
				nom = "fruit"
			else:
				nom = ["rocher","rondin","branche"].pick_random()
				type = "obstacle"
		"runner":
			pos = Vector2(1330,458)
			if nombre % 8 == 0 and not indice_pris:
				nom = "papier"
				type = "indice"
			elif nombre % 3 == 0:
				nom = ["pierre","tronc","souche"].pick_random()
				type = "obstacle"
				pos.y = 572
			else:
				nom = "jeton"
	var objet := Sprite2D.new()
	objet.texture = image(nom)
	objet.scale = Vector2.ONE * 0.64
	objet.position = pos
	objet.set_meta("type",type)
	add_child(objet)
	objets.append(objet)

func retirer(objet: Sprite2D):
	objets.erase(objet)
	objet.queue_free()

func _unhandled_input(event):
	if not actif: return
	if nom_minijeu == "runner" and event.is_action_pressed("ui_accept") and joueur.position.y >= 564:
		vitesse_saut = -620
	if nom_minijeu == "clicker" and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		for objet in objets:
			if objet.get_rect().has_point(objet.to_local(event.position)):
				jouer_son("obstacle" if objet.get_meta("type") == "obstacle" else "bonus")
				score += -1 if objet.get_meta("type") == "obstacle" else 1
				retirer(objet)
				evaluer()
				break

func _physics_process(delta):
	if not actif: return
	temps -= delta
	prochain -= delta
	if prochain <= 0:
		apparaitre()
		prochain = 0.85
	if nom_minijeu == "esquive":
		joueur.position.x = clampf(joueur.position.x + Input.get_axis("gauche","droite")*530*delta,35,1245)
	elif nom_minijeu == "runner":
		vitesse_saut += 1550*delta
		joueur.position.y = minf(565,joueur.position.y + vitesse_saut*delta)
		joueur.frame = 11 if joueur.position.y < 564 else 10 + int(Time.get_ticks_msec()/130.0)%4
	for objet in objets.duplicate():
		if nom_minijeu == "runner":
			objet.position.x -= 440*delta
		else:
			objet.position.y += (178 if nom_minijeu == "clicker" else 235)*delta
		if joueur != null and objet.position.distance_to(joueur.position) < 44:
			var type = objet.get_meta("type")
			jouer_son("obstacle" if type == "obstacle" else "bonus")
			if type == "indice": indice_pris = true
			elif nom_minijeu == "runner": score += -1 if type == "obstacle" else 1
			else: coeurs = mini(5,coeurs + (-1 if type == "obstacle" else 1))
			retirer(objet)
		elif objet.position.y > 775 or objet.position.x < -75:
			retirer(objet)
	compteur.text = "%d s    " % maxi(0,ceili(temps))
	if nom_minijeu == "esquive": compteur.text += "♥ ".repeat(coeurs)
	else: compteur.text += "Points  %d / 10" % score
	if indice_pris: compteur.text += "    Indice récupéré"
	evaluer()

func evaluer():
	if nom_minijeu == "esquive":
		if coeurs <= 2: terminer(false,coeurs)
		elif temps <= 0: terminer(indice_pris,coeurs)
	elif score >= 10 and (nom_minijeu == "clicker" or indice_pris): terminer(true,score)
	elif score < 0 or temps <= 0: terminer(false,score)

func terminer(reussi: bool, resultat: int) -> void:
	if _termine: return
	_termine = true
	actif = false
	jouer_son("victoire" if reussi else "echec")
	GameState.enregistrer_minijeu(nom_minijeu,reussi,resultat)
	fini.emit(reussi,resultat)
	if reussi:
		GameState.ajouter_objet(NOMS[nom_minijeu])
		info.text = {"clicker":"Cage retrouvée ! Un tissu rayé est accroché à la porte.","esquive":"Médaillon retrouvé !","runner":"Papier en main ! Le plan indique le vieux refuge."}[nom_minijeu]
		illustration.texture = image("ouverte" if nom_minijeu == "clicker" else INDICES[nom_minijeu])
		bouton.text = "Continuer"
	else:
		info.text = "Tu as échoué.\n" + CONSIGNES[nom_minijeu]
		bouton.text = "Recommencer"
	panneau.show()
