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
	while Transition.occupe: await get_tree().process_frame
	await Dialogue.dire("Explorateur","Ton écharpe est déchirée ! Le morceau trouvé sur la cage a les mêmes rayures.")
	await Dialogue.dire("Voleur","Et le médaillon est à moi… C’est moi qui ai emmené le lémurien. Je vais le libérer.", preload("res://art/voleur.png"))
	await Dialogue.dire("Narrateur","Le lémurien bondit hors du refuge. Grâce aux indices et aux trois témoins, tu as résolu l’enquête !")
	GameState.poser_drapeau("fin_jeu")
	var menu := VBoxContainer.new()
	menu.position = Vector2(515,430)
	menu.custom_minimum_size.x = 250
	add_child(menu)
	for titre in ["Lémurien libéré !","Retour à la carte","Quitter"]:
		if titre == "Lémurien libéré !":
			var label := Label.new()
			label.text = titre
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			label.add_theme_constant_override("outline_size",6)
			menu.add_child(label)
		else:
			var b := Button.new()
			b.text = titre
			menu.add_child(b)
			if titre == "Quitter": b.pressed.connect(get_tree().quit)
			else: b.pressed.connect(Transition.aller_vers.bind("res://scenes/carte.tscn"))
