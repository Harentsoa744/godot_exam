extends Node2D
func _ready():
	var fond := Sprite2D.new()
	fond.texture = preload("res://art/colline.png")
	fond.centered = false
	add_child(fond)
	for nom in ["voleur","lemurien","explorateur"]:
		var personnage := Sprite2D.new()
		personnage.texture = load("res://art/"+nom+".png")
		personnage.hframes = 5
		personnage.vframes = 4
		personnage.position = {"voleur":Vector2(640,220),"lemurien":Vector2(621,266),"explorateur":Vector2(583,315)}[nom]
		add_child(personnage)
		var respiration := create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		respiration.tween_property(personnage,"scale:y",0.94,0.52)
		respiration.tween_property(personnage,"scale:y",1.0,0.52)
	var or_obtenu := GameState.medaille() == "Or"
	if or_obtenu:
		fond.modulate = Color(1.0,0.92,0.75)
		var chant := AudioStreamPlayer.new()
		chant.stream = preload("res://sons/intro.ogg")
		chant.volume_db = -14
		add_child(chant)
		chant.play()
	while Transition.occupe:
		await get_tree().process_frame
	if or_obtenu:
		await Dialogue.dire("Explorateur","Ce tissu vient de ton écharpe. J’ai suivi chaque indice jusqu’ici !")
		await Dialogue.dire("Voleur","Tu as raison. Je vais ouvrir la cage et t’aider à le ramener chez lui.",preload("res://art/voleur.png"))
		await Dialogue.dire("Narrateur","Au soleil levant, le petit lémurien retrouve sa famille dans le grand baobab.")
	else:
		await Dialogue.dire("Explorateur","Ton écharpe est déchirée ! Le tissu de la cage a les mêmes rayures.")
		await Dialogue.dire("Voleur","Et le médaillon est à moi… Je vais libérer le lémurien.",preload("res://art/voleur.png"))
		await Dialogue.dire("Narrateur","Le lémurien bondit hors du refuge. Tu as résolu l’enquête !")
	GameState.poser_drapeau("fin_jeu")
	afficher_bilan(or_obtenu)

func afficher_bilan(or_obtenu: bool) -> void:
	var fond := Panel.new()
	fond.position = Vector2(200,320)
	fond.size = Vector2(880,376)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("26332ff7")
	style.set_corner_radius_all(20)
	fond.add_theme_stylebox_override("panel",style)
	add_child(fond)
	var titre := Label.new()
	titre.text = "Les retrouvailles au grand baobab" if or_obtenu else "Lémurien libéré !"
	titre.position = Vector2(34,20)
	titre.add_theme_font_size_override("font_size",34)
	fond.add_child(titre)
	var rang := GameState.medaille()
	var couleur: Color = {"Or":Color("f3c34d"),"Argent":Color("c4d4dc"),"Bronze":Color("ca8958")}[rang]
	var piece := Polygon2D.new()
	var contour := PackedVector2Array()
	for i in 48:
		contour.append(Vector2.RIGHT.rotated(TAU*i/48)*64)
	piece.polygon = contour
	piece.color = couleur
	piece.position = Vector2(136,171)
	fond.add_child(piece)
	var nom := Label.new()
	nom.text = rang
	nom.add_theme_color_override("font_color",Color("392b22"))
	nom.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nom.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nom.size = Vector2(128,128)
	nom.position = Vector2(-64,-64)
	nom.add_theme_font_size_override("font_size",26)
	piece.add_child(nom)
	var bilan := Label.new()
	bilan.position = Vector2(253,83)
	bilan.add_theme_font_size_override("font_size",22)
	var fruits := int(GameState.minijeux.get("clicker",{}).get("score",0))
	bilan.text = "%s · %d / 14 points\nMarché : %d fruits sur 6\nRivière : %d chute(s) · Colline : %d repérage(s)\nDéfis échoués : %d" % ["Difficile" if GameState.difficile else "Normale",GameState.points(),fruits,GameState.chutes,GameState.alertes,GameState.echecs]
	if GameState.a_objet("Graine de baobab dorée"):
		bilan.text += "\nSecret découvert : la graine de baobab dorée !"
	fond.add_child(bilan)
	var ligne := HBoxContainer.new()
	ligne.position = Vector2(253,274)
	fond.add_child(ligne)
	for choix in ["Crédits","Retour au menu","Quitter"]:
		var bouton := Button.new()
		bouton.text = choix
		bouton.custom_minimum_size = Vector2(150,50)
		ligne.add_child(bouton)
		if choix == "Quitter":
			bouton.pressed.connect(get_tree().quit)
		else:
			var cible := "credits" if choix == "Crédits" else "accueil"
			bouton.pressed.connect(Transition.aller_vers.bind("res://scenes/"+cible+".tscn"))
		if choix == "Crédits":
			bouton.grab_focus()
