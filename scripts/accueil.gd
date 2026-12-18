extends Control

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var image := TextureRect.new()
	image.texture = preload("res://art/accueil.webp")
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(image)
	image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panneau := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("302a21ed")
	style.set_corner_radius_all(18)
	style.set_content_margin_all(16)
	panneau.add_theme_stylebox_override("panel",style)
	add_child(panneau)
	panneau.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	panneau.offset_left = -238
	panneau.offset_right = 238
	panneau.offset_top = -142
	panneau.offset_bottom = -22
	var boite := VBoxContainer.new()
	panneau.add_child(boite)
	var titre := Label.new()
	titre.text = "Choisis ta difficulté"
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.add_theme_font_size_override("font_size",25)
	boite.add_child(titre)
	var ligne := HBoxContainer.new()
	ligne.alignment = BoxContainer.ALIGNMENT_CENTER
	ligne.add_theme_constant_override("separation",16)
	boite.add_child(ligne)
	for niveau in ["Normale","Difficile"]:
		var bouton := Button.new()
		bouton.text = niveau
		bouton.custom_minimum_size = Vector2(190,48)
		bouton.add_theme_font_size_override("font_size",22)
		ligne.add_child(bouton)
		bouton.pressed.connect(commencer.bind(niveau == "Difficile"))
		if niveau == "Normale":
			bouton.grab_focus()

func commencer(difficile: bool) -> void:
	if Transition.occupe:
		return
	GameState.reinitialiser()
	GameState.difficile = difficile
	Transition.aller_vers("res://scenes/carte.tscn")
